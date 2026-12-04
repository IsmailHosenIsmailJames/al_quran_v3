package com.ismail_hosen_james.al_quran_v3

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.GeomagneticField
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.Ringtone
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import androidx.core.content.ContextCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.math.roundToInt

class MainActivity : AudioServiceActivity() {
    private val CHANNEL = "com.ismail_hosen_james.al_quran_v3/ringtone"
    private val LOCATION_CHANNEL = "com.ismail_hosen_james.al_quran_v3/location"
    private val DOWNLOAD_CHANNEL = "com.ismail_hosen_james.al_quran_v3/downloads"
    private val DOWNLOAD_EVENT_CHANNEL = "com.ismail_hosen_james.al_quran_v3/download_events"
    private val RINGTONE_PICKER_REQUEST_CODE = 9912

    private var pendingResult: MethodChannel.Result? = null
    private var ringtoneChannel: MethodChannel? = null
    private var downloadChannel: MethodChannel? = null
    private var downloadEventSink: EventChannel.EventSink? = null
    private var pendingDownloadTarget: String? = null
    private var currentRingtone: Ringtone? = null
    private var currentMediaPlayer: MediaPlayer? = null
    private var audioFocusRequest: AudioFocusRequest? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var ringtoneWatchRunnable: Runnable? = null
    private var fadeInRunnable: Runnable? = null
    private var previousAlarmVolume: Int? = null

    private val audioFocusChangeListener = AudioManager.OnAudioFocusChangeListener { focusChange ->
        when (focusChange) {
            AudioManager.AUDIOFOCUS_LOSS,
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT,
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK -> {
                stopRingtone(notifyFlutter = true)
            }
        }
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        pendingDownloadTarget = intent?.getStringExtra(QuranDownloadService.EXTRA_DOWNLOAD_TARGET)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                android.view.WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                android.view.WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                android.view.WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD
            )
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val target = intent.getStringExtra(QuranDownloadService.EXTRA_DOWNLOAD_TARGET)
        if (!target.isNullOrEmpty()) {
            val sink = downloadEventSink
            if (sink != null) {
                mainHandler.post {
                    try {
                        sink.success(mapOf("type" to "navigate", "target" to target))
                    } catch (_: Exception) {
                        pendingDownloadTarget = target
                    }
                }
            } else {
                pendingDownloadTarget = target
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        ringtoneChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "openRingtonePicker" -> {
                        openRingtonePicker(call, result)
                    }
                    "playRingtone" -> {
                        playRingtone(call, result)
                    }
                    "stopRingtone" -> {
                        stopRingtone(notifyFlutter = false)
                        result.success(true)
                    }
                    "getRingtones" -> {
                        getRingtones(result)
                    }
                    "createOrUpdateNotificationChannel" -> {
                        createOrUpdateNotificationChannel(call, result)
                    }
                    "deleteNotificationChannel" -> {
                        deleteNotificationChannel(call, result)
                    }
                    "getMagneticDeclination" -> {
                        getMagneticDeclination(call, result)
                    }
                    "canUseFullScreenIntent" -> {
                        canUseFullScreenIntent(result)
                    }
                    "openFullScreenIntentSettings" -> {
                        openFullScreenIntentSettings(result)
                    }
                    "isIgnoringBatteryOptimizations" -> {
                        isIgnoringBatteryOptimizations(result)
                    }
                    "requestIgnoreBatteryOptimizations" -> {
                        requestIgnoreBatteryOptimizations(result)
                    }
                    "getDevicePowerInfo" -> {
                        getDevicePowerInfo(result)
                    }
                    "openOemBackgroundSettings" -> {
                        openOemBackgroundSettings(result)
                    }
                    "isInCall" -> {
                        isInCall(result)
                    }
                    else -> {
                        result.notImplemented()
                    }
                }
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LOCATION_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isLocationServiceEnabled" -> isLocationServiceEnabled(result)
                    "openLocationSettings" -> openLocationSettings(result)
                    "getCurrentPosition" -> getCurrentPosition(result)
                    else -> result.notImplemented()
                }
            }

        downloadChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DOWNLOAD_CHANNEL).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "startMushafDownload" -> {
                        val intent = Intent(this, QuranDownloadService::class.java).apply {
                            action = QuranDownloadService.ACTION_START_MUSHAF
                            putExtra(QuranDownloadService.EXTRA_PRIMARY_URL, call.argument<String>("primaryUrl"))
                            putExtra(QuranDownloadService.EXTRA_FALLBACK_URL, call.argument<String>("fallbackUrl"))
                            putExtra(QuranDownloadService.EXTRA_ZIP_FILE_PATH, call.argument<String>("zipFilePath"))
                            putExtra(QuranDownloadService.EXTRA_BASE_DIR_PATH, call.argument<String>("baseDirPath"))
                            putExtra(QuranDownloadService.EXTRA_READY_MARKER_FILE, call.argument<String>("readyMarkerFile"))
                        }
                        ContextCompat.startForegroundService(this, intent)
                        result.success(true)
                    }
                    "cancelMushafDownload" -> {
                        val intent = Intent(this, QuranDownloadService::class.java).apply {
                            action = QuranDownloadService.ACTION_CANCEL_MUSHAF
                        }
                        try {
                            startService(intent)
                        } catch (_: Exception) {}
                        result.success(true)
                    }
                    "startAudioDownload" -> {
                        val intent = Intent(this, QuranDownloadService::class.java).apply {
                            action = QuranDownloadService.ACTION_START_AUDIO
                            putExtra(QuranDownloadService.EXTRA_JOB_FILE_PATH, call.argument<String>("jobFilePath"))
                        }
                        ContextCompat.startForegroundService(this, intent)
                        result.success(true)
                    }
                    "cancelAudioDownload" -> {
                        val intent = Intent(this, QuranDownloadService::class.java).apply {
                            action = QuranDownloadService.ACTION_CANCEL_AUDIO
                        }
                        try {
                            startService(intent)
                        } catch (_: Exception) {}
                        result.success(true)
                    }
                    "startSetupDownload" -> {
                        val intent = Intent(this, QuranDownloadService::class.java).apply {
                            action = QuranDownloadService.ACTION_START_SETUP
                            putExtra(QuranDownloadService.EXTRA_JOB_FILE_PATH, call.argument<String>("jobFilePath"))
                        }
                        ContextCompat.startForegroundService(this, intent)
                        result.success(true)
                    }
                    "cancelSetupDownload" -> {
                        val intent = Intent(this, QuranDownloadService::class.java).apply {
                            action = QuranDownloadService.ACTION_CANCEL_SETUP
                        }
                        try {
                            startService(intent)
                        } catch (_: Exception) {}
                        result.success(true)
                    }
                    "updateSetupNotification" -> {
                        val intent = Intent(this, QuranDownloadService::class.java).apply {
                            action = QuranDownloadService.ACTION_UPDATE_SETUP_STAGE
                            putExtra(QuranDownloadService.EXTRA_PROGRESS, call.argument<Double>("progress") ?: 0.75)
                            putExtra(QuranDownloadService.EXTRA_STEP_NAME, call.argument<String>("stepName") ?: "Installing resources...")
                            putExtra(QuranDownloadService.EXTRA_STEP_INDEX, call.argument<Int>("stepIndex") ?: 0)
                        }
                        try {
                            startService(intent)
                        } catch (_: Exception) {}
                        result.success(true)
                    }
                    "finishSetupNotification" -> {
                        val intent = Intent(this, QuranDownloadService::class.java).apply {
                            action = QuranDownloadService.ACTION_FINISH_SETUP
                            putExtra(QuranDownloadService.EXTRA_SUCCESS, call.argument<Boolean>("success") ?: true)
                            putExtra(QuranDownloadService.EXTRA_MESSAGE, call.argument<String>("message"))
                            putExtra(
                                QuranDownloadService.EXTRA_SHOW_NOTIFICATION,
                                call.argument<Boolean>("showNotification") ?: true
                            )
                        }
                        try {
                            startService(intent)
                        } catch (_: Exception) {}
                        result.success(true)
                    }
                    "getDownloadSnapshot" -> {
                        result.success(QuranDownloadService.getSnapshot())
                    }
                    "consumePendingNavigationTarget" -> {
                        val target = pendingDownloadTarget
                        pendingDownloadTarget = null
                        result.success(target)
                    }
                    else -> {
                        result.notImplemented()
                    }
                }
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, DOWNLOAD_EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    downloadEventSink = events
                    QuranDownloadService.setEventSink(events)
                }

                override fun onCancel(arguments: Any?) {
                    downloadEventSink = null
                    QuranDownloadService.setEventSink(null)
                }
            }
        )
    }

    private fun openRingtonePicker(call: MethodCall, result: MethodChannel.Result) {
        if (pendingResult != null) {
            result.error("ALREADY_ACTIVE", "A ringtone picker is already open", null)
            return
        }
        pendingResult = result

        val currentUriStr = call.argument<String>("currentUri")
        val titleStr = call.argument<String>("title") ?: "Select Prayer Reminder Sound"

        val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER).apply {
            putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALL)
            putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, true)
            putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
            putExtra(RingtoneManager.EXTRA_RINGTONE_TITLE, titleStr)
            if (!currentUriStr.isNullOrEmpty()) {
                try {
                    putExtra(RingtoneManager.EXTRA_RINGTONE_EXISTING_URI, Uri.parse(currentUriStr))
                } catch (_: Exception) {}
            }
        }

        try {
            startActivityForResult(intent, RINGTONE_PICKER_REQUEST_CODE)
        } catch (e: Exception) {
            pendingResult = null
            result.error("PICKER_ERROR", e.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode == RINGTONE_PICKER_REQUEST_CODE) {
            val res = pendingResult
            pendingResult = null

            if (res != null) {
                if (resultCode == Activity.RESULT_OK && data != null) {
                    @Suppress("DEPRECATION")
                    val uri: Uri? = data.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
                    if (uri != null) {
                        val title = try {
                            RingtoneManager.getRingtone(this, uri)?.getTitle(this) ?: "Custom Sound"
                        } catch (_: Exception) {
                            "Custom Sound"
                        }
                        res.success(mapOf("uri" to uri.toString(), "title" to title))
                    } else {
                        // Default sound chosen in picker
                        res.success(mapOf("uri" to "", "title" to "Default"))
                    }
                } else {
                    // Cancelled
                    res.success(null)
                }
            }
        }
    }

    private fun playRingtone(call: MethodCall, result: MethodChannel.Result) {
        val uriStr = call.argument<String>("uri")
        val isAlarm = call.argument<Boolean>("isAlarm") ?: false
        val loop = call.argument<Boolean>("loop") ?: false
        val enforceVolume = call.argument<Boolean>("enforceVolume") ?: false
        val volume = (call.argument<Double>("volume") ?: 1.0).coerceIn(0.05, 1.0)

        Thread {
            try {
                stopRingtone(notifyFlutter = false)

                if (isInCallInternal()) {
                    runOnUiThread { result.success(false) }
                    return@Thread
                }

                val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager

                // Enforce alarm stream volume when configured so alarms are audible
                // even when system alarm or media volume was turned low.
                if (isAlarm && enforceVolume) {
                    try {
                        val maxAlarmVol = audioManager.getStreamMaxVolume(AudioManager.STREAM_ALARM)
                        val currentAlarmVol = audioManager.getStreamVolume(AudioManager.STREAM_ALARM)
                        val targetStreamVol = (maxAlarmVol * volume).roundToInt().coerceIn(1, maxAlarmVol)
                        previousAlarmVolume = currentAlarmVol
                        audioManager.setStreamVolume(AudioManager.STREAM_ALARM, targetStreamVol, 0)
                    } catch (_: Exception) {
                        previousAlarmVolume = null
                    }
                }

                val audioAttributes = AudioAttributes.Builder()
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .setUsage(if (isAlarm) AudioAttributes.USAGE_ALARM else AudioAttributes.USAGE_NOTIFICATION)
                    .apply {
                        if (isAlarm) {
                            setFlags(AudioAttributes.FLAG_AUDIBILITY_ENFORCED)
                        }
                    }
                    .build()

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    val req = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                        .setAudioAttributes(audioAttributes)
                        .setOnAudioFocusChangeListener(audioFocusChangeListener)
                        .build()
                    audioFocusRequest = req
                    audioManager.requestAudioFocus(req)
                } else {
                    @Suppress("DEPRECATION")
                    audioManager.requestAudioFocus(
                        audioFocusChangeListener,
                        if (isAlarm) AudioManager.STREAM_ALARM else AudioManager.STREAM_NOTIFICATION,
                        AudioManager.AUDIOFOCUS_GAIN_TRANSIENT
                    )
                }

                val isAdhan = uriStr == "adhan" || uriStr == "resource://raw/adhan"
                val isDefault = uriStr.isNullOrEmpty() || uriStr == "default" || uriStr == "default_sound" || uriStr == "resource://raw/notification_sound"
                val targetVol = volume.toFloat()

                if (isAdhan || isDefault) {
                    val resName = if (isAdhan) "adhan" else "notification_sound"
                    val rawResId = resources.getIdentifier(resName, "raw", packageName)
                    if (rawResId != 0) {
                        val afd = resources.openRawResourceFd(rawResId)
                        if (afd != null) {
                            val player = MediaPlayer()
                            try {
                                // Set AudioAttributes BEFORE setDataSource/prepare so Android
                                // routes playback through STREAM_ALARM rather than STREAM_MUSIC.
                                player.setAudioAttributes(audioAttributes)
                                player.setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                            } finally {
                                afd.close()
                            }
                            player.isLooping = loop
                            val initialVol = if (isAlarm && loop) (targetVol * 0.2f).coerceAtLeast(0.1f) else targetVol
                            player.setVolume(initialVol, initialVol)
                            player.setOnCompletionListener {
                                if (!loop) {
                                    stopRingtone(notifyFlutter = true)
                                }
                            }
                            player.prepare()
                            player.start()
                            currentMediaPlayer = player

                            if (isAlarm && loop) {
                                startAlarmFadeIn(targetVol)
                            }

                            runOnUiThread { result.success(true) }
                            return@Thread
                        }
                    }
                }

                val uri = when (uriStr) {
                    "system_alarm" -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                    "system_ringtone" -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
                    "system_notification" -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                    else -> if (!uriStr.isNullOrEmpty()) Uri.parse(uriStr) else RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                }

                currentRingtone = RingtoneManager.getRingtone(applicationContext, uri)?.apply {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                        this.audioAttributes = audioAttributes
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                        this.isLooping = loop
                        this.volume = if (isAlarm && loop) (targetVol * 0.2f).coerceAtLeast(0.1f) else targetVol
                    }
                    play()
                }
                if (isAlarm && loop && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && currentRingtone != null) {
                    startAlarmFadeIn(targetVol)
                }
                if (!loop && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && currentRingtone != null) {
                    val watcher = object : Runnable {
                        override fun run() {
                            val active = currentRingtone
                            if (active != null && !active.isPlaying) {
                                stopRingtone(notifyFlutter = true)
                            } else if (active != null) {
                                mainHandler.postDelayed(this, 400)
                            }
                        }
                    }
                    ringtoneWatchRunnable = watcher
                    mainHandler.postDelayed(watcher, 500)
                }
                runOnUiThread { result.success(true) }
            } catch (e: Exception) {
                runOnUiThread { result.error("PLAY_ERROR", e.message, null) }
            }
        }.start()
    }

    private fun startAlarmFadeIn(targetVol: Float) {
        fadeInRunnable?.let { mainHandler.removeCallbacks(it) }
        val steps = 10
        var step = 1
        val runnable = object : Runnable {
            override fun run() {
                if (currentMediaPlayer == null && currentRingtone == null) {
                    fadeInRunnable = null
                    return
                }
                val fraction = (step.toFloat() / steps.toFloat()).coerceIn(0.2f, 1.0f)
                val v = targetVol * fraction
                try {
                    currentMediaPlayer?.setVolume(v, v)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                        currentRingtone?.volume = v
                    }
                } catch (_: Exception) {}
                if (step < steps) {
                    step++
                    mainHandler.postDelayed(this, 250)
                } else {
                    fadeInRunnable = null
                }
            }
        }
        fadeInRunnable = runnable
        mainHandler.postDelayed(runnable, 250)
    }

    private fun stopRingtone(notifyFlutter: Boolean = false) {
        val hadActiveAudio = currentRingtone != null || currentMediaPlayer != null
        ringtoneWatchRunnable?.let { mainHandler.removeCallbacks(it) }
        ringtoneWatchRunnable = null
        fadeInRunnable?.let { mainHandler.removeCallbacks(it) }
        fadeInRunnable = null

        try {
            currentRingtone?.stop()
            currentRingtone = null
        } catch (_: Exception) {}

        try {
            currentMediaPlayer?.stop()
            currentMediaPlayer?.release()
            currentMediaPlayer = null
        } catch (_: Exception) {}

        previousAlarmVolume?.let { prevVol ->
            previousAlarmVolume = null
            try {
                val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
                audioManager.setStreamVolume(AudioManager.STREAM_ALARM, prevVol, 0)
            } catch (_: Exception) {}
        }

        try {
            val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && audioFocusRequest != null) {
                audioManager.abandonAudioFocusRequest(audioFocusRequest!!)
                audioFocusRequest = null
            } else {
                @Suppress("DEPRECATION")
                audioManager.abandonAudioFocus(audioFocusChangeListener)
            }
        } catch (_: Exception) {}

        if (notifyFlutter && hadActiveAudio) {
            mainHandler.post {
                try {
                    ringtoneChannel?.invokeMethod("onRingtoneStopped", null)
                } catch (_: Exception) {}
            }
        }
    }

    private fun isInCallInternal(): Boolean {
        return try {
            val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
            audioManager.mode == AudioManager.MODE_IN_CALL ||
                    audioManager.mode == AudioManager.MODE_IN_COMMUNICATION ||
                    audioManager.mode == AudioManager.MODE_RINGTONE
        } catch (_: Exception) {
            false
        }
    }

    private fun isInCall(result: MethodChannel.Result) {
        result.success(isInCallInternal())
    }

    private fun isIgnoringBatteryOptimizations(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
                result.success(powerManager.isIgnoringBatteryOptimizations(packageName))
            } catch (e: Exception) {
                result.success(true)
            }
        } else {
            result.success(true)
        }
    }

    private fun requestIgnoreBatteryOptimizations(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                val intent = Intent(android.provider.Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                    data = Uri.parse("package:$packageName")
                }
                startActivity(intent)
                result.success(true)
            } catch (e: Exception) {
                result.error("BATTERY_ERROR", e.message, null)
            }
        } else {
            result.success(true)
        }
    }

    private fun getDevicePowerInfo(result: MethodChannel.Result) {
        val ignoring = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
                powerManager.isIgnoringBatteryOptimizations(packageName)
            } catch (_: Exception) {
                true
            }
        } else {
            true
        }
        result.success(
            mapOf(
                "manufacturer" to (Build.MANUFACTURER ?: ""),
                "brand" to (Build.BRAND ?: ""),
                "model" to (Build.MODEL ?: ""),
                "ignoringBatteryOptimizations" to ignoring
            )
        )
    }

    private fun openOemBackgroundSettings(result: MethodChannel.Result) {
        val manufacturer = (Build.MANUFACTURER ?: "").lowercase()
        val candidates = mutableListOf<android.content.ComponentName>()

        when {
            manufacturer.contains("vivo") || manufacturer.contains("iqoo") -> {
                candidates.add(android.content.ComponentName("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.BgStartUpManager"))
                candidates.add(android.content.ComponentName("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity"))
                candidates.add(android.content.ComponentName("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity"))
                candidates.add(android.content.ComponentName("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.PurviewTabActivity"))
                candidates.add(android.content.ComponentName("com.vivo.abe", "com.vivo.applicationbehaviorengine.ui.ExcessivePowerManagerActivity"))
            }
            manufacturer.contains("xiaomi") || manufacturer.contains("redmi") || manufacturer.contains("poco") -> {
                candidates.add(android.content.ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"))
            }
            manufacturer.contains("oppo") || manufacturer.contains("realme") -> {
                candidates.add(android.content.ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"))
                candidates.add(android.content.ComponentName("com.oppo.safe", "com.oppo.safe.permission.startup.StartupAppListActivity"))
                candidates.add(android.content.ComponentName("com.oplus.battery", "com.oplus.powermanager.fuelgaue.PowerControlActivity"))
            }
            manufacturer.contains("oneplus") -> {
                candidates.add(android.content.ComponentName("com.oneplus.security", "com.oneplus.security.chainlaunch.view.ChainLaunchAppListActivity"))
            }
            manufacturer.contains("huawei") || manufacturer.contains("honor") -> {
                candidates.add(android.content.ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"))
                candidates.add(android.content.ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.optimize.process.ProtectActivity"))
            }
            manufacturer.contains("samsung") -> {
                candidates.add(android.content.ComponentName("com.samsung.android.lool", "com.samsung.android.sm.battery.ui.BatteryActivity"))
                candidates.add(android.content.ComponentName("com.samsung.android.sm", "com.samsung.android.sm.battery.ui.BatteryActivity"))
            }
        }

        for (component in candidates) {
            try {
                val intent = Intent().apply {
                    setComponent(component)
                    putExtra("packageName", packageName)
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                if (packageManager.resolveActivity(intent, 0) != null) {
                    startActivity(intent)
                    result.success("oem")
                    return
                }
            } catch (_: Exception) {}
        }

        try {
            val detailsIntent = Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$packageName")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(detailsIntent)
            result.success("app_details")
        } catch (e: Exception) {
            result.error("SETTINGS_ERROR", e.message, null)
        }
    }

    private fun getRingtones(result: MethodChannel.Result) {
        Thread {
            try {
                val ringtoneManager = RingtoneManager(applicationContext)
                ringtoneManager.setType(RingtoneManager.TYPE_NOTIFICATION or RingtoneManager.TYPE_ALARM)
                val cursor = ringtoneManager.cursor
                val list = mutableListOf<Map<String, String>>()

                if (cursor != null) {
                    while (cursor.moveToNext()) {
                        val title = cursor.getString(RingtoneManager.TITLE_COLUMN_INDEX)
                        val uri = ringtoneManager.getRingtoneUri(cursor.position)?.toString() ?: ""
                        list.add(mapOf("title" to title, "uri" to uri))
                    }
                    cursor.close()
                }
                runOnUiThread {
                    result.success(list)
                }
            } catch (e: Exception) {
                runOnUiThread {
                    result.error("QUERY_ERROR", e.message, null)
                }
            }
        }.start()
    }

    private fun createOrUpdateNotificationChannel(call: MethodCall, result: MethodChannel.Result) {
        val channelKey = call.argument<String>("channelKey") ?: "prayer_reminder"
        val channelName = call.argument<String>("channelName") ?: "Prayer Reminders"
        val soundUriStr = call.argument<String>("soundUri")
        val isAlarm = call.argument<Boolean>("isAlarm") ?: false
        val playSound = call.argument<Boolean>("playSound") ?: true

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            try {
                val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

                // If channel exists, delete before recreating to ensure sound update is applied by Android OS
                val existingChannel = notificationManager.getNotificationChannel(channelKey)
                if (existingChannel != null) {
                    notificationManager.deleteNotificationChannel(channelKey)
                }

                val channel = NotificationChannel(
                    channelKey,
                    channelName,
                    NotificationManager.IMPORTANCE_HIGH
                ).apply {
                    description = if (isAlarm) "Full-screen alarm for prayer times" else "Notifications for prayer time reminders"
                    if (playSound) {
                        val soundUri: Uri = when {
                            soundUriStr == "adhan" || soundUriStr == "resource://raw/adhan" -> {
                                val rawResId = resources.getIdentifier("adhan", "raw", packageName)
                                if (rawResId != 0) {
                                    Uri.parse("android.resource://$packageName/$rawResId")
                                } else {
                                    RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                                }
                            }
                            soundUriStr.isNullOrEmpty() || soundUriStr == "default" || soundUriStr == "default_sound" || soundUriStr == "resource://raw/notification_sound" -> {
                                val rawResId = resources.getIdentifier("notification_sound", "raw", packageName)
                                if (rawResId != 0) {
                                    Uri.parse("android.resource://$packageName/$rawResId")
                                } else {
                                    RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                                }
                            }
                            soundUriStr == "system_alarm" -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                            soundUriStr == "system_ringtone" -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
                            soundUriStr == "system_notification" -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                            else -> Uri.parse(soundUriStr)
                        }

                        val audioAttributes = AudioAttributes.Builder()
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .setUsage(if (isAlarm) AudioAttributes.USAGE_ALARM else AudioAttributes.USAGE_NOTIFICATION)
                            .apply {
                                if (isAlarm) {
                                    setFlags(AudioAttributes.FLAG_AUDIBILITY_ENFORCED)
                                }
                            }
                            .build()
                        setSound(soundUri, audioAttributes)
                        enableVibration(true)
                    } else {
                        setSound(null, null)
                        enableVibration(false)
                    }
                    enableLights(true)
                    setShowBadge(true)
                    if (isAlarm) {
                        setBypassDnd(true)
                    }
                }

                notificationManager.createNotificationChannel(channel)
                result.success(true)
            } catch (e: Exception) {
                result.error("CHANNEL_ERROR", e.message, null)
            }
        } else {
            result.success(true)
        }
    }

    private fun deleteNotificationChannel(call: MethodCall, result: MethodChannel.Result) {
        val channelKey = call.argument<String>("channelKey")
        if (channelKey.isNullOrEmpty() || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            result.success(false)
            return
        }
        try {
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.deleteNotificationChannel(channelKey)
            result.success(true)
        } catch (_: Exception) {
            result.success(false)
        }
    }

    private fun getMagneticDeclination(call: MethodCall, result: MethodChannel.Result) {
        try {
            val lat = (call.argument<Double>("latitude") ?: 0.0).toFloat()
            val lon = (call.argument<Double>("longitude") ?: 0.0).toFloat()
            val alt = (call.argument<Double>("altitude") ?: 0.0).toFloat()
            val field = GeomagneticField(lat, lon, alt, System.currentTimeMillis())
            result.success(field.declination.toDouble())
        } catch (_: Exception) {
            result.success(0.0)
        }
    }

    private fun canUseFullScreenIntent(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            try {
                val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                result.success(notificationManager.canUseFullScreenIntent())
            } catch (e: Exception) {
                result.success(true)
            }
        } else {
            result.success(true)
        }
    }

    private fun openFullScreenIntentSettings(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            try {
                val intent = Intent(android.provider.Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT).apply {
                    data = Uri.parse("package:$packageName")
                }
                startActivity(intent)
                result.success(true)
            } catch (e: Exception) {
                result.error("SETTINGS_ERROR", e.message, null)
            }
        } else {
            result.success(false)
        }
    }

    private fun isLocationServiceEnabled(result: MethodChannel.Result) {
        try {
            val lm = getSystemService(Context.LOCATION_SERVICE) as LocationManager
            val enabled = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                lm.isLocationEnabled
            } else {
                lm.isProviderEnabled(LocationManager.GPS_PROVIDER) ||
                    lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
            }
            result.success(enabled)
        } catch (_: Exception) {
            result.success(false)
        }
    }

    private fun openLocationSettings(result: MethodChannel.Result) {
        try {
            startActivity(Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS))
            result.success(true)
        } catch (e: Exception) {
            result.error("SETTINGS_ERROR", e.message, null)
        }
    }

    private fun hasLocationPermission(): Boolean {
        val fine = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val coarse = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        return fine || coarse
    }

    @SuppressLint("MissingPermission")
    private fun bestLastKnownLocation(lm: LocationManager): Location? {
        val providers = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                add(LocationManager.FUSED_PROVIDER)
            }
            add(LocationManager.GPS_PROVIDER)
            add(LocationManager.NETWORK_PROVIDER)
            add(LocationManager.PASSIVE_PROVIDER)
        }
        var best: Location? = null
        for (provider in providers) {
            val loc = try {
                lm.getLastKnownLocation(provider)
            } catch (_: Exception) {
                null
            }
            if (loc != null && (best == null || loc.time > best.time)) {
                best = loc
            }
        }
        return best
    }

    @SuppressLint("MissingPermission")
    private fun getCurrentPosition(result: MethodChannel.Result) {
        if (!hasLocationPermission()) {
            result.error("PERMISSION_DENIED", "Location permission not granted", null)
            return
        }
        val lm = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        val lastKnown = bestLastKnownLocation(lm)
        val twoMinutesMs = 2 * 60 * 1000L
        if (lastKnown != null && System.currentTimeMillis() - lastKnown.time < twoMinutesMs) {
            result.success(mapOf("latitude" to lastKnown.latitude, "longitude" to lastKnown.longitude))
            return
        }

        val activeProviders = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                lm.isProviderEnabled(LocationManager.FUSED_PROVIDER)
            ) {
                add(LocationManager.FUSED_PROVIDER)
            }
            if (lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
                add(LocationManager.NETWORK_PROVIDER)
            }
            if (lm.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
                add(LocationManager.GPS_PROVIDER)
            }
        }

        if (activeProviders.isEmpty()) {
            if (lastKnown != null) {
                result.success(mapOf("latitude" to lastKnown.latitude, "longitude" to lastKnown.longitude))
            } else {
                result.error("LOCATION_SERVICES_DISABLED", "No location providers enabled", null)
            }
            return
        }

        val replied = AtomicBoolean(false)
        val cancellationSignal = CancellationSignal()
        val legacyListeners = mutableListOf<LocationListener>()

        fun deliver(loc: Location?) {
            if (!replied.compareAndSet(false, true)) return
            cancellationSignal.cancel()
            for (listener in legacyListeners) {
                try {
                    lm.removeUpdates(listener)
                } catch (_: Exception) {}
            }
            mainHandler.post {
                if (loc != null) {
                    result.success(mapOf("latitude" to loc.latitude, "longitude" to loc.longitude))
                } else {
                    result.error("LOCATION_UNAVAILABLE", "Unable to determine current location", null)
                }
            }
        }

        val timeoutRunnable = Runnable {
            deliver(bestLastKnownLocation(lm) ?: lastKnown)
        }
        mainHandler.postDelayed(timeoutRunnable, 12_000L)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val executor = ContextCompat.getMainExecutor(this)
            for (provider in activeProviders) {
                try {
                    lm.getCurrentLocation(provider, cancellationSignal, executor) { loc ->
                        if (loc != null) {
                            mainHandler.removeCallbacks(timeoutRunnable)
                            deliver(loc)
                        }
                    }
                } catch (_: Exception) {}
            }
        } else {
            for (provider in activeProviders) {
                val listener = object : LocationListener {
                    override fun onLocationChanged(location: Location) {
                        mainHandler.removeCallbacks(timeoutRunnable)
                        deliver(location)
                    }
                }
                legacyListeners.add(listener)
                try {
                    @Suppress("DEPRECATION")
                    lm.requestSingleUpdate(provider, listener, Looper.getMainLooper())
                } catch (_: Exception) {}
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        downloadEventSink = null
        QuranDownloadService.setEventSink(null)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onDestroy() {
        downloadEventSink = null
        QuranDownloadService.setEventSink(null)
        stopRingtone()
        super.onDestroy()
    }
}
