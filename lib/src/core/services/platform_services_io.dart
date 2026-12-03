import "dart:io";

// import "package:alarm/alarm.dart";
// import "package:background_fetch/background_fetch.dart";
import "package:adhan_dart/adhan_dart.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/background_notification_scheduler.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/ringtone_service.dart";
import "package:al_quran_v3/src/features/prayer_time/presentation/screens/prayer_alarm_screen.dart";
import "package:material_ui/material_ui.dart";
import "package:path_provider/path_provider.dart";
import "package:window_manager/legacy.dart";

import "package:awesome_notifications/awesome_notifications.dart";

void hideLoadingIndicator() {
  // no-op
}

Prayer? _parsePrayerPayload(String? prayerName) {
  if (prayerName == null || prayerName.isEmpty) return null;
  return Prayer.values.cast<Prayer?>().firstWhere(
    (p) => p?.name.toLowerCase() == prayerName.toLowerCase(),
    orElse: () => null,
  );
}

class NotificationController {
  @pragma("vm:entry-point")
  static Future<void> onNotificationDisplayedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    final payload = receivedNotification.payload;
    if (payload?["type"] == "alarm" &&
        payload?["silent_ongoing"] != "true") {
      final prayer = _parsePrayerPayload(payload?["prayer"]);
      if (prayer != null) {
        final timeStr = payload?["time"];
        final time = timeStr != null ? DateTime.tryParse(timeStr) : null;
        navigateToPrayerAlarmScreen(
          prayer,
          time ?? DateTime.now(),
          receivedNotification.id ?? 0,
        );
      }
    }
  }

  @pragma("vm:entry-point")
  static Future<void> onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    final buttonKey = receivedAction.buttonKeyPressed;
    final payload = receivedAction.payload;

    if (buttonKey == "DISMISS") {
      await RingtoneService.stopRingtone();
      await AwesomeNotifications().cancel(receivedAction.id ?? 0);
      dismissActivePrayerAlarmScreen();
      return;
    }

    if (buttonKey == "SNOOZE") {
      await RingtoneService.stopRingtone();
      await AwesomeNotifications().cancel(receivedAction.id ?? 0);
      await ReminderScheduler.init();
      final prayer = _parsePrayerPayload(payload?["prayer"]);
      if (prayer != null) {
        await ReminderScheduler.snoozePrayerAlarm(prayer, minutes: 10);
      }
      dismissActivePrayerAlarmScreen();
      return;
    }

    // Full screen alarm intent or user tapped alarm notification
    if (payload?["type"] == "alarm") {
      final prayer = _parsePrayerPayload(payload?["prayer"]);
      if (prayer != null) {
        final timeStr = payload?["time"];
        final time = timeStr != null ? DateTime.tryParse(timeStr) : null;
        navigateToPrayerAlarmScreen(
          prayer,
          time ?? DateTime.now(),
          receivedAction.id ?? 0,
        );
      }
    }
  }
}

Future<void> initAwesomeNotification() async {
  await AwesomeNotifications().initialize('resource://mipmap/ic_launcher', [
    NotificationChannel(
      channelKey: "prayer_alarm_channel_v1",
      channelName: "Prayer Alarms",
      channelDescription: "Full-screen alarms for prayer times",
      playSound: true,
      onlyAlertOnce: false,
      importance: NotificationImportance.Max,
      defaultPrivacy: NotificationPrivacy.Public,
      soundSource: "resource://raw/notification_sound",
      defaultRingtoneType: DefaultRingtoneType.Alarm,
      criticalAlerts: true,
      enableVibration: true,
      enableLights: true,
    ),
    NotificationChannel(
      channelKey: ReminderScheduler.silentAlarmChannelKey,
      channelName: "Prayer Alarms (Active)",
      channelDescription: "Ongoing controls while full-screen alarm is ringing",
      playSound: false,
      onlyAlertOnce: true,
      importance: NotificationImportance.High,
      defaultPrivacy: NotificationPrivacy.Public,
      criticalAlerts: true,
      enableVibration: false,
      enableLights: true,
    ),
    NotificationChannel(
      channelKey: "prayer_reminder_notif_v1",
      channelName: "Prayer Reminders",
      channelDescription: "Notifications for prayer time reminders",
      playSound: true,
      onlyAlertOnce: false,
      importance: NotificationImportance.High,
      defaultPrivacy: NotificationPrivacy.Public,
      soundSource: "resource://raw/notification_sound",
      criticalAlerts: false,
      enableVibration: true,
      enableLights: true,
    ),
    NotificationChannel(
      channelKey: "prayer_reminder_default",
      channelName: "Prayer Reminders",
      channelDescription: "Notifications for prayer time reminders",
      playSound: true,
      onlyAlertOnce: false,
      importance: NotificationImportance.High,
      defaultPrivacy: NotificationPrivacy.Public,
      soundSource: "resource://raw/notification_sound",
      criticalAlerts: false,
      enableVibration: true,
      enableLights: true,
    ),
    NotificationChannel(
      channelKey: "prayer_reminder",
      channelName: "Prayer Reminders (Legacy)",
      channelDescription: "Notifications for prayer time reminders",
      playSound: true,
      onlyAlertOnce: false,
      importance: NotificationImportance.High,
      defaultPrivacy: NotificationPrivacy.Public,
      soundSource: "resource://raw/notification_sound",
      criticalAlerts: false,
      enableVibration: true,
      enableLights: true,
    ),
    NotificationChannel(
      channelKey: "quran_downloads_progress_v1",
      channelName: "Downloads in Progress",
      channelDescription:
          "Shows progress for Mushaf, audio recitation, and setup downloads",
      playSound: false,
      onlyAlertOnce: true,
      importance: NotificationImportance.Low,
      defaultPrivacy: NotificationPrivacy.Public,
      criticalAlerts: false,
      enableVibration: false,
      enableLights: false,
    ),
    NotificationChannel(
      channelKey: "quran_downloads_status_v1",
      channelName: "Download Status",
      channelDescription:
          "Alerts when Mushaf, audio recitation, or setup downloads finish",
      playSound: true,
      onlyAlertOnce: true,
      importance: NotificationImportance.Default,
      defaultPrivacy: NotificationPrivacy.Public,
      criticalAlerts: false,
      enableVibration: false,
      enableLights: false,
    ),
  ], debug: false);

  await AwesomeNotifications().setListeners(
    onActionReceivedMethod: NotificationController.onActionReceivedMethod,
    onNotificationDisplayedMethod:
        NotificationController.onNotificationDisplayedMethod,
  );
}

Future<void> initializePlatform() async {
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    await windowManager.ensureInitialized();
    WindowOptions windowOptions = const WindowOptions(
      title: "Al-Quran's Tafsir, Audio, Prayer Time",
      minimumSize: Size(400, 600),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.normal,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }
}

Future<String> getApplicationDataPath() async {
  Directory? dir;
  try {
    if (Platform.isAndroid) {
      dir = await getExternalStorageDirectory();
    } else if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      dir = await getDownloadsDirectory();
    }
  } catch (_) {}
  dir ??= await getApplicationDocumentsDirectory();
  return dir.path;
}

enum PlatformOwn {
  isIos,
  isAndroid,
  isLinux,
  isMac,
  isWeb,
  isWasm,
  isWindows,
  isFuchsia,
  unknown,
}

PlatformOwn getPlatform() {
  if (Platform.isAndroid) {
    return PlatformOwn.isAndroid;
  } else if (Platform.isIOS) {
    return PlatformOwn.isIos;
  } else if (Platform.isLinux) {
    return PlatformOwn.isLinux;
  } else if (Platform.isMacOS) {
    return PlatformOwn.isMac;
  } else if (Platform.isWindows) {
    return PlatformOwn.isWindows;
  } else if (Platform.isFuchsia) {
    return PlatformOwn.isFuchsia;
  } else if (Platform.isAndroid) {
    return PlatformOwn.isAndroid;
  } else {
    return PlatformOwn.unknown;
  }
}
