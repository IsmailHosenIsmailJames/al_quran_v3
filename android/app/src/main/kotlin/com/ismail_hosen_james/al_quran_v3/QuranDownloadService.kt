package com.ismail_hosen_james.al_quran_v3

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import io.flutter.plugin.common.EventChannel
import org.json.JSONArray
import org.json.JSONObject
import java.io.BufferedInputStream
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.util.Locale
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import java.util.zip.ZipFile

class QuranDownloadService : Service() {

    companion object {
        const val CHANNEL_PROGRESS = "quran_downloads_progress_v1"
        const val CHANNEL_STATUS = "quran_downloads_status_v1"

        const val NOTIF_ID_MUSHAF = 74001
        const val NOTIF_ID_AUDIO = 74002
        const val NOTIF_ID_SETUP = 74003

        const val NOTIF_ID_MUSHAF_RESULT = 74101
        const val NOTIF_ID_AUDIO_RESULT = 74102
        const val NOTIF_ID_SETUP_RESULT = 74103

        const val ACTION_START_MUSHAF = "com.ismail_hosen_james.al_quran_v3.action.START_MUSHAF"
        const val ACTION_CANCEL_MUSHAF = "com.ismail_hosen_james.al_quran_v3.action.CANCEL_MUSHAF"
        const val ACTION_START_AUDIO = "com.ismail_hosen_james.al_quran_v3.action.START_AUDIO"
        const val ACTION_CANCEL_AUDIO = "com.ismail_hosen_james.al_quran_v3.action.CANCEL_AUDIO"
        const val ACTION_START_SETUP = "com.ismail_hosen_james.al_quran_v3.action.START_SETUP"
        const val ACTION_CANCEL_SETUP = "com.ismail_hosen_james.al_quran_v3.action.CANCEL_SETUP"
        const val ACTION_UPDATE_SETUP_STAGE = "com.ismail_hosen_james.al_quran_v3.action.UPDATE_SETUP_STAGE"
        const val ACTION_FINISH_SETUP = "com.ismail_hosen_james.al_quran_v3.action.FINISH_SETUP"

        const val EXTRA_PRIMARY_URL = "primaryUrl"
        const val EXTRA_FALLBACK_URL = "fallbackUrl"
        const val EXTRA_ZIP_FILE_PATH = "zipFilePath"
        const val EXTRA_BASE_DIR_PATH = "baseDirPath"
        const val EXTRA_READY_MARKER_FILE = "readyMarkerFile"
        const val EXTRA_JOB_FILE_PATH = "jobFilePath"
        const val EXTRA_PROGRESS = "progress"
        const val EXTRA_STEP_NAME = "stepName"
        const val EXTRA_STEP_INDEX = "stepIndex"
        const val EXTRA_SUCCESS = "success"
        const val EXTRA_MESSAGE = "message"
        const val EXTRA_SHOW_NOTIFICATION = "showNotification"
        const val EXTRA_DOWNLOAD_TARGET = "download_target"

        private val mainHandler = Handler(Looper.getMainLooper())
        private val stateLock = Any()

        @Volatile
        private var eventSink: EventChannel.EventSink? = null

        private val mushafRunning = AtomicBoolean(false)
        private val mushafCancelled = AtomicBoolean(false)

        private val audioRunning = AtomicBoolean(false)
        private val audioCancelled = AtomicBoolean(false)
        private val audioCompletionCounter = AtomicInteger(0)

        private val setupRunning = AtomicBoolean(false)
        private val setupCancelled = AtomicBoolean(false)

        private var mushafState: MutableMap<String, Any?> = mutableMapOf(
            "type" to "mushaf",
            "status" to "idle",
            "progress" to 0.0,
            "message" to "",
            "error" to null
        )

        private var audioState: MutableMap<String, Any?> = mutableMapOf(
            "type" to "audio",
            "status" to "idle",
            "reciterKey" to "",
            "reciterName" to "",
            "surahNumber" to 0,
            "surahName" to "",
            "progress" to 0.0,
            "downloadedAyahs" to 0,
            "totalAyahs" to 0,
            "isBulk" to false,
            "bulkCompletedSurahs" to 0,
            "bulkTotalSurahs" to 0,
            "lastCompletedSurahId" to 0,
            "completionTick" to 0,
            "error" to null
        )

        private var setupState: MutableMap<String, Any?> = mutableMapOf(
            "type" to "setup",
            "status" to "idle",
            "progress" to 0.0,
            "currentStepIndex" to 0,
            "totalSteps" to 5,
            "stepName" to "",
            "jobFilePath" to null,
            "error" to null
        )

        fun setEventSink(sink: EventChannel.EventSink?) {
            eventSink = sink
        }

        fun isEventSinkAttached(): Boolean = eventSink != null

        fun getSnapshot(): Map<String, Any> {
            synchronized(stateLock) {
                return mapOf(
                    "mushaf" to HashMap(mushafState),
                    "audio" to HashMap(audioState),
                    "setup" to HashMap(setupState)
                )
            }
        }

        fun getSlotSnapshot(slot: String): Map<String, Any?> {
            synchronized(stateLock) {
                return when (slot) {
                    "mushaf" -> HashMap(mushafState)
                    "audio" -> HashMap(audioState)
                    "setup" -> HashMap(setupState)
                    else -> emptyMap()
                }
            }
        }

        private fun updateMushafState(
            status: String,
            progress: Double,
            message: String,
            error: String? = null
        ) {
            val payload: Map<String, Any?>
            synchronized(stateLock) {
                mushafState["status"] = status
                mushafState["progress"] = progress.coerceIn(0.0, 1.0)
                mushafState["message"] = message
                mushafState["error"] = error
                payload = HashMap(mushafState)
            }
            emitEvent(payload)
        }

        private fun updateAudioState(mutator: (MutableMap<String, Any?>) -> Unit) {
            val payload: Map<String, Any?>
            synchronized(stateLock) {
                mutator(audioState)
                payload = HashMap(audioState)
            }
            emitEvent(payload)
        }

        private fun updateSetupState(mutator: (MutableMap<String, Any?>) -> Unit) {
            val payload: Map<String, Any?>
            synchronized(stateLock) {
                mutator(setupState)
                payload = HashMap(setupState)
            }
            emitEvent(payload)
        }

        private fun emitEvent(payload: Map<String, Any?>) {
            mainHandler.post {
                try {
                    eventSink?.success(payload)
                } catch (_: Exception) {
                }
            }
        }
    }

    private val executor = Executors.newFixedThreadPool(3)
    private val slotLock = Any()
    private val activeForegroundNotifications = LinkedHashMap<Int, Notification>()
    private var currentForegroundNotifId: Int? = null
    private var wakeLock: PowerManager.WakeLock? = null
    private var setupWatchdogRunnable: Runnable? = null

    @Volatile
    private var activeMushafConn: HttpURLConnection? = null

    @Volatile
    private var activeAudioConn: HttpURLConnection? = null

    @Volatile
    private var activeSetupConn: HttpURLConnection? = null

    private val notificationManager: NotificationManager by lazy {
        getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        createNotificationChannels()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        createNotificationChannels()
        val action = intent?.action

        when (action) {
            ACTION_START_MUSHAF -> {
                val primaryUrl = intent.getStringExtra(EXTRA_PRIMARY_URL) ?: ""
                val fallbackUrl = intent.getStringExtra(EXTRA_FALLBACK_URL) ?: ""
                val zipFilePath = intent.getStringExtra(EXTRA_ZIP_FILE_PATH) ?: ""
                val baseDirPath = intent.getStringExtra(EXTRA_BASE_DIR_PATH) ?: ""
                val readyMarkerFile = intent.getStringExtra(EXTRA_READY_MARKER_FILE) ?: ".mushaf_ready"

                if (primaryUrl.isEmpty() || zipFilePath.isEmpty() || baseDirPath.isEmpty()) {
                    ensureForegroundPlaceholderIfEmpty(NOTIF_ID_MUSHAF)
                    releaseSlot(NOTIF_ID_MUSHAF)
                    return START_NOT_STICKY
                }

                if (!mushafRunning.compareAndSet(false, true)) {
                    // Single-flight: keep foreground alive if needed and emit existing state
                    val hasExisting = synchronized(slotLock) {
                        val existing = activeForegroundNotifications[NOTIF_ID_MUSHAF]
                        if (existing != null && currentForegroundNotifId == null) {
                            promoteOrUpdateSlot(NOTIF_ID_MUSHAF, existing)
                            true
                        } else {
                            currentForegroundNotifId != null
                        }
                    }
                    if (!hasExisting) {
                        ensureForegroundPlaceholderIfEmpty(NOTIF_ID_MUSHAF)
                    }
                    emitEvent(getSlotSnapshot("mushaf"))
                    return START_NOT_STICKY
                }

                mushafCancelled.set(false)
                val initialNotif = buildProgressNotification(
                    notifId = NOTIF_ID_MUSHAF,
                    title = "Downloading Mushaf",
                    subtitle = "Preparing download...",
                    progressPercent = 0,
                    indeterminate = true,
                    cancelAction = ACTION_CANCEL_MUSHAF,
                    target = "mushaf"
                )
                promoteOrUpdateSlot(NOTIF_ID_MUSHAF, initialNotif)
                updateMushafState("downloading", 0.0, "Downloading Mushaf Data...")

                executor.execute {
                    runMushafJob(
                        primaryUrl = primaryUrl,
                        fallbackUrl = fallbackUrl,
                        zipFilePath = zipFilePath,
                        baseDirPath = baseDirPath,
                        readyMarkerFile = readyMarkerFile
                    )
                }
            }

            ACTION_CANCEL_MUSHAF -> {
                mushafCancelled.set(true)
                disconnectQuietly(activeMushafConn)
                if (!mushafRunning.get()) {
                    updateMushafState("cancelled", 0.0, "")
                    releaseSlot(NOTIF_ID_MUSHAF)
                }
            }

            ACTION_START_AUDIO -> {
                val jobFilePath = intent.getStringExtra(EXTRA_JOB_FILE_PATH) ?: ""
                if (jobFilePath.isEmpty()) {
                    ensureForegroundPlaceholderIfEmpty(NOTIF_ID_AUDIO)
                    releaseSlot(NOTIF_ID_AUDIO)
                    return START_NOT_STICKY
                }

                if (!audioRunning.compareAndSet(false, true)) {
                    val hasExisting = synchronized(slotLock) {
                        val existing = activeForegroundNotifications[NOTIF_ID_AUDIO]
                        if (existing != null && currentForegroundNotifId == null) {
                            promoteOrUpdateSlot(NOTIF_ID_AUDIO, existing)
                            true
                        } else {
                            currentForegroundNotifId != null
                        }
                    }
                    if (!hasExisting) {
                        ensureForegroundPlaceholderIfEmpty(NOTIF_ID_AUDIO)
                    }
                    emitEvent(getSlotSnapshot("audio"))
                    return START_NOT_STICKY
                }

                audioCancelled.set(false)
                val initialNotif = buildProgressNotification(
                    notifId = NOTIF_ID_AUDIO,
                    title = "Downloading Recitation Audio",
                    subtitle = "Preparing download...",
                    progressPercent = 0,
                    indeterminate = true,
                    cancelAction = ACTION_CANCEL_AUDIO,
                    target = "audio"
                )
                promoteOrUpdateSlot(NOTIF_ID_AUDIO, initialNotif)

                executor.execute {
                    runAudioJob(jobFilePath)
                }
            }

            ACTION_CANCEL_AUDIO -> {
                audioCancelled.set(true)
                disconnectQuietly(activeAudioConn)
                if (!audioRunning.get()) {
                    updateAudioState {
                        it["status"] = "cancelled"
                        it["progress"] = 0.0
                        it["error"] = null
                    }
                    releaseSlot(NOTIF_ID_AUDIO)
                }
            }

            ACTION_START_SETUP -> {
                val jobFilePath = intent.getStringExtra(EXTRA_JOB_FILE_PATH) ?: ""
                if (jobFilePath.isEmpty()) {
                    ensureForegroundPlaceholderIfEmpty(NOTIF_ID_SETUP)
                    releaseSlot(NOTIF_ID_SETUP)
                    return START_NOT_STICKY
                }

                if (!setupRunning.compareAndSet(false, true)) {
                    val hasExisting = synchronized(slotLock) {
                        val existing = activeForegroundNotifications[NOTIF_ID_SETUP]
                        if (existing != null && currentForegroundNotifId == null) {
                            promoteOrUpdateSlot(NOTIF_ID_SETUP, existing)
                            true
                        } else {
                            currentForegroundNotifId != null
                        }
                    }
                    if (!hasExisting) {
                        ensureForegroundPlaceholderIfEmpty(NOTIF_ID_SETUP)
                    }
                    emitEvent(getSlotSnapshot("setup"))
                    return START_NOT_STICKY
                }

                cancelSetupWatchdog()
                setupCancelled.set(false)
                val initialNotif = buildProgressNotification(
                    notifId = NOTIF_ID_SETUP,
                    title = "Setting up Al-Quran",
                    subtitle = "Preparing setup downloads...",
                    progressPercent = 0,
                    indeterminate = true,
                    cancelAction = ACTION_CANCEL_SETUP,
                    target = "setup"
                )
                promoteOrUpdateSlot(NOTIF_ID_SETUP, initialNotif)
                updateSetupState {
                    it["status"] = "downloading"
                    it["progress"] = 0.0
                    it["currentStepIndex"] = 0
                    it["totalSteps"] = 5
                    it["stepName"] = "Starting setup downloads..."
                    it["jobFilePath"] = jobFilePath
                    it["error"] = null
                }

                executor.execute {
                    runSetupJob(jobFilePath)
                }
            }

            ACTION_CANCEL_SETUP -> {
                setupCancelled.set(true)
                cancelSetupWatchdog()
                disconnectQuietly(activeSetupConn)
                if (!setupRunning.get()) {
                    updateSetupState {
                        it["status"] = "cancelled"
                        it["progress"] = 0.0
                        it["error"] = null
                    }
                    releaseSlot(NOTIF_ID_SETUP)
                }
            }

            ACTION_UPDATE_SETUP_STAGE -> {
                val progress = intent.getDoubleExtra(EXTRA_PROGRESS, 0.75)
                val stepName = intent.getStringExtra(EXTRA_STEP_NAME) ?: "Installing resources..."
                val stepIndex = intent.getIntExtra(EXTRA_STEP_INDEX, 0)
                val isSlotActive = synchronized(slotLock) {
                    activeForegroundNotifications.containsKey(NOTIF_ID_SETUP)
                }
                if (isSlotActive) {
                    scheduleSetupWatchdog()
                    val pct = (progress * 100).toInt().coerceIn(0, 100)
                    val notif = buildProgressNotification(
                        notifId = NOTIF_ID_SETUP,
                        title = "Setting up Al-Quran",
                        subtitle = stepName,
                        progressPercent = pct,
                        indeterminate = false,
                        cancelAction = null,
                        target = "setup"
                    )
                    promoteOrUpdateSlot(NOTIF_ID_SETUP, notif)
                }
                updateSetupState {
                    it["status"] = "importing"
                    it["progress"] = progress
                    it["currentStepIndex"] = stepIndex
                    it["stepName"] = stepName
                }
            }

            ACTION_FINISH_SETUP -> {
                cancelSetupWatchdog()
                val success = intent.getBooleanExtra(EXTRA_SUCCESS, true)
                val showNotification = intent.getBooleanExtra(EXTRA_SHOW_NOTIFICATION, true)
                val message = intent.getStringExtra(EXTRA_MESSAGE) ?: if (success) {
                    "All initial resources are ready."
                } else {
                    "Setup could not be completed. Tap to retry."
                }
                releaseSlot(NOTIF_ID_SETUP)
                updateSetupState {
                    it["status"] = if (success) "completed" else "failed"
                    it["progress"] = if (success) 1.0 else 0.0
                    it["stepName"] = if (success) "Setup Complete" else "Setup Failed"
                    it["error"] = if (success) null else message
                }
                if (showNotification || !success) {
                    showResultNotification(
                        notifId = NOTIF_ID_SETUP_RESULT,
                        title = if (success) "Al-Quran Setup Complete" else "Al-Quran Setup Failed",
                        body = message,
                        success = success,
                        target = "setup"
                    )
                } else {
                    notificationManager.cancel(NOTIF_ID_SETUP_RESULT)
                }
            }

            else -> {
                // Service restarted unexpectedly with null intent; stop cleanly if nothing active
                synchronized(slotLock) {
                    if (activeForegroundNotifications.isEmpty()) {
                        stopSelf()
                    }
                }
            }
        }

        return START_NOT_STICKY
    }

    override fun onTimeout(startId: Int, fgsType: Int) {
        mushafCancelled.set(true)
        audioCancelled.set(true)
        setupCancelled.set(true)
        disconnectQuietly(activeMushafConn)
        disconnectQuietly(activeAudioConn)
        disconnectQuietly(activeSetupConn)
        cancelSetupWatchdog()

        if (mushafRunning.getAndSet(false)) {
            updateMushafState("failed", 0.0, "Download timed out", "Background time limit reached. Please retry.")
        }
        if (audioRunning.getAndSet(false)) {
            updateAudioState {
                it["status"] = "failed"
                it["error"] = "Background time limit reached. Please resume download."
            }
        }
        if (setupRunning.getAndSet(false)) {
            updateSetupState {
                it["status"] = "failed"
                it["error"] = "Background time limit reached. Please retry."
            }
        }

        synchronized(slotLock) {
            val ids = activeForegroundNotifications.keys.toList()
            for (id in ids) {
                notificationManager.cancel(id)
            }
            activeForegroundNotifications.clear()
            currentForegroundNotifId = null
        }
        releaseWakeLock()
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onDestroy() {
        mushafCancelled.set(true)
        audioCancelled.set(true)
        setupCancelled.set(true)
        cancelSetupWatchdog()
        disconnectQuietly(activeMushafConn)
        disconnectQuietly(activeAudioConn)
        disconnectQuietly(activeSetupConn)
        releaseWakeLock()
        executor.shutdownNow()
        super.onDestroy()
    }

    private fun runMushafJob(
        primaryUrl: String,
        fallbackUrl: String,
        zipFilePath: String,
        baseDirPath: String,
        readyMarkerFile: String
    ) {
        val zipFile = File(zipFilePath)
        val partFile = File("$zipFilePath.part")
        try {
            File(baseDirPath).mkdirs()
            zipFile.parentFile?.mkdirs()
            notificationManager.cancel(NOTIF_ID_MUSHAF_RESULT)

            var lastUpdateMs = 0L
            var lastPercent = -1

            val downloaded = downloadWithFallback(
                primaryUrl = primaryUrl,
                fallbackUrl = fallbackUrl.takeIf { it.isNotBlank() },
                destFile = zipFile,
                partFile = partFile,
                cancelFlag = mushafCancelled,
                connSetter = { activeMushafConn = it }
            ) { bytesRead, totalBytes ->
                val now = System.currentTimeMillis()
                val dlFraction = if (totalBytes > 0) {
                    (bytesRead.toDouble() / totalBytes.toDouble()).coerceIn(0.0, 1.0)
                } else {
                    0.0
                }
                val overall = dlFraction * 0.5
                val pct = (overall * 100).toInt().coerceIn(0, 100)
                if (now - lastUpdateMs >= 250 || pct != lastPercent) {
                    lastUpdateMs = now
                    lastPercent = pct
                    val subtitle = if (totalBytes > 0) {
                        "Downloading ${formatBytesMb(bytesRead)} / ${formatBytesMb(totalBytes)}"
                    } else {
                        "Downloading ${formatBytesMb(bytesRead)}..."
                    }
                    updateMushafState("downloading", overall, subtitle)
                    val notif = buildProgressNotification(
                        notifId = NOTIF_ID_MUSHAF,
                        title = "Downloading Mushaf",
                        subtitle = subtitle,
                        progressPercent = pct,
                        indeterminate = totalBytes <= 0,
                        cancelAction = ACTION_CANCEL_MUSHAF,
                        target = "mushaf"
                    )
                    promoteOrUpdateSlot(NOTIF_ID_MUSHAF, notif)
                }
            }

            if (mushafCancelled.get() || !downloaded) {
                updateMushafState("cancelled", 0.0, "")
                return
            }

            // Extraction phase (0.5 -> 1.0)
            updateMushafState("extracting", 0.55, "Extracting Data...")
            val extractStartNotif = buildProgressNotification(
                notifId = NOTIF_ID_MUSHAF,
                title = "Installing Mushaf",
                subtitle = "Extracting pages and fonts...",
                progressPercent = 55,
                indeterminate = false,
                cancelAction = ACTION_CANCEL_MUSHAF,
                target = "mushaf"
            )
            promoteOrUpdateSlot(NOTIF_ID_MUSHAF, extractStartNotif)

            extractZipSafely(
                zipFile = zipFile,
                baseDir = File(baseDirPath),
                readyMarkerFile = readyMarkerFile,
                cancelFlag = mushafCancelled
            ) { entryFraction ->
                val now = System.currentTimeMillis()
                val overall = 0.5 + (entryFraction.coerceIn(0.0, 1.0) * 0.5)
                val pct = (overall * 100).toInt().coerceIn(50, 100)
                if (now - lastUpdateMs >= 250 || pct != lastPercent) {
                    lastUpdateMs = now
                    lastPercent = pct
                    updateMushafState("extracting", overall, "Extracting Data...")
                    val notif = buildProgressNotification(
                        notifId = NOTIF_ID_MUSHAF,
                        title = "Installing Mushaf",
                        subtitle = "Extracting offline layout ($pct%)",
                        progressPercent = pct,
                        indeterminate = false,
                        cancelAction = ACTION_CANCEL_MUSHAF,
                        target = "mushaf"
                    )
                    promoteOrUpdateSlot(NOTIF_ID_MUSHAF, notif)
                }
            }

            if (mushafCancelled.get()) {
                updateMushafState("cancelled", 0.0, "")
                return
            }

            updateMushafState("completed", 1.0, "Done")
            showResultNotification(
                notifId = NOTIF_ID_MUSHAF_RESULT,
                title = "Mushaf Downloaded",
                body = "15-Line Madani Mushaf is ready for offline reading.",
                success = true,
                target = "mushaf"
            )
        } catch (e: DownloadCancelledException) {
            updateMushafState("cancelled", 0.0, "")
        } catch (e: Exception) {
            if (mushafCancelled.get()) {
                updateMushafState("cancelled", 0.0, "")
            } else {
                val msg = e.message?.takeIf { it.isNotBlank() }
                    ?: "Download failed. Please check your connection and try again."
                updateMushafState("failed", 0.0, msg, msg)
                showResultNotification(
                    notifId = NOTIF_ID_MUSHAF_RESULT,
                    title = "Mushaf Download Failed",
                    body = msg,
                    success = false,
                    target = "mushaf"
                )
            }
        } finally {
            activeMushafConn = null
            quietDelete(partFile)
            quietDelete(zipFile)
            mushafRunning.set(false)
            releaseSlot(NOTIF_ID_MUSHAF)
        }
    }

    private fun runAudioJob(jobFilePath: String) {
        val jobFile = File(jobFilePath)
        try {
            notificationManager.cancel(NOTIF_ID_AUDIO_RESULT)
            val root = JSONObject(jobFile.readText())
            val reciterKey = root.optString("reciterKey", "")
            val reciterName = root.optString("reciterName", "Reciter")
            val isBulk = root.optBoolean("isBulk", false)
            val surahsArray = root.optJSONArray("surahs") ?: JSONArray()
            val totalSurahs = surahsArray.length()

            if (totalSurahs == 0) {
                updateAudioState {
                    it["status"] = "completed"
                    it["progress"] = 1.0
                    it["completionTick"] = audioCompletionCounter.incrementAndGet()
                    it["error"] = null
                }
                return
            }

            var completedSurahs = 0
            var lastNotifMs = 0L
            var lastNotifPct = -1

            for (sIdx in 0 until totalSurahs) {
                if (audioCancelled.get()) {
                    throw DownloadCancelledException()
                }

                val surahObj = surahsArray.getJSONObject(sIdx)
                val surahId = surahObj.getInt("id")
                val surahName = surahObj.optString("name", "Surah $surahId")
                val versesCount = surahObj.optInt("versesCount", 1).coerceAtLeast(1)
                val surahDir = surahObj.getString("surahDir")
                val baseUrl = surahObj.getString("baseUrl").trimEnd('/')

                File(surahDir).mkdirs()

                updateAudioState {
                    it["status"] = "downloading"
                    it["reciterKey"] = reciterKey
                    it["reciterName"] = reciterName
                    it["surahNumber"] = surahId
                    it["surahName"] = surahName
                    it["progress"] = 0.0
                    it["downloadedAyahs"] = 0
                    it["totalAyahs"] = versesCount
                    it["isBulk"] = isBulk
                    it["bulkCompletedSurahs"] = completedSurahs
                    it["bulkTotalSurahs"] = totalSurahs
                    it["error"] = null
                }

                val paddedSurah = surahId.toString().padStart(3, '0')

                for (ayah in 1..versesCount) {
                    if (audioCancelled.get()) {
                        throw DownloadCancelledException()
                    }

                    val paddedAyah = ayah.toString().padStart(3, '0')
                    val targetFile = File(surahDir, "$paddedAyah.mp3")
                    val tempFile = File(surahDir, "$paddedAyah.mp3.tmp")

                    val alreadyValid = targetFile.exists() && targetFile.length() > 0L
                    if (!alreadyValid) {
                        val url = "$baseUrl/$paddedSurah$paddedAyah.mp3"
                        downloadSingleWithRetry(
                            url = url,
                            destFile = targetFile,
                            tempFile = tempFile,
                            cancelFlag = audioCancelled,
                            connSetter = { activeAudioConn = it },
                            maxAttempts = 2
                        ) { bytesRead, totalBytes ->
                            val ayahFrac = if (totalBytes > 0) {
                                (bytesRead.toDouble() / totalBytes.toDouble()).coerceIn(0.0, 1.0)
                            } else {
                                0.0
                            }
                            val surahFrac = ((ayah - 1) + ayahFrac) / versesCount.toDouble()
                            val overallFrac = if (isBulk) {
                                (completedSurahs + surahFrac) / totalSurahs.toDouble()
                            } else {
                                surahFrac
                            }
                            val pct = (overallFrac * 100).toInt().coerceIn(0, 100)
                            val now = System.currentTimeMillis()
                            if (now - lastNotifMs >= 250 || pct != lastNotifPct) {
                                lastNotifMs = now
                                lastNotifPct = pct
                                updateAudioState {
                                    it["progress"] = surahFrac
                                    it["downloadedAyahs"] = ayah - 1
                                    it["totalAyahs"] = versesCount
                                }
                                val title = if (isBulk) {
                                    "Downloading Audio (${completedSurahs + 1}/$totalSurahs)"
                                } else {
                                    "Downloading $surahName"
                                }
                                val subtitle = "$reciterName • Ayah $ayah/$versesCount"
                                val notif = buildProgressNotification(
                                    notifId = NOTIF_ID_AUDIO,
                                    title = title,
                                    subtitle = subtitle,
                                    progressPercent = pct,
                                    indeterminate = false,
                                    cancelAction = ACTION_CANCEL_AUDIO,
                                    target = "audio"
                                )
                                promoteOrUpdateSlot(NOTIF_ID_AUDIO, notif)
                            }
                        }
                    }

                    val surahFracDone = ayah.toDouble() / versesCount.toDouble()
                    val overallFracDone = if (isBulk) {
                        (completedSurahs + surahFracDone) / totalSurahs.toDouble()
                    } else {
                        surahFracDone
                    }
                    val pctDone = (overallFracDone * 100).toInt().coerceIn(0, 100)
                    val now = System.currentTimeMillis()
                    if (ayah == versesCount || now - lastNotifMs >= 200 || pctDone != lastNotifPct) {
                        lastNotifMs = now
                        lastNotifPct = pctDone
                        updateAudioState {
                            it["progress"] = surahFracDone
                            it["downloadedAyahs"] = ayah
                            it["totalAyahs"] = versesCount
                        }
                        val title = if (isBulk) {
                            "Downloading $surahName (${completedSurahs + 1}/$totalSurahs)"
                        } else {
                            "Downloading $surahName"
                        }
                        val notifPct = if (isBulk) {
                            (surahFracDone * 100).toInt().coerceIn(0, 100)
                        } else {
                            pctDone
                        }
                        val subtitle = "$reciterName • Ayah $ayah/$versesCount"
                        val notif = buildProgressNotification(
                            notifId = NOTIF_ID_AUDIO,
                            title = title,
                            subtitle = subtitle,
                            progressPercent = notifPct,
                            indeterminate = false,
                            cancelAction = ACTION_CANCEL_AUDIO,
                            target = "audio"
                        )
                        promoteOrUpdateSlot(NOTIF_ID_AUDIO, notif)
                    }
                }

                completedSurahs++
                val tick = audioCompletionCounter.incrementAndGet()
                updateAudioState {
                    it["bulkCompletedSurahs"] = completedSurahs
                    it["lastCompletedSurahId"] = surahId
                    it["completionTick"] = tick
                }
            }

            val finalTick = audioCompletionCounter.incrementAndGet()
            updateAudioState {
                it["status"] = "completed"
                it["surahNumber"] = 0
                it["progress"] = 0.0
                it["downloadedAyahs"] = 0
                it["totalAyahs"] = 0
                it["isBulk"] = false
                it["bulkCompletedSurahs"] = completedSurahs
                it["bulkTotalSurahs"] = totalSurahs
                it["completionTick"] = finalTick
                it["error"] = null
            }

            val summaryBody = if (isBulk) {
                "$reciterName • $completedSurahs Surah(s) ready for offline listening."
            } else {
                val firstSurahName = surahsArray.getJSONObject(0).optString("name", "Surah")
                "$reciterName • $firstSurahName is ready for offline listening."
            }
            showResultNotification(
                notifId = NOTIF_ID_AUDIO_RESULT,
                title = "Recitation Download Complete",
                body = summaryBody,
                success = true,
                target = "audio"
            )
        } catch (e: DownloadCancelledException) {
            val tick = audioCompletionCounter.incrementAndGet()
            updateAudioState {
                it["status"] = "cancelled"
                it["surahNumber"] = 0
                it["progress"] = 0.0
                it["isBulk"] = false
                it["completionTick"] = tick
                it["error"] = null
            }
        } catch (e: Exception) {
            if (audioCancelled.get()) {
                val tick = audioCompletionCounter.incrementAndGet()
                updateAudioState {
                    it["status"] = "cancelled"
                    it["surahNumber"] = 0
                    it["progress"] = 0.0
                    it["isBulk"] = false
                    it["completionTick"] = tick
                    it["error"] = null
                }
            } else {
                val msg = "Download failed. Please check your internet connection."
                val tick = audioCompletionCounter.incrementAndGet()
                updateAudioState {
                    it["status"] = "failed"
                    it["surahNumber"] = 0
                    it["progress"] = 0.0
                    it["isBulk"] = false
                    it["completionTick"] = tick
                    it["error"] = msg
                }
                showResultNotification(
                    notifId = NOTIF_ID_AUDIO_RESULT,
                    title = "Recitation Download Failed",
                    body = msg,
                    success = false,
                    target = "audio"
                )
            }
        } finally {
            activeAudioConn = null
            quietDelete(jobFile)
            audioRunning.set(false)
            releaseSlot(NOTIF_ID_AUDIO)
        }
    }

    private fun runSetupJob(jobFilePath: String) {
        var handoffToDart = false
        try {
            notificationManager.cancel(NOTIF_ID_SETUP_RESULT)
            val jobFile = File(jobFilePath)
            val root = JSONObject(jobFile.readText())
            val completionMarkerPath = root.getString("completionMarkerPath")
            val stepsArray = root.optJSONArray("steps") ?: JSONArray()
            val totalFiles = stepsArray.length()

            var lastUpdateMs = 0L
            var lastPct = -1

            for (i in 0 until totalFiles) {
                if (setupCancelled.get()) {
                    throw DownloadCancelledException()
                }
                val step = stepsArray.getJSONObject(i)
                val stepIndex = step.optInt("stepIndex", 0)
                val label = step.optString("label", "Downloading resources...")
                val primaryUrl = step.getString("primaryUrl")
                val fallbackUrl = step.optString("fallbackUrl", "")
                val destPath = step.getString("destPath")
                val isOptional = step.optBoolean("optional", false)

                val destFile = File(destPath)
                destFile.parentFile?.mkdirs()

                if (destFile.exists() && destFile.length() > 0L) {
                    val overallDone = ((i + 1).toDouble() / totalFiles.toDouble()) * 0.70
                    val pct = (overallDone * 100).toInt().coerceIn(0, 70)
                    updateSetupState {
                        it["status"] = "downloading"
                        it["progress"] = overallDone
                        it["currentStepIndex"] = stepIndex
                        it["stepName"] = label
                    }
                    val notif = buildProgressNotification(
                        notifId = NOTIF_ID_SETUP,
                        title = "Setting up Al-Quran",
                        subtitle = label,
                        progressPercent = pct,
                        indeterminate = false,
                        cancelAction = ACTION_CANCEL_SETUP,
                        target = "setup"
                    )
                    promoteOrUpdateSlot(NOTIF_ID_SETUP, notif)
                    continue
                }

                val partFile = File("$destPath.tmp")
                val ok = try {
                    downloadWithFallback(
                        primaryUrl = primaryUrl,
                        fallbackUrl = fallbackUrl.takeIf { it.isNotBlank() },
                        destFile = destFile,
                        partFile = partFile,
                        cancelFlag = setupCancelled,
                        connSetter = { activeSetupConn = it }
                    ) { bytesRead, totalBytes ->
                        val fileFrac = if (totalBytes > 0) {
                            (bytesRead.toDouble() / totalBytes.toDouble()).coerceIn(0.0, 1.0)
                        } else {
                            0.0
                        }
                        val overall = ((i + fileFrac) / totalFiles.toDouble()) * 0.70
                        val pct = (overall * 100).toInt().coerceIn(0, 70)
                        val now = System.currentTimeMillis()
                        if (now - lastUpdateMs >= 250 || pct != lastPct) {
                            lastUpdateMs = now
                            lastPct = pct
                            updateSetupState {
                                it["status"] = "downloading"
                                it["progress"] = overall
                                it["currentStepIndex"] = stepIndex
                                it["stepName"] = label
                            }
                            val notif = buildProgressNotification(
                                notifId = NOTIF_ID_SETUP,
                                title = "Setting up Al-Quran",
                                subtitle = label,
                                progressPercent = pct,
                                indeterminate = totalBytes <= 0,
                                cancelAction = ACTION_CANCEL_SETUP,
                                target = "setup"
                            )
                            promoteOrUpdateSlot(NOTIF_ID_SETUP, notif)
                        }
                    }
                } catch (e: DownloadCancelledException) {
                    throw e
                } catch (e: Exception) {
                    if (isOptional && !setupCancelled.get()) {
                        false
                    } else {
                        throw e
                    }
                }

                if (setupCancelled.get() || (!ok && !isOptional)) {
                    throw DownloadCancelledException()
                }
            }

            // Write completion marker so Dart can import offline even if app was swiped closed
            val markerFile = File(completionMarkerPath)
            markerFile.parentFile?.mkdirs()
            val markerJson = JSONObject().apply {
                put("completedAt", System.currentTimeMillis())
                put("jobFilePath", jobFilePath)
            }
            markerFile.writeText(markerJson.toString())

            updateSetupState {
                it["status"] = "downloaded"
                it["progress"] = 0.70
                it["currentStepIndex"] = 0
                it["stepName"] = "Installing resources..."
                it["jobFilePath"] = jobFilePath
                it["error"] = null
            }

            if (isEventSinkAttached()) {
                handoffToDart = true
                val installNotif = buildProgressNotification(
                    notifId = NOTIF_ID_SETUP,
                    title = "Setting up Al-Quran",
                    subtitle = "Installing offline databases...",
                    progressPercent = 70,
                    indeterminate = false,
                    cancelAction = null,
                    target = "setup"
                )
                promoteOrUpdateSlot(NOTIF_ID_SETUP, installNotif)
                scheduleSetupWatchdog()
            } else {
                showResultNotification(
                    notifId = NOTIF_ID_SETUP_RESULT,
                    title = "Al-Quran Setup Ready",
                    body = "Setup downloads finished. Tap to open Al-Quran.",
                    success = true,
                    target = "setup"
                )
            }
        } catch (e: DownloadCancelledException) {
            updateSetupState {
                it["status"] = "cancelled"
                it["progress"] = 0.0
                it["stepName"] = ""
                it["error"] = null
            }
        } catch (e: Exception) {
            if (setupCancelled.get()) {
                updateSetupState {
                    it["status"] = "cancelled"
                    it["progress"] = 0.0
                    it["stepName"] = ""
                    it["error"] = null
                }
            } else {
                val msg = e.message?.takeIf { it.isNotBlank() }
                    ?: "Failed to download setup resources. Please check your connection."
                updateSetupState {
                    it["status"] = "failed"
                    it["progress"] = 0.0
                    it["stepName"] = "Download Failed"
                    it["error"] = msg
                }
                showResultNotification(
                    notifId = NOTIF_ID_SETUP_RESULT,
                    title = "Al-Quran Setup Failed",
                    body = msg,
                    success = false,
                    target = "setup"
                )
            }
        } finally {
            activeSetupConn = null
            setupRunning.set(false)
            if (!handoffToDart) {
                releaseSlot(NOTIF_ID_SETUP)
            }
        }
    }

    private fun scheduleSetupWatchdog() {
        cancelSetupWatchdog()
        val runnable = Runnable {
            val stillPending = synchronized(slotLock) {
                activeForegroundNotifications.containsKey(NOTIF_ID_SETUP)
            }
            if (stillPending && !setupRunning.get()) {
                releaseSlot(NOTIF_ID_SETUP)
                showResultNotification(
                    notifId = NOTIF_ID_SETUP_RESULT,
                    title = "Al-Quran Setup Ready",
                    body = "Setup downloads finished. Tap to finish setup.",
                    success = true,
                    target = "setup"
                )
            }
        }
        setupWatchdogRunnable = runnable
        mainHandler.postDelayed(runnable, 30_000L)
    }

    private fun cancelSetupWatchdog() {
        setupWatchdogRunnable?.let { mainHandler.removeCallbacks(it) }
        setupWatchdogRunnable = null
    }

    private fun downloadSingleWithRetry(
        url: String,
        destFile: File,
        tempFile: File,
        cancelFlag: AtomicBoolean,
        connSetter: (HttpURLConnection?) -> Unit,
        maxAttempts: Int,
        onProgress: (Long, Long) -> Unit
    ) {
        var lastException: Exception? = null
        for (attempt in 1..maxAttempts) {
            if (cancelFlag.get()) throw DownloadCancelledException()
            try {
                downloadToFileWithRedirects(
                    initialUrl = url,
                    partFile = tempFile,
                    cancelFlag = cancelFlag,
                    connSetter = connSetter,
                    onProgress = onProgress
                )
                if (!tempFile.exists() || tempFile.length() <= 0L) {
                    throw IOException("Downloaded file is empty")
                }
                if (destFile.exists()) {
                    destFile.delete()
                }
                if (!tempFile.renameTo(destFile)) {
                    tempFile.copyTo(destFile, overwrite = true)
                    tempFile.delete()
                }
                return
            } catch (e: DownloadCancelledException) {
                quietDelete(tempFile)
                throw e
            } catch (e: Exception) {
                quietDelete(tempFile)
                lastException = e
            }
        }
        throw lastException ?: IOException("Failed to download $url")
    }

    private fun downloadWithFallback(
        primaryUrl: String,
        fallbackUrl: String?,
        destFile: File,
        partFile: File,
        cancelFlag: AtomicBoolean,
        connSetter: (HttpURLConnection?) -> Unit,
        onProgress: (Long, Long) -> Unit
    ): Boolean {
        val urls = mutableListOf(primaryUrl)
        if (!fallbackUrl.isNullOrBlank() && fallbackUrl != primaryUrl) {
            urls.add(fallbackUrl)
        }

        var lastError: Exception? = null
        for (url in urls) {
            if (cancelFlag.get()) {
                throw DownloadCancelledException()
            }
            try {
                quietDelete(partFile)
                downloadToFileWithRedirects(
                    initialUrl = url,
                    partFile = partFile,
                    cancelFlag = cancelFlag,
                    connSetter = connSetter,
                    onProgress = onProgress
                )
                if (cancelFlag.get()) {
                    quietDelete(partFile)
                    throw DownloadCancelledException()
                }
                if (!partFile.exists() || partFile.length() <= 0L) {
                    throw IOException("Empty download response")
                }
                if (destFile.exists()) {
                    destFile.delete()
                }
                if (!partFile.renameTo(destFile)) {
                    partFile.copyTo(destFile, overwrite = true)
                    partFile.delete()
                }
                return true
            } catch (e: DownloadCancelledException) {
                quietDelete(partFile)
                throw e
            } catch (e: Exception) {
                quietDelete(partFile)
                lastError = e
            }
        }
        throw lastError ?: IOException("Download failed")
    }

    private fun downloadToFileWithRedirects(
        initialUrl: String,
        partFile: File,
        cancelFlag: AtomicBoolean,
        connSetter: (HttpURLConnection?) -> Unit,
        onProgress: (Long, Long) -> Unit
    ) {
        var currentUrl = initialUrl
        var redirects = 0
        var conn: HttpURLConnection? = null

        try {
            while (true) {
                if (cancelFlag.get()) throw DownloadCancelledException()
                val connection = (URL(currentUrl).openConnection() as HttpURLConnection).apply {
                    instanceFollowRedirects = false
                    connectTimeout = 25_000
                    readTimeout = 90_000
                    requestMethod = "GET"
                    setRequestProperty("Accept-Encoding", "identity")
                }
                conn = connection
                connSetter(connection)
                connection.connect()

                val code = connection.responseCode
                if (code in 300..399) {
                    val location = connection.getHeaderField("Location")
                    connection.disconnect()
                    conn = null
                    connSetter(null)
                    if (location.isNullOrBlank() || redirects >= 5) {
                        throw IOException("Invalid or too many HTTP redirects ($code)")
                    }
                    currentUrl = URL(URL(currentUrl), location).toString()
                    redirects++
                    continue
                }

                if (code !in 200..299) {
                    throw IOException("HTTP $code while downloading $currentUrl")
                }

                val totalBytes = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    connection.contentLengthLong
                } else {
                    connection.contentLength.toLong()
                }

                partFile.parentFile?.mkdirs()
                BufferedInputStream(connection.inputStream, 16 * 1024).use { input ->
                    FileOutputStream(partFile).use { output ->
                        val buffer = ByteArray(16 * 1024)
                        var totalRead = 0L
                        while (true) {
                            if (cancelFlag.get()) {
                                throw DownloadCancelledException()
                            }
                            val read = input.read(buffer)
                            if (read == -1) break
                            output.write(buffer, 0, read)
                            totalRead += read
                            onProgress(totalRead, totalBytes)
                        }
                        output.fd.sync()
                    }
                }
                return
            }
        } finally {
            connSetter(null)
            try {
                conn?.disconnect()
            } catch (_: Exception) {
            }
        }
    }

    private fun extractZipSafely(
        zipFile: File,
        baseDir: File,
        readyMarkerFile: String,
        cancelFlag: AtomicBoolean,
        onProgress: (Double) -> Unit
    ) {
        val canonicalBase = baseDir.canonicalFile
        ZipFile(zipFile).use { zip ->
            val totalEntries = zip.size().coerceAtLeast(1)
            val entries = zip.entries()
            var index = 0
            val buffer = ByteArray(32 * 1024)

            while (entries.hasMoreElements()) {
                if (cancelFlag.get()) {
                    throw DownloadCancelledException()
                }
                val entry = entries.nextElement()
                index++
                var name = entry.name.replace("\\", "/")
                if (name.startsWith("KFGQPC_V4_layout/")) {
                    name = name.removePrefix("KFGQPC_V4_layout/")
                }
                if (name.trim().isEmpty()) {
                    continue
                }

                val outFile = File(canonicalBase, name).canonicalFile
                val basePathWithSep = canonicalBase.path.let {
                    if (it.endsWith(File.separator)) it else "$it${File.separator}"
                }
                if (outFile.path != canonicalBase.path && !outFile.path.startsWith(basePathWithSep)) {
                    continue
                }

                if (entry.isDirectory) {
                    outFile.mkdirs()
                } else {
                    outFile.parentFile?.mkdirs()
                    zip.getInputStream(entry).use { input ->
                        FileOutputStream(outFile).use { output ->
                            while (true) {
                                if (cancelFlag.get()) {
                                    throw DownloadCancelledException()
                                }
                                val count = input.read(buffer)
                                if (count == -1) break
                                output.write(buffer, 0, count)
                            }
                        }
                    }
                }

                if (index % 15 == 0 || index == totalEntries) {
                    onProgress(index.toDouble() / totalEntries.toDouble())
                }
            }

            if (cancelFlag.get()) {
                throw DownloadCancelledException()
            }
            File(canonicalBase, readyMarkerFile).writeText("ok")
        }
    }

    private fun ensureForegroundPlaceholderIfEmpty(notifId: Int) {
        val notif = buildProgressNotification(
            notifId = notifId,
            title = "Al-Quran Downloads",
            subtitle = "Finishing...",
            progressPercent = 0,
            indeterminate = true,
            cancelAction = null,
            target = "mushaf"
        )
        promoteOrUpdateSlot(notifId, notif)
    }

    private fun promoteOrUpdateSlot(notifId: Int, notification: Notification) {
        synchronized(slotLock) {
            activeForegroundNotifications[notifId] = notification
            acquireWakeLock()
            if (currentForegroundNotifId == null || currentForegroundNotifId == notifId) {
                currentForegroundNotifId = notifId
                val fgsType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
                } else {
                    0
                }
                ServiceCompat.startForeground(this, notifId, notification, fgsType)
            } else {
                notificationManager.notify(notifId, notification)
            }
        }
    }

    private fun releaseSlot(notifId: Int) {
        synchronized(slotLock) {
            activeForegroundNotifications.remove(notifId)
            notificationManager.cancel(notifId)

            if (activeForegroundNotifications.isEmpty()) {
                currentForegroundNotifId = null
                releaseWakeLock()
                ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
                stopSelf()
            } else if (currentForegroundNotifId == notifId) {
                val next = activeForegroundNotifications.entries.first()
                currentForegroundNotifId = next.key
                val fgsType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
                } else {
                    0
                }
                ServiceCompat.startForeground(this, next.key, next.value, fgsType)
            }
        }
    }

    private fun acquireWakeLock() {
        try {
            if (wakeLock == null) {
                val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                wakeLock = pm.newWakeLock(
                    PowerManager.PARTIAL_WAKE_LOCK,
                    "AlQuran::DownloadWakeLock"
                ).apply {
                    setReferenceCounted(false)
                }
            }
            if (wakeLock?.isHeld == false) {
                wakeLock?.acquire(60 * 60 * 1000L)
            }
        } catch (_: Exception) {
        }
    }

    private fun releaseWakeLock() {
        try {
            if (wakeLock?.isHeld == true) {
                wakeLock?.release()
            }
        } catch (_: Exception) {
        }
    }

    private fun buildProgressNotification(
        notifId: Int,
        title: String,
        subtitle: String,
        progressPercent: Int,
        indeterminate: Boolean,
        cancelAction: String?,
        target: String
    ): Notification {
        val builder = NotificationCompat.Builder(this, CHANNEL_PROGRESS)
            .setSmallIcon(android.R.drawable.stat_sys_download)
            .setContentTitle(title)
            .setContentText(subtitle)
            .setGroup("quran_dl_slot_$notifId")
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setCategory(NotificationCompat.CATEGORY_PROGRESS)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setProgress(100, progressPercent.coerceIn(0, 100), indeterminate)
            .setContentIntent(createTapIntent(notifId, target))

        if (!indeterminate) {
            builder.setSubText("$progressPercent%")
        }

        if (cancelAction != null) {
            val cancelIntent = Intent(this, QuranDownloadService::class.java).apply {
                action = cancelAction
            }
            val cancelPendingIntent = PendingIntent.getService(
                this,
                notifId + 50,
                cancelIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            builder.addAction(0, "Cancel", cancelPendingIntent)
        }

        return builder.build()
    }

    private fun showResultNotification(
        notifId: Int,
        title: String,
        body: String,
        success: Boolean,
        target: String
    ) {
        val icon = if (success) {
            android.R.drawable.stat_sys_download_done
        } else {
            android.R.drawable.stat_notify_error
        }
        val notif = NotificationCompat.Builder(this, CHANNEL_STATUS)
            .setSmallIcon(icon)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setGroup("quran_dl_slot_$notifId")
            .setAutoCancel(true)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setContentIntent(createTapIntent(notifId, target))
            .build()

        try {
            notificationManager.notify(notifId, notif)
        } catch (_: Exception) {
        }
    }

    private fun createTapIntent(requestCode: Int, target: String): PendingIntent {
        val launchIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_DOWNLOAD_TARGET, target)
        }
        return PendingIntent.getActivity(
            this,
            requestCode,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val progressChannel = NotificationChannel(
                CHANNEL_PROGRESS,
                "Downloads in Progress",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Shows progress for Mushaf, audio recitation, and setup downloads"
                setShowBadge(false)
                setSound(null, null)
                enableVibration(false)
            }
            notificationManager.createNotificationChannel(progressChannel)

            val statusChannel = NotificationChannel(
                CHANNEL_STATUS,
                "Download Status",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "Alerts when Mushaf, audio recitation, or setup downloads finish"
            }
            notificationManager.createNotificationChannel(statusChannel)
        }
    }

    private fun disconnectQuietly(conn: HttpURLConnection?) {
        if (conn == null) return
        executor.execute {
            try {
                conn.disconnect()
            } catch (_: Exception) {
            }
        }
    }

    private fun quietDelete(file: File?) {
        try {
            if (file != null && file.exists()) {
                file.delete()
            }
        } catch (_: Exception) {
        }
    }

    private fun formatBytesMb(bytes: Long): String {
        val mb = bytes.toDouble() / (1024.0 * 1024.0)
        return String.format(Locale.US, "%.1f MB", mb)
    }

    private class DownloadCancelledException : Exception()
}
