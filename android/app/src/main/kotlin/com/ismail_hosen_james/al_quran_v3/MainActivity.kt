package com.ismail_hosen_james.al_quran_v3

import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.hardware.GeomagneticField
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.Ringtone
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.math.roundToInt

class MainActivity : AudioServiceActivity() {
    private val CHANNEL = "com.ismail_hosen_james.al_quran_v3/ringtone"
    private val RINGTONE_PICKER_REQUEST_CODE = 9912

    private var pendingResult: MethodChannel.Result? = null
    private var ringtoneChannel: MethodChannel? = null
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
                    "isInCall" -> {
                        isInCall(result)
                    }
                    else -> {
                        result.notImplemented()
                    }
                }
            }
        }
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

    override fun onDestroy() {
        stopRingtone()
        super.onDestroy()
    }
}
