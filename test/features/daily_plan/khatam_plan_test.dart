import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/localization/languages.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/daily_plan/data/models/khatam_plan_model.dart";
import "package:al_quran_v3/src/features/daily_plan/domain/entities/daily_plan_entity.dart";
import "package:al_quran_v3/src/features/daily_plan/domain/entities/khatam_plan_entity.dart";
import "package:al_quran_v3/src/features/daily_plan/domain/entities/streak_entity.dart";
import "package:al_quran_v3/src/features/daily_plan/domain/repositories/i_streak_repository.dart";
import "package:al_quran_v3/src/features/daily_plan/domain/utils/khatam_manzil_helper.dart";
import "package:al_quran_v3/src/features/daily_plan/presentation/cubit/streak_cubit.dart";
import "package:al_quran_v3/src/features/daily_plan/presentation/widgets/khatam_planner_modal.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

class _FakeStreakRepository implements IStreakRepository {
  KhatamPlanEntity? storedKhatam;

  @override
  Future<void> deleteKhatamPlan() async {
    storedKhatam = null;
  }

  @override
  DailyPlanEntity getDailyPlan() => DailyPlanEntity.initial();

  @override
  KhatamPlanEntity? getKhatamPlan() => storedKhatam;

  @override
  Future<StreakEntity> getStreak() async =>
      const StreakEntity(currentStreak: 0, bestStreak: 0, activeDates: []);

  @override
  Future<StreakEntity> recordDailyReading({
    required int surahNumber,
    required int ayahNumber,
    int? pageNumber,
  }) async =>
      const StreakEntity(currentStreak: 1, bestStreak: 1, activeDates: []);

  @override
  Future<void> saveKhatamPlan(KhatamPlanEntity plan) async {
    storedKhatam = plan;
  }

  @override
  Future<void> saveStreak(StreakEntity streak) async {}

  @override
  Future<DailyPlanEntity> setPlanCollapsed(bool collapsed) async =>
      DailyPlanEntity.initial();

  @override
  Future<DailyPlanEntity> togglePrayer(String prayerKey) async =>
      DailyPlanEntity.initial();

  @override
  Future<DailyPlanEntity> toggleSunnahSurah() async =>
      DailyPlanEntity.initial();

  @override
  Future<KhatamPlanEntity?> updateKhatamPages(int completedPages) async {
    if (storedKhatam == null) return null;
    storedKhatam = storedKhatam!.copyWith(completedPages: completedPages);
    return storedKhatam;
  }

  @override
  Future<StreakEntity> useGraceDay() async =>
      const StreakEntity(currentStreak: 0, bestStreak: 0, activeDates: []);
}

void main() {
  group("KhatamPlanEntity Tests", () {
    test("30-day plan sets 604 pages and ~20 pages per day dynamic quota", () {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final target = start.add(const Duration(days: 30));

      final plan = KhatamPlanEntity(
        id: "test_30",
        title: "30-Day Ramadan Khatam",
        totalPages: 604,
        completedPages: 0,
        startDate: start,
        targetDate: target,
      );

      expect(plan.totalPages, 604);
      expect(plan.completedPages, 0);
      expect(plan.pagesRemaining, 604);
      expect(plan.progressPercent, 0.0);
      expect(plan.isCompleted, isFalse);
      expect(plan.roundedDailyPagesQuota, 20); // 604 / 31 = 19.48 -> ceil = 20
    });

    test("dynamic quota recalculates downwards when user reads ahead", () {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final target = start.add(const Duration(days: 30));

      // User reads 150 pages ahead of schedule
      final plan = KhatamPlanEntity(
        id: "test_ahead",
        title: "Active Plan",
        totalPages: 604,
        completedPages: 150,
        startDate: start,
        targetDate: target,
      );

      expect(plan.pagesRemaining, 454);
      expect(plan.progressPercent, closeTo(24.83, 0.1));
      expect(plan.dynamicDailyPagesQuota, lessThan(16.0));
      expect(plan.roundedDailyPagesQuota, 15); // 454 / 31 = 14.65 -> ceil = 15
    });

    test("dynamic quota recalculates gently when behind schedule", () {
      final start = DateTime.now().subtract(const Duration(days: 10));
      final target = DateTime.now().add(const Duration(days: 10));

      // 10 days remaining, only 104 pages read (500 pages left)
      final plan = KhatamPlanEntity(
        id: "test_behind",
        title: "Behind Schedule Plan",
        totalPages: 604,
        completedPages: 104,
        startDate: start,
        targetDate: target,
      );

      expect(plan.pagesRemaining, 500);
      expect(plan.daysRemaining, 11);
      expect(plan.roundedDailyPagesQuota, 46); // 500 / 11 = 45.45 -> ceil = 46
    });

    test(
      "isCompleted is true when completedPages equals or exceeds totalPages",
      () {
        final now = DateTime.now();
        final plan = KhatamPlanEntity(
          id: "test_done",
          title: "Completed Khatam",
          totalPages: 604,
          completedPages: 604,
          startDate: now.subtract(const Duration(days: 29)),
          targetDate: now,
        );

        expect(plan.isCompleted, isTrue);
        expect(plan.pagesRemaining, 0);
        expect(plan.progressFraction, 1.0);
        expect(plan.progressPercent, 100.0);
        expect(plan.dynamicDailyPagesQuota, 0.0);
        expect(plan.roundedDailyPagesQuota, 0);
      },
    );

    test("KhatamPlanModel serialization and deserialization roundtrip", () {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final target = start.add(const Duration(days: 60));

      final model = KhatamPlanModel(
        id: "model_test",
        title: "60-Day Khatam",
        totalPages: 604,
        completedPages: 42,
        startDate: start,
        targetDate: target,
        isActive: true,
      );

      final map = model.toMap();
      final restored = KhatamPlanModel.fromMap(map);

      expect(restored.id, model.id);
      expect(restored.title, model.title);
      expect(restored.totalPages, 604);
      expect(restored.completedPages, 42);
      expect(restored.isActive, isTrue);
      expect(restored.pagesRemaining, 562);
    });

    test("sevenDays factory configures 7-day Manzil plan accurately", () {
      final plan = KhatamPlanEntity.sevenDays();
      expect(plan.totalDays, 7);
      expect(plan.daysRemaining, 7);
      expect(plan.isSevenDayManzilPlan, isTrue);
      expect(plan.currentPlanDay, 1);
      expect(plan.roundedDailyPagesQuota, 87);
    });

    test("forDurationDays enforces minimum 3-day guideline", () {
      final tooShort = KhatamPlanEntity.forDurationDays(
        title: "Short Plan",
        days: 1,
      );
      expect(tooShort.totalDays, KhatamPlanEntity.minRecommendedDays);

      final seven = KhatamPlanEntity.forDurationDays(
        title: "7-Day",
        days: 7,
      );
      expect(seven.totalDays, 7);
    });
  });

  group("KhatamManzilHelper Tests", () {
    test("defines all 7 Manzils covering Surahs 1..114 and pages 1..604", () {
      expect(KhatamManzilHelper.manzils.length, 7);

      expect(KhatamManzilHelper.getManzilForDay(1).startKey, "1:1");
      expect(KhatamManzilHelper.getManzilForDay(1).endKey, "4:176");

      expect(KhatamManzilHelper.getManzilForDay(2).startKey, "5:1");
      expect(KhatamManzilHelper.getManzilForDay(2).endKey, "9:129");

      expect(KhatamManzilHelper.getManzilForDay(3).startKey, "10:1");
      expect(KhatamManzilHelper.getManzilForDay(3).endKey, "16:128");

      expect(KhatamManzilHelper.getManzilForDay(4).startKey, "17:1");
      expect(KhatamManzilHelper.getManzilForDay(4).endKey, "25:77");

      expect(KhatamManzilHelper.getManzilForDay(5).startKey, "26:1");
      expect(KhatamManzilHelper.getManzilForDay(5).endKey, "36:83");

      expect(KhatamManzilHelper.getManzilForDay(6).startKey, "37:1");
      expect(KhatamManzilHelper.getManzilForDay(6).endKey, "49:18");

      expect(KhatamManzilHelper.getManzilForDay(7).startKey, "50:1");
      expect(KhatamManzilHelper.getManzilForDay(7).endKey, "114:6");

      expect(KhatamManzilHelper.getManzilForPage(1).number, 1);
      expect(KhatamManzilHelper.getManzilForPage(604).number, 7);
    });
  });

  group("KhatamPlannerModal Widget Tests", () {
    testWidgets(
      "shows 7-Day Sunnah Khatam preset, enforces min 3d stepper, and displays active 7-Manzil schedule without overflow",
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(usedAppLanguageMap.first);
        final fakeRepo = _FakeStreakRepository();
        final streakCubit = StreakCubit(fakeRepo);
        await streakCubit.loadStreak();

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
              BlocProvider.value(value: streakCubit),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale("en"),
              home: Scaffold(body: KhatamPlannerModal()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text("7-Day Sunnah Khatam (7 Manzils)"), findsOneWidget);
        expect(find.text("3d"), findsOneWidget);

        // Start 7-day Manzil plan
        await tester.ensureVisible(find.text("Start Khatam Plan"));
        await tester.tap(find.text("Start Khatam Plan"));
        await tester.pumpAndSettle();

        expect(streakCubit.state.khatamPlan?.totalDays, 7);
        expect(find.text("7-Day Manzil Schedule"), findsOneWidget);
        expect(find.text("Read Manzil 1"), findsOneWidget);
        expect(find.text("Manzil 7"), findsOneWidget);
        expect(tester.takeException(), isNull);

        await streakCubit.close();
        await languageCubit.close();
        await themeCubit.close();
      },
    );
  });
}
