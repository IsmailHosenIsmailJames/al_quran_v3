import "dart:io";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/localization/languages.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/home/domain/entities/history_element_entity.dart";
import "package:al_quran_v3/src/features/home/domain/repositories/i_history_repository.dart";
import "package:al_quran_v3/src/features/home/domain/usecases/add_history_usecase.dart";
import "package:al_quran_v3/src/features/home/domain/usecases/get_history_usecase.dart";
import "package:al_quran_v3/src/features/home/presentation/cubit/quick_access_cubit.dart";
import "package:al_quran_v3/src/features/home/presentation/cubit/quran_history_cubit.dart";
import "package:al_quran_v3/src/features/home/presentation/widgets/quick_access_popup.dart";
import "package:al_quran_v3/src/features/home/presentation/widgets/quran_tab/quran_quick_access_bar.dart";
import "package:al_quran_v3/src/features/sync/data/services/cloud_sync_service.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

class _FakeHistoryRepo implements IHistoryRepository {
  @override
  List<HistoryElementEntity> getHistory() => const [];

  @override
  Future<void> addHistory({
    required int surahNumber,
    int? ayahNumber,
    int? pageNumber,
  }) async {}

  @override
  Future<void> clearHistory() async {}
}

QuranHistoryCubit _createFakeHistoryCubit() {
  final repo = _FakeHistoryRepo();
  return QuranHistoryCubit(
    getHistoryUseCase: GetHistoryUseCase(repo),
    addHistoryUseCase: AddHistoryUseCase(repo),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Keep Widget Tests before disk Hive open so FakeAsync never contends on Hive file locks.
  group("Quick Access Widget Tests", () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await ThemeFunctions.initThemeFunction();
    });

    testWidgets(
      "Active Shortcuts tab shows items in user order and reorders via arrow controls",
      (tester) async {
        tester.view.physicalSize = const Size(400, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final quickAccessCubit = QuickAccessCubit();
        for (final item in List<QuickAccessModel>.from(quickAccessCubit.state)) {
          quickAccessCubit.removeQuickAccess(item);
        }
        for (final surah in [36, 18, 67]) {
          quickAccessCubit.addQuickAccess(
            QuickAccessModel(
              surahNumber: surah,
              scrollIndex: 1,
              createdAt: DateTime.now(),
            ),
          );
        }

        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(usedAppLanguageMap.first);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
              BlocProvider.value(value: quickAccessCubit),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale("en"),
              home: Scaffold(body: QuickAccessWidget()),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Switch to Active Shortcuts tab
        await tester.tap(find.text("Active Shortcuts (3)"));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(ReorderableListView), findsOneWidget);
        final posYasinBefore = tester.getTopLeft(find.text("Ya-Sin")).dy;
        final posKahfBefore = tester.getTopLeft(find.text("Al-Kahf")).dy;
        expect(posYasinBefore, lessThan(posKahfBefore));

        // Move Al-Kahf (index 1) up to index 0
        final upButtons = find.byIcon(Icons.keyboard_arrow_up_rounded);
        expect(upButtons, findsNWidgets(3));
        await tester.tap(upButtons.at(1));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          quickAccessCubit.state.map((e) => e.surahNumber).toList(),
          [18, 36, 67],
        );

        await quickAccessCubit.close();
        await languageCubit.close();
        await themeCubit.close();
      },
    );

    testWidgets(
      "QuranQuickAccessBar keeps Edit and Add Quick Access accessible when shortcuts are empty",
      (tester) async {
        final quickAccessCubit = QuickAccessCubit();
        for (final item in List<QuickAccessModel>.from(quickAccessCubit.state)) {
          quickAccessCubit.removeQuickAccess(item);
        }
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(usedAppLanguageMap.first);
        final historyCubit = _createFakeHistoryCubit();

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
              BlocProvider.value(value: quickAccessCubit),
              BlocProvider<QuranHistoryCubit>.value(value: historyCubit),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale("en"),
              home: Scaffold(body: QuranQuickAccessBar()),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text("Edit"), findsOneWidget);
        expect(find.text("Add Quick Access"), findsOneWidget);

        await historyCubit.close();
        await quickAccessCubit.close();
        await languageCubit.close();
        await themeCubit.close();
      },
    );
  });

  group("QuickAccessCubit Persistence & Ordering Tests", () {
    late Directory tempDir;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp("quick_access_test_");
      Hive.init(tempDir.path);
      await Hive.openBox("user");
    });

    setUp(() async {
      await Hive.box("user").deleteAll([
        QuickAccessCubit.quickAccessHiveKey,
        QuickAccessCubit.quickAccessUpdatedAtHiveKey,
      ]);
    });

    tearDownAll(() async {
      try {
        await Hive.close().timeout(const Duration(seconds: 2));
      } catch (_) {}
      try {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      } catch (_) {}
    });

    test(
      "preserves custom insertion order without sorting by createdAt and survives reload",
      () async {
        final cubit = QuickAccessCubit();

        for (final item in List<QuickAccessModel>.from(cubit.state)) {
          cubit.removeQuickAccess(item);
        }
        expect(cubit.state, isEmpty);

        // Add in explicit user-chosen sequence: Yasin (36), Kahf (18), Mulk (67), Fussilat (41)
        cubit.addQuickAccess(
          QuickAccessModel(
            surahNumber: 36,
            scrollIndex: 1,
            createdAt: DateTime(2026, 1, 1),
          ),
        );
        cubit.addQuickAccess(
          QuickAccessModel(
            surahNumber: 18,
            scrollIndex: 1,
            createdAt: DateTime(2025, 1, 1), // Older timestamp must NOT reorder
          ),
        );
        cubit.addQuickAccess(
          QuickAccessModel(
            surahNumber: 67,
            scrollIndex: 1,
            createdAt: DateTime(2026, 5, 1),
          ),
        );
        cubit.addQuickAccess(
          QuickAccessModel(
            surahNumber: 41,
            scrollIndex: 1,
            createdAt: DateTime(2024, 1, 1),
          ),
        );

        expect(cubit.state.map((e) => e.surahNumber).toList(), [36, 18, 67, 41]);

        cubit.reload();
        expect(cubit.state.map((e) => e.surahNumber).toList(), [36, 18, 67, 41]);

        final freshCubit = QuickAccessCubit();
        expect(
          freshCubit.state.map((e) => e.surahNumber).toList(),
          [36, 18, 67, 41],
        );

        await freshCubit.close();
        await cubit.close();
      },
    );

    test("deleting all default items persists empty list across restarts", () async {
      final cubit = QuickAccessCubit();
      expect(cubit.state.length, 10);

      for (final item in List<QuickAccessModel>.from(cubit.state)) {
        cubit.removeQuickAccess(item);
      }
      expect(cubit.state, isEmpty);

      cubit.reload();
      expect(cubit.state, isEmpty);

      final restarted = QuickAccessCubit();
      expect(restarted.state, isEmpty);

      await restarted.close();
      await cubit.close();
    });

    test("reorderQuickAccess moves items accurately and persists updatedAt", () async {
      final cubit = QuickAccessCubit();
      for (final item in List<QuickAccessModel>.from(cubit.state)) {
        cubit.removeQuickAccess(item);
      }

      for (final surah in [36, 18, 67, 41]) {
        cubit.addQuickAccess(
          QuickAccessModel(
            surahNumber: surah,
            scrollIndex: 1,
            createdAt: DateTime.now(),
          ),
        );
      }

      // Move 41 (index 3) to index 0
      cubit.reorderQuickAccess(3, 0);
      expect(cubit.state.map((e) => e.surahNumber).toList(), [41, 36, 18, 67]);

      // Move 36 (index 1) down to index 3 (after 67)
      cubit.reorderQuickAccess(1, 3);
      expect(cubit.state.map((e) => e.surahNumber).toList(), [41, 18, 67, 36]);

      expect(
        Hive.box("user").get(QuickAccessCubit.quickAccessUpdatedAtHiveKey),
        isA<int>(),
      );

      final freshCubit = QuickAccessCubit();
      expect(
        freshCubit.state.map((e) => e.surahNumber).toList(),
        [41, 18, 67, 36],
      );

      await freshCubit.close();
      await cubit.close();
    });
  });

  group("CloudSyncService.resolveQuickAccessConflict Tests", () {
    test("pushes local edits/deletes when local timestamp is newer than cloud", () {
      expect(
        CloudSyncService.resolveQuickAccessConflict(
          hasLocalList: true,
          localUpdatedAt: 2000,
          hasCloudDoc: true,
          cloudUpdatedAt: 1000,
        ),
        QuickAccessSyncAction.pushLocal,
      );
    });

    test("pulls cloud when local has never been modified or cloud is newer", () {
      expect(
        CloudSyncService.resolveQuickAccessConflict(
          hasLocalList: false,
          localUpdatedAt: 0,
          hasCloudDoc: true,
          cloudUpdatedAt: 1000,
        ),
        QuickAccessSyncAction.pullCloud,
      );
      expect(
        CloudSyncService.resolveQuickAccessConflict(
          hasLocalList: true,
          localUpdatedAt: 1000,
          hasCloudDoc: true,
          cloudUpdatedAt: 3000,
        ),
        QuickAccessSyncAction.pullCloud,
      );
    });

    test("pushes local when cloud document does not exist yet", () {
      expect(
        CloudSyncService.resolveQuickAccessConflict(
          hasLocalList: true,
          localUpdatedAt: 500,
          hasCloudDoc: false,
          cloudUpdatedAt: 0,
        ),
        QuickAccessSyncAction.pushLocal,
      );
    });

    test("returns noop when both local and cloud timestamps match", () {
      expect(
        CloudSyncService.resolveQuickAccessConflict(
          hasLocalList: true,
          localUpdatedAt: 1000,
          hasCloudDoc: true,
          cloudUpdatedAt: 1000,
        ),
        QuickAccessSyncAction.noop,
      );
    });
  });
}
