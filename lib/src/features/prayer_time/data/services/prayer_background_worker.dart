import "dart:developer";

import "package:al_quran_v3/src/core/services/platform_services.dart"
    as platform_services;
import "package:al_quran_v3/src/features/prayer_time/data/services/background_notification_scheduler.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/prayer_widget_service.dart";
import "package:workmanager/workmanager.dart";

@pragma("vm:entry-point")
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await platform_services.initAwesomeNotification();
      await ReminderScheduler.init();
      await ReminderScheduler.scheduleNotification();
      await PrayerWidgetService.updateWidgets();
      return true;
    } catch (e, st) {
      log("PrayerBackgroundWorker failed: $e\n$st");
      return false;
    }
  });
}

class PrayerBackgroundWorker {
  static Future<void> registerWorker() async {
    try {
      await Workmanager().initialize(callbackDispatcher);
      await Workmanager().registerPeriodicTask(
        "1",
        "prayer_reminder",
        frequency: const Duration(days: 1),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
    } catch (e) {
      log("Error registering PrayerBackgroundWorker: $e");
    }
  }
}
