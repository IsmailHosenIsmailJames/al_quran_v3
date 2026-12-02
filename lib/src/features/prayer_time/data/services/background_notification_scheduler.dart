import "dart:developer";
import "dart:io";

import "package:adhan_dart/adhan_dart.dart";
import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/l10n/app_localizations_ar.dart";
import "package:al_quran_v3/l10n/app_localizations_az.dart";
import "package:al_quran_v3/l10n/app_localizations_bn.dart";
import "package:al_quran_v3/l10n/app_localizations_de.dart";
import "package:al_quran_v3/l10n/app_localizations_en.dart";
import "package:al_quran_v3/l10n/app_localizations_es.dart";
import "package:al_quran_v3/l10n/app_localizations_fa.dart";
import "package:al_quran_v3/l10n/app_localizations_fr.dart";
import "package:al_quran_v3/l10n/app_localizations_hi.dart";
import "package:al_quran_v3/l10n/app_localizations_id.dart";
import "package:al_quran_v3/l10n/app_localizations_it.dart";
import "package:al_quran_v3/l10n/app_localizations_ja.dart";
import "package:al_quran_v3/l10n/app_localizations_kk.dart";
import "package:al_quran_v3/l10n/app_localizations_ko.dart";
import "package:al_quran_v3/l10n/app_localizations_ms.dart";
import "package:al_quran_v3/l10n/app_localizations_pa.dart";
import "package:al_quran_v3/l10n/app_localizations_ps.dart";
import "package:al_quran_v3/l10n/app_localizations_pt.dart";
import "package:al_quran_v3/l10n/app_localizations_ru.dart";
import "package:al_quran_v3/l10n/app_localizations_sw.dart";
import "package:al_quran_v3/l10n/app_localizations_ta.dart";
import "package:al_quran_v3/l10n/app_localizations_tr.dart";
import "package:al_quran_v3/l10n/app_localizations_ur.dart";
import "package:al_quran_v3/l10n/app_localizations_vi.dart";
import "package:al_quran_v3/l10n/app_localizations_zh.dart";
import "package:al_quran_v3/src/features/location/presentation/cubit/location_data_qibla_data_cubit.dart";
import "package:al_quran_v3/src/features/location/presentation/models/location_data_qibla_data_state.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/ringtone_service.dart";
import "package:al_quran_v3/src/features/prayer_time/domain/models/prayer_reminder_mode.dart";
import "package:al_quran_v3/src/features/prayer_time/presentation/cubit/prayer_reminder_state.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:awesome_notifications/awesome_notifications.dart";
import "package:dartx/dartx_io.dart";
import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "package:intl/intl.dart";
import "package:permission_handler/permission_handler.dart";
import "package:shared_preferences/shared_preferences.dart";

class ReminderScheduler {
  static const String silentAlarmChannelKey = "prayer_alarm_active_silent";
  static SharedPreferences? _sharedPreferences;

  static Future<void> init() async {
    _sharedPreferences = await SharedPreferences.getInstance();
  }

  static Future<SharedPreferences> _ensurePrefs() async {
    return _sharedPreferences ??= await SharedPreferences.getInstance();
  }

  // ─── Permission Check ──────────────────────────────────────────────────

  static Future<bool> hasRequiredPermissions() async {
    try {
      final isAllowed = await AwesomeNotifications().isNotificationAllowed();
      if (!isAllowed) return false;

      if (!kIsWeb && Platform.isAndroid) {
        final status = await Permission.scheduleExactAlarm.status;
        if (status.isDenied ||
            status.isPermanentlyDenied ||
            status.isRestricted) {
          return false;
        }
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  // ─── Channel Sync ──────────────────────────────────────────────────────

  static Future<void> syncNotificationChannel() async {
    final soundUri = getSelectedRingtoneUri();
    final soundType = getSelectedRingtoneType();
    final notifChannelKey = getNotificationChannelKey();
    final alarmChannelKey = getAlarmChannelKey();

    String? soundSource;
    DefaultRingtoneType notifRingtoneType = DefaultRingtoneType.Notification;

    if (soundType == "adhan") {
      soundSource = "resource://raw/adhan";
    } else if (soundType == "default_sound" ||
        soundType == "notification_sound") {
      soundSource = "resource://raw/notification_sound";
    } else if (soundType == "system_alarm") {
      notifRingtoneType = DefaultRingtoneType.Alarm;
    } else if (soundType == "system_ringtone") {
      notifRingtoneType = DefaultRingtoneType.Ringtone;
    } else if (soundType == "system_notification") {
      notifRingtoneType = DefaultRingtoneType.Notification;
    }

    try {
      // 1. Sync gentle Notification channel
      await AwesomeNotifications().setChannel(
        NotificationChannel(
          channelKey: notifChannelKey,
          channelName: "Prayer Reminders",
          channelDescription: "Notifications for prayer time reminders",
          playSound: true,
          importance: NotificationImportance.High,
          defaultPrivacy: NotificationPrivacy.Public,
          soundSource: soundSource,
          defaultRingtoneType: notifRingtoneType,
          criticalAlerts: false,
          enableVibration: true,
          enableLights: true,
        ),
        forceUpdate: true,
      );

      // 2. Sync waking Full-Screen Alarm channel
      await AwesomeNotifications().setChannel(
        NotificationChannel(
          channelKey: alarmChannelKey,
          channelName: "Prayer Alarms",
          channelDescription: "Full-screen alarms for prayer times",
          playSound: true,
          importance: NotificationImportance.Max,
          defaultPrivacy: NotificationPrivacy.Public,
          soundSource: soundSource,
          defaultRingtoneType: DefaultRingtoneType.Alarm,
          criticalAlerts: true,
          enableVibration: true,
          enableLights: true,
        ),
        forceUpdate: true,
      );
    } catch (e) {
      log("Error syncing AwesomeNotifications channels: $e");
    }

    if (!kIsWeb && Platform.isAndroid) {
      final nativeSoundUri = soundType == "adhan"
          ? "resource://raw/adhan"
          : ((soundType == "default_sound" || soundType == "notification_sound")
                ? "resource://raw/notification_sound"
                : soundUri ?? soundType);

      await RingtoneService.createOrUpdateNotificationChannel(
        channelKey: notifChannelKey,
        channelName: "Prayer Reminders",
        soundUri: nativeSoundUri,
        isAlarm: false,
      );

      await RingtoneService.createOrUpdateNotificationChannel(
        channelKey: alarmChannelKey,
        channelName: "Prayer Alarms",
        soundUri: nativeSoundUri,
        isAlarm: true,
      );
    }
  }

  // ─── Schedule ──────────────────────────────────────────────────────────

  static Future<void> scheduleNotification() async {
    if (!isPrayerRemindNotificationEnabled()) return;

    try {
      LocationQiblaPrayerDataState locationState =
          await LocationQiblaPrayerDataCubit.getSavedState();

      if (locationState.latLon == null) return;

      PrayerReminderState reminderState = getState();
      DateTime now = DateTime.now();

      if (!await hasRequiredPermissions()) {
        log("Notification permissions not granted, skipping schedule");
        return;
      }

      await syncNotificationChannel();
      await cancelScheduledNotifications();
      await _scheduleNotifications(locationState, reminderState, now);
    } catch (e) {
      log("Error scheduling prayer notifications: $e");
    }
  }

  /// Rotates both gentle notification and full-screen alarm channels so Android 8+
  /// picks up updated custom/preset ringtones immediately, while deleting older
  /// dynamic channels from OS Notification Settings.
  static Future<void> rotateNotificationChannels(String typeTag) async {
    final oldNotifKey = getNotificationChannelKey();
    final oldAlarmKey = getAlarmChannelKey();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final newNotifKey = "prayer_reminder_${typeTag}_$ts";
    final newAlarmKey = "prayer_alarm_${typeTag}_$ts";

    await setNotificationChannelKey(newNotifKey);
    await setAlarmChannelKey(newAlarmKey);

    // Clean up old dynamically rotated channels so Settings doesn't accumulate duplicates
    if (oldNotifKey != "prayer_reminder_notif_v1" &&
        oldNotifKey != newNotifKey) {
      await RingtoneService.deleteNotificationChannel(oldNotifKey);
    }
    if (oldAlarmKey != "prayer_alarm_channel_v1" && oldAlarmKey != newAlarmKey) {
      await RingtoneService.deleteNotificationChannel(oldAlarmKey);
    }

    await syncNotificationChannel();
  }

  /// Replaces a ringing full-screen alarm notification with a silent ongoing
  /// notification on the same [id] once the Flutter alarm screen takes over
  /// audio playback, preventing double overlapping audio.
  static Future<void> replaceWithSilentOngoingAlarmNotification({
    required int id,
    required Prayer prayer,
    required DateTime scheduledTime,
  }) async {
    try {
      await init();
      final locale = (await LanguageCubit.getInitialLocale()).locale;
      final l10n = appLocalizationsFromLocale(locale);
      final prayerTitle = getPrayerNameWithSomeDetails(prayer, l10n);

      await AwesomeNotifications().cancel(id);
      await AwesomeNotifications().setChannel(
        NotificationChannel(
          channelKey: silentAlarmChannelKey,
          channelName: "Prayer Alarms (Active)",
          channelDescription:
              "Ongoing controls while full-screen alarm is ringing",
          playSound: false,
          onlyAlertOnce: true,
          importance: NotificationImportance.High,
          defaultPrivacy: NotificationPrivacy.Public,
          criticalAlerts: true,
          enableVibration: false,
          enableLights: true,
        ),
        forceUpdate: true,
      );
      if (!kIsWeb && Platform.isAndroid) {
        await RingtoneService.createOrUpdateNotificationChannel(
          channelKey: silentAlarmChannelKey,
          channelName: "Prayer Alarms (Active)",
          isAlarm: true,
          playSound: false,
        );
      }

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: silentAlarmChannelKey,
          title:
              "${getPrayerGroupName(prayer, l10n)} - $prayerTitle",
          body: DateFormat.jm(locale.languageCode).format(scheduledTime),
          category: NotificationCategory.Alarm,
          notificationLayout: NotificationLayout.Default,
          wakeUpScreen: true,
          fullScreenIntent: false,
          autoDismissible: false,
          payload: {
            "type": "alarm",
            "prayer": prayer.name,
            "time": scheduledTime.toIso8601String(),
            "silent_ongoing": "true",
          },
        ),
        actionButtons: [
          NotificationActionButton(
            key: "DISMISS",
            label: l10n.stopAlarm,
            actionType: ActionType.DismissAction,
          ),
          NotificationActionButton(
            key: "SNOOZE",
            label: "${l10n.snooze} (10m)",
            actionType: ActionType.SilentAction,
          ),
        ],
      );
    } catch (e) {
      log("Error posting silent ongoing alarm notification: $e");
    }
  }

  /// Schedule reminders using `awesome_notifications`.
  /// Supports both standard notifications and full-screen waking alarms.
  static Future<void> _scheduleNotifications(
    LocationQiblaPrayerDataState locationState,
    PrayerReminderState reminderState,
    DateTime now,
  ) async {
    Locale locale = (await LanguageCubit.getInitialLocale()).locale;
    AppLocalizations appLocalizations = appLocalizationsFromLocale(locale);
    List<Map<Prayer, DateTime?>> next7DaysPrayerTimes = _getNext7DayPrayerTimes(
      locationState,
      now,
    );

    final notifChannelKey = getNotificationChannelKey();
    final alarmChannelKey = getAlarmChannelKey();
    final localTimeZone = await AwesomeNotifications()
        .getLocalTimeZoneIdentifier();

    for (int i = 0; i < next7DaysPrayerTimes.length; i++) {
      final prayerTimesToday = next7DaysPrayerTimes[i];
      for (Prayer prayerName in prayerTimesToday.keys) {
        final mode =
            reminderState.prayerReminderModes?[prayerName] ??
            getPrayerReminderMode(prayerName);

        if (mode.isOff) continue;

        DateTime? time = prayerTimesToday[prayerName];
        if (time != null) {
          if (time.isBefore(now)) continue;

          final isAlarm = mode.isAlarm;
          final channelKey = isAlarm ? alarmChannelKey : notifChannelKey;
          final category = isAlarm
              ? NotificationCategory.Alarm
              : NotificationCategory.Reminder;

          await AwesomeNotifications().createNotification(
            content: NotificationContent(
              channelKey: channelKey,
              id: _notificationId(prayerName, time),
              title:
                  "${getPrayerGroupName(prayerName, appLocalizations)} - ${getPrayerNameWithSomeDetails(prayerName, appLocalizations)}",
              body: DateFormat.jm(locale.languageCode).format(time),
              category: category,
              notificationLayout: NotificationLayout.Default,
              wakeUpScreen: true,
              fullScreenIntent: isAlarm,
              autoDismissible: !isAlarm,
              payload: {
                "type": isAlarm ? "alarm" : "notification",
                "prayer": prayerName.name,
                "time": time.toIso8601String(),
              },
            ),
            actionButtons: isAlarm
                ? [
                    NotificationActionButton(
                      key: "DISMISS",
                      label: appLocalizations.stopAlarm,
                      actionType: ActionType.DismissAction,
                    ),
                    NotificationActionButton(
                      key: "SNOOZE",
                      label: "${appLocalizations.snooze} (10m)",
                      actionType: ActionType.SilentAction,
                    ),
                  ]
                : null,
            schedule: NotificationCalendar(
              day: time.day,
              month: time.month,
              year: time.year,
              hour: time.hour,
              minute: time.minute,
              second: 0,
              millisecond: 0,
              timeZone: localTimeZone,
              allowWhileIdle: true,
              preciseAlarm: true,
              repeats: false,
            ),
          );
        }
      }
    }
  }

  /// Snoozes a prayer alarm for [minutes] minutes.
  static Future<void> snoozePrayerAlarm(
    Prayer prayer, {
    int minutes = 10,
  }) async {
    await init();
    final now = DateTime.now();
    final snoozeTime = now.add(Duration(minutes: minutes));
    final localTimeZone = await AwesomeNotifications()
        .getLocalTimeZoneIdentifier();
    final alarmChannelKey = getAlarmChannelKey();
    final locale = (await LanguageCubit.getInitialLocale()).locale;
    final l10n = appLocalizationsFromLocale(locale);
    final prayerLabel = getPrayerNameWithSomeDetails(prayer, l10n);

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: _notificationId(prayer, snoozeTime) + 500000,
        channelKey: alarmChannelKey,
        title: "⏰ ${l10n.snooze}: $prayerLabel",
        body: DateFormat.jm(locale.languageCode).format(snoozeTime),
        category: NotificationCategory.Alarm,
        notificationLayout: NotificationLayout.Default,
        wakeUpScreen: true,
        fullScreenIntent: true,
        autoDismissible: false,
        payload: {
          "type": "alarm",
          "prayer": prayer.name,
          "time": snoozeTime.toIso8601String(),
          "isSnoozed": "true",
        },
      ),
      actionButtons: [
        NotificationActionButton(
          key: "DISMISS",
          label: l10n.stopAlarm,
          actionType: ActionType.DismissAction,
        ),
        NotificationActionButton(
          key: "SNOOZE",
          label: "${l10n.snooze} (${minutes}m)",
          actionType: ActionType.SilentAction,
        ),
      ],
      schedule: NotificationCalendar(
        day: snoozeTime.day,
        month: snoozeTime.month,
        year: snoozeTime.year,
        hour: snoozeTime.hour,
        minute: snoozeTime.minute,
        second: 0,
        millisecond: 0,
        timeZone: localTimeZone,
        allowWhileIdle: true,
        preciseAlarm: true,
        repeats: false,
      ),
    );
  }

  static Future<void> sendTestNotification() async {
    await syncNotificationChannel();
    final channelKey = getNotificationChannelKey();
    final title = getSelectedRingtoneTitle() ?? "notification_sound.wav";
    final locale = (await LanguageCubit.getInitialLocale()).locale;
    final l10n = appLocalizationsFromLocale(locale);

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 99999,
        channelKey: channelKey,
        title: "🕌 ${l10n.testNotification}",
        body: title,
        category: NotificationCategory.Reminder,
        notificationLayout: NotificationLayout.Default,
        wakeUpScreen: true,
        autoDismissible: true,
        payload: {
          "type": "notification",
          "prayer": Prayer.fajr.name,
          "time": DateTime.now().toIso8601String(),
        },
      ),
    );
  }

  static Future<void> sendTestAlarmNotification() async {
    await syncNotificationChannel();
    final alarmChannelKey = getAlarmChannelKey();
    final title = getSelectedRingtoneTitle() ?? "notification_sound.wav";
    final locale = (await LanguageCubit.getInitialLocale()).locale;
    final l10n = appLocalizationsFromLocale(locale);

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 99998,
        channelKey: alarmChannelKey,
        title: "⏰ ${l10n.testAlarm}",
        body: title,
        category: NotificationCategory.Alarm,
        notificationLayout: NotificationLayout.Default,
        wakeUpScreen: true,
        fullScreenIntent: true,
        autoDismissible: false,
        payload: {
          "type": "alarm",
          "prayer": Prayer.fajr.name,
          "time": DateTime.now().toIso8601String(),
          "isTest": "true",
        },
      ),
      actionButtons: [
        NotificationActionButton(
          key: "DISMISS",
          label: l10n.stopAlarm,
          actionType: ActionType.DismissAction,
        ),
        NotificationActionButton(
          key: "SNOOZE",
          label: "${l10n.snooze} (10m)",
          actionType: ActionType.SilentAction,
        ),
      ],
    );
  }

  static AppLocalizations appLocalizationsFromLocale(Locale locale) {
    switch (locale.languageCode) {
      case 'ar':
        return AppLocalizationsAr();
      case 'az':
        return AppLocalizationsAz();
      case 'bn':
        return AppLocalizationsBn();
      case 'de':
        return AppLocalizationsDe();
      case 'en':
        return AppLocalizationsEn();
      case 'es':
        return AppLocalizationsEs();
      case 'fa':
        return AppLocalizationsFa();
      case 'fr':
        return AppLocalizationsFr();
      case 'hi':
        return AppLocalizationsHi();
      case 'id':
        return AppLocalizationsId();
      case 'it':
        return AppLocalizationsIt();
      case 'ja':
        return AppLocalizationsJa();
      case 'kk':
        return AppLocalizationsKk();
      case 'ko':
        return AppLocalizationsKo();
      case 'ms':
        return AppLocalizationsMs();
      case 'pa':
        return AppLocalizationsPa();
      case 'ps':
        return AppLocalizationsPs();
      case 'pt':
        return AppLocalizationsPt();
      case 'ru':
        return AppLocalizationsRu();
      case 'sw':
        return AppLocalizationsSw();
      case 'ta':
        return AppLocalizationsTa();
      case 'tr':
        return AppLocalizationsTr();
      case 'ur':
        return AppLocalizationsUr();
      case 'vi':
        return AppLocalizationsVi();
      case 'zh':
        return AppLocalizationsZh();
      default:
        return AppLocalizationsEn();
    }
  }

  static String getPrayerNameWithSomeDetails(
    Prayer prayer,
    AppLocalizations appLocalizations,
  ) {
    switch (prayer) {
      case Prayer.sunrise:
        return appLocalizations.sunRising;
      case Prayer.noon:
        return appLocalizations.sunTopOfTheHead;
      case Prayer.sunset:
        return appLocalizations.sunSetting;
      case Prayer.fajr:
        return appLocalizations.fajr.capitalize();
      case Prayer.dhuha:
        return appLocalizations.dhuha.capitalize();
      case Prayer.dhuhr:
        return appLocalizations.dhuhr.capitalize();
      case Prayer.asr:
        return appLocalizations.asr.capitalize();
      case Prayer.maghrib:
        return appLocalizations.maghrib.capitalize();
      case Prayer.isha:
        return appLocalizations.isha.capitalize();
      case Prayer.tahajjud:
        return appLocalizations.tahajjud.capitalize();
    }
  }

  static String getPrayerGroupName(
    Prayer prayer,
    AppLocalizations appLocalizations,
  ) {
    switch (prayer) {
      case Prayer.fajr:
      case Prayer.dhuhr:
      case Prayer.asr:
      case Prayer.maghrib:
      case Prayer.isha:
      case Prayer.tahajjud:
      case Prayer.dhuha:
        return appLocalizations.salatTime;

      case Prayer.sunrise:
      case Prayer.sunset:
      case Prayer.noon:
        return appLocalizations.forbiddenSalatTime;
    }
  }

  static List<Map<Prayer, DateTime?>> _getNext7DayPrayerTimes(
    LocationQiblaPrayerDataState locationState,
    DateTime now,
  ) {
    List<Map<Prayer, DateTime?>> prayerTimes = [];
    final reminderTimeAdjustment = getReminderTimeAdjustment();
    final methodEnum =
        locationState.calculationMethod?.method ??
        CalculationMethodEnum.muslimWorldLeague;
    final calcParams = CalculationMethodParameters.fromEnum(methodEnum)
      ..madhab = locationState.madhab ?? Madhab.shafi;

    for (int i = 0; i < 7; i++) {
      final prayer = PrayerTimes(
        date: now.add(Duration(days: i)),
        coordinates: Coordinates(
          locationState.latLon!.latitude,
          locationState.latLon!.longitude,
        ),
        calculationParameters: calcParams,
      );
      Map<Prayer, DateTime?> prayerTimesToday = {};
      for (Prayer prayerName in Prayer.values) {
        DateTime? time = prayer.timeForPrayer(prayerName);
        if (time != null) {
          time = time.toLocal();
          int adjust = reminderTimeAdjustment[prayerName] ?? 0;
          if (adjust != 0) {
            time = time.add(Duration(minutes: adjust));
          }
        }
        prayerTimesToday[prayerName] = time;
      }
      prayerTimes.add(prayerTimesToday);
    }
    return prayerTimes;
  }

  static Future<void> cancelScheduledNotifications() async {
    log("Cancelling scheduled notifications");
    await AwesomeNotifications().cancelAllSchedules();
  }

  static Future<void> cancelAllNotifications() async {
    log("Cancelling all notifications");
    await AwesomeNotifications().cancelAll();
  }

  // ─── ID Helpers ────────────────────────────────────────────────────────

  /// Notification IDs: prayerIndex * 10000 + month * 100 + day
  static int _notificationId(Prayer prayer, DateTime time) {
    return prayer.index * 10000 + time.month * 100 + time.day;
  }

  static PrayerReminderState getState() {
    return PrayerReminderState(
      reminderTimeAdjustment: getReminderTimeAdjustment(),
      enabledPrayers: getEnabledPrayers(),
      prayerReminderModes: getPrayerReminderModes(),
      enforceAlarmSound: getEnforceAlarmSound(),
      soundVolume: getSoundVolume(),
      isPrayerRemindNotificationEnabled: isPrayerRemindNotificationEnabled(),
      selectedRingtoneUri: getSelectedRingtoneUri(),
      selectedRingtoneTitle: getSelectedRingtoneTitle(),
      selectedRingtoneType: getSelectedRingtoneType(),
      isPlayingPreview: false,
    );
  }

  static Future<void> enablePrayerRemindNotification() async {
    final prefs = await _ensurePrefs();
    await prefs.setBool("prayer_remind_notification", true);
    await scheduleNotification();
  }

  static Future<void> disablePrayerRemindNotification() async {
    final prefs = await _ensurePrefs();
    await prefs.setBool("prayer_remind_notification", false);
    await cancelAllNotifications();
  }

  static bool isPrayerRemindNotificationEnabled() {
    return _sharedPreferences?.getBool("prayer_remind_notification") ?? false;
  }

  static bool isPrayerEnabled(Prayer prayer) {
    return getPrayerReminderMode(prayer).isEnabled;
  }

  static Future<void> setPrayerEnabled(Prayer prayer, bool enabled) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool("prayer_${prayer.name}_enabled", enabled);
    if (!enabled) {
      await prefs.setString(
        "prayer_${prayer.name}_reminder_mode",
        PrayerReminderMode.off.name,
      );
    } else {
      final currentMode = getPrayerReminderMode(prayer);
      final newMode = currentMode.isOff
          ? (prayer == Prayer.fajr
                ? PrayerReminderMode.alarm
                : PrayerReminderMode.notification)
          : currentMode;
      await prefs.setString(
        "prayer_${prayer.name}_reminder_mode",
        newMode.name,
      );
    }
  }

  static Map<Prayer, bool> getEnabledPrayers() {
    Map<Prayer, bool> map = {};
    for (var prayer in Prayer.values) {
      map[prayer] = isPrayerEnabled(prayer);
    }
    return map;
  }

  static PrayerReminderMode getPrayerReminderMode(Prayer prayer) {
    final savedModeStr = _sharedPreferences?.getString(
      "prayer_${prayer.name}_reminder_mode",
    );
    if (savedModeStr != null) {
      return PrayerReminderMode.fromString(savedModeStr);
    }

    final legacyEnabled = _sharedPreferences?.getBool(
      "prayer_${prayer.name}_enabled",
    );
    if (legacyEnabled != null) {
      return legacyEnabled
          ? (prayer == Prayer.fajr
                ? PrayerReminderMode.alarm
                : PrayerReminderMode.notification)
          : PrayerReminderMode.off;
    }

    // Default Canonical Preset ("Balanced"):
    // Fajr is Alarm, other core obligatory prayers are Notification, non-obligatory are Off.
    if (prayer == Prayer.fajr) {
      return PrayerReminderMode.alarm;
    } else if (prayer == Prayer.dhuhr ||
        prayer == Prayer.asr ||
        prayer == Prayer.maghrib ||
        prayer == Prayer.isha) {
      return PrayerReminderMode.notification;
    } else {
      return PrayerReminderMode.off;
    }
  }

  static Map<Prayer, PrayerReminderMode> getPrayerReminderModes() {
    Map<Prayer, PrayerReminderMode> map = {};
    for (var prayer in Prayer.values) {
      map[prayer] = getPrayerReminderMode(prayer);
    }
    return map;
  }

  static Future<void> setPrayerReminderMode(
    Prayer prayer,
    PrayerReminderMode mode,
  ) async {
    final prefs = await _ensurePrefs();
    await prefs.setString("prayer_${prayer.name}_reminder_mode", mode.name);
    await prefs.setBool("prayer_${prayer.name}_enabled", mode.isEnabled);
  }

  static Future<void> setAllPrayerReminderModes(PrayerReminderMode mode) async {
    for (Prayer prayer in Prayer.values) {
      if (prayer == Prayer.sunrise || prayer == Prayer.sunset) {
        await setPrayerReminderMode(prayer, PrayerReminderMode.off);
      } else {
        await setPrayerReminderMode(prayer, mode);
      }
    }
  }

  static Future<void> setBalancedPrayerReminderModes() async {
    for (Prayer prayer in Prayer.values) {
      if (prayer == Prayer.fajr) {
        await setPrayerReminderMode(prayer, PrayerReminderMode.alarm);
      } else if (prayer == Prayer.dhuhr ||
          prayer == Prayer.asr ||
          prayer == Prayer.maghrib ||
          prayer == Prayer.isha) {
        await setPrayerReminderMode(prayer, PrayerReminderMode.notification);
      } else {
        await setPrayerReminderMode(prayer, PrayerReminderMode.off);
      }
    }
  }

  static Map<Prayer, int> getReminderTimeAdjustment() {
    Map<Prayer, int> map = {};
    for (var element in Prayer.values) {
      int? time = _sharedPreferences?.getInt(
        "prayer_${element.name}_reminder_time",
      );
      time ??= 0;
      map[element] = time;
    }
    return map;
  }

  static Future<void> setReminderTimeAdjustment(Prayer prayer, int time) async {
    final prefs = await _ensurePrefs();
    await prefs.setInt("prayer_${prayer.name}_reminder_time", time);
  }

  static bool getEnforceAlarmSound() {
    return _sharedPreferences?.getBool("prayer_reminder_enforce_alarm_sound") ??
        false;
  }

  static Future<void> setEnforceAlarmSound(bool value) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool("prayer_reminder_enforce_alarm_sound", value);
  }

  static double getSoundVolume() {
    return _sharedPreferences?.getDouble("prayer_reminder_sound_volume") ?? 0.8;
  }

  static Future<void> setSoundVolume(double volume) async {
    final prefs = await _ensurePrefs();
    await prefs.setDouble("prayer_reminder_sound_volume", volume);
  }

  // ─── Ringtone Settings ────────────────────────────────────────────────

  static String getNotificationChannelKey() {
    final key = _sharedPreferences?.getString("prayer_reminder_channel_key");
    if (key == null ||
        key == "prayer_reminder" ||
        key == "prayer_reminder_default") {
      return "prayer_reminder_notif_v1";
    }
    return key;
  }

  static Future<void> setNotificationChannelKey(String key) async {
    final prefs = await _ensurePrefs();
    await prefs.setString("prayer_reminder_channel_key", key);
  }

  static String getAlarmChannelKey() {
    final key = _sharedPreferences?.getString("prayer_alarm_channel_key");
    if (key == null || key.isEmpty) {
      return "prayer_alarm_channel_v1";
    }
    return key;
  }

  static Future<void> setAlarmChannelKey(String key) async {
    final prefs = await _ensurePrefs();
    await prefs.setString("prayer_alarm_channel_key", key);
  }

  static String? getSelectedRingtoneUri() {
    return _sharedPreferences?.getString("prayer_reminder_sound_uri");
  }

  static Future<void> setSelectedRingtoneUri(String? uri) async {
    final prefs = await _ensurePrefs();
    if (uri == null) {
      await prefs.remove("prayer_reminder_sound_uri");
    } else {
      await prefs.setString("prayer_reminder_sound_uri", uri);
    }
  }

  static String? getSelectedRingtoneTitle() {
    return _sharedPreferences?.getString("prayer_reminder_sound_title");
  }

  static Future<void> setSelectedRingtoneTitle(String? title) async {
    final prefs = await _ensurePrefs();
    if (title == null) {
      await prefs.remove("prayer_reminder_sound_title");
    } else {
      await prefs.setString("prayer_reminder_sound_title", title);
    }
  }

  static String getSelectedRingtoneType() {
    return _sharedPreferences?.getString("prayer_reminder_sound_type") ??
        "default_sound";
  }

  static Future<void> setSelectedRingtoneType(String type) async {
    final prefs = await _ensurePrefs();
    await prefs.setString("prayer_reminder_sound_type", type);
  }
}
