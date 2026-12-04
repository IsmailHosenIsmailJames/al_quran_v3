import "dart:io";

import "package:adhan_dart/adhan_dart.dart";
import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/localization/languages.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/location/presentation/cubit/location_data_qibla_data_cubit.dart";
import "package:al_quran_v3/src/features/location/presentation/models/lat_lon.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/background_notification_scheduler.dart";
import "package:al_quran_v3/src/features/prayer_time/domain/models/prayer_reminder_mode.dart";
import "package:al_quran_v3/src/features/prayer_time/presentation/cubit/prayer_reminder_cubit.dart";
import "package:al_quran_v3/src/features/prayer_time/presentation/helpers/prayer_time_helper.dart";
import "package:al_quran_v3/src/features/prayer_time/presentation/screens/prayer_alarm_screen.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hive_ce/hive.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp("hive_alarm_test_");
    Hive.init(tempDir.path);
    await Hive.openBox("user");
    await Hive.openBox("theme");
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeFunctions.initThemeFunction();
    await ReminderScheduler.init();
  });

  group("Prayer Reminder & Location Bugfix Verification", () {
    test(
      "applyBulkPreset('all_off') disables master notifications cleanly",
      () async {
        final cubit = PrayerReminderCubit();
        await cubit.applyBulkPreset("balanced");
        expect(cubit.state.isPrayerRemindNotificationEnabled, isTrue);

        await cubit.applyBulkPreset("all_off");
        expect(cubit.state.isPrayerRemindNotificationEnabled, isFalse);
        expect(ReminderScheduler.isPrayerRemindNotificationEnabled(), isFalse);
        expect(
          cubit.state.prayerReminderModes?[Prayer.fajr],
          equals(PrayerReminderMode.off),
        );

        await cubit.close();
      },
    );

    test(
      "setBalancedPrayerReminderModes matches canonical defaults without enabling non-obligatory prayers",
      () async {
        await ReminderScheduler.setBalancedPrayerReminderModes();

        expect(
          ReminderScheduler.getPrayerReminderMode(Prayer.fajr),
          equals(PrayerReminderMode.alarm),
        );
        expect(
          ReminderScheduler.getPrayerReminderMode(Prayer.dhuhr),
          equals(PrayerReminderMode.notification),
        );
        expect(
          ReminderScheduler.getPrayerReminderMode(Prayer.asr),
          equals(PrayerReminderMode.notification),
        );
        expect(
          ReminderScheduler.getPrayerReminderMode(Prayer.maghrib),
          equals(PrayerReminderMode.notification),
        );
        expect(
          ReminderScheduler.getPrayerReminderMode(Prayer.isha),
          equals(PrayerReminderMode.notification),
        );
        expect(
          ReminderScheduler.getPrayerReminderMode(Prayer.sunrise),
          equals(PrayerReminderMode.off),
        );
        expect(
          ReminderScheduler.getPrayerReminderMode(Prayer.noon),
          equals(PrayerReminderMode.off),
        );
        expect(
          ReminderScheduler.getPrayerReminderMode(Prayer.dhuha),
          equals(PrayerReminderMode.off),
        );
        expect(
          ReminderScheduler.getPrayerReminderMode(Prayer.tahajjud),
          equals(PrayerReminderMode.off),
        );
      },
    );

    test(
      "saveCalculationMethod preserves previously selected Madhab (Hanafi)",
      () async {
        final locationCubit = LocationQiblaPrayerDataCubit();
        await locationCubit.saveLocationData(
          const LatLon(latitude: 23.8103, longitude: 90.4125),
        );
        await locationCubit.saveMadhab(Madhab.hanafi);
        expect(locationCubit.state.madhab, equals(Madhab.hanafi));

        await locationCubit.saveCalculationMethod(
          CalculationMethodParameters.fromEnum(CalculationMethodEnum.karachi),
        );
        expect(locationCubit.state.madhab, equals(Madhab.hanafi));
        expect(
          locationCubit.state.calculationMethod?.madhab,
          equals(Madhab.hanafi),
        );

        await locationCubit.close();
      },
    );

    test("PrayerTimeline cache returns identical timeline on repeated ticks", () {
      const coords = Coordinates(23.8103, 90.4125);
      final params = CalculationMethodParameters.fromEnum(
        CalculationMethodEnum.muslimWorldLeague,
      );
      final now1 = DateTime(2026, 9, 10, 13, 0, 0);
      final now2 = DateTime(2026, 9, 10, 13, 0, 1);

      final t1 = PrayerTimeline.calculate(
        coordinates: coords,
        calculationParameters: params,
        now: now1,
      );
      final t2 = PrayerTimeline.calculate(
        coordinates: coords,
        calculationParameters: params,
        now: now2,
      );

      expect(t1.currentPrayer, equals(t2.currentPrayer));
      expect(t1.nextPrayer, equals(t2.nextPrayer));
      expect(
        t1.durationUntilNext.inSeconds - t2.durationUntilNext.inSeconds,
        equals(1),
      );
    });
  });

  group("PrayerAlarmScreen Widget Tests", () {
    Widget buildAlarmHarness({required Size size}) {
      return MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => LanguageCubit(usedAppLanguageMap.first)),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(size: size),
            child: PrayerAlarmScreen(
              prayer: Prayer.fajr,
              scheduledTime: DateTime(2026, 9, 10, 4, 30),
              notificationId: 10910,
            ),
          ),
        ),
      );
    }

    testWidgets(
      "renders localized alarm screen with snooze chips without overflow on portrait & compact screens",
      (tester) async {
        // Compact landscape size (360 height)
        tester.view.physicalSize = const Size(800, 380);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          buildAlarmHarness(size: const Size(800, 380)),
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text("الفجر"), findsOneWidget);
        expect(find.text("Stop Alarm"), findsOneWidget);
        expect(find.text("5m"), findsOneWidget);
        expect(find.text("10m"), findsOneWidget);
        expect(find.text("15m"), findsOneWidget);
        expect(find.textContaining("Snooze (10m)"), findsOneWidget);

        // Select 15m snooze option
        await tester.ensureVisible(find.text("15m"));
        await tester.tap(find.text("15m"));
        await tester.pump();
        expect(find.textContaining("Snooze (15m)"), findsOneWidget);
      },
    );
  });
}
