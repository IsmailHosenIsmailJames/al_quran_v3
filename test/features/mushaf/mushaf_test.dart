import "dart:async";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/home/presentation/widgets/quran_tab/quran_quick_actions_bar.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/mushaf_remote_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/repositories/i_mushaf_repository.dart";
import "package:al_quran_v3/src/features/mushaf/domain/usecases/mushaf_usecases.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_app_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_bottom_bar.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

class _CancellableMushafRepository extends FakeMushafRepository {
  final Completer<void> downloadGate = Completer<void>();
  bool cancelled = false;

  @override
  Future<void> downloadAndExtractMushaf({
    required Function(double progress, String status) onProgress,
  }) async {
    onProgress(0.25, "Downloading");
    await downloadGate.future;
    if (cancelled) {
      throw const MushafDownloadCancelledException();
    }
    downloaded = true;
  }

  @override
  void cancelDownload() {
    cancelled = true;
    if (!downloadGate.isCompleted) {
      downloadGate.complete();
    }
  }
}

class _DelayedFirstCheckMushafRepository extends FakeMushafRepository {
  int _checkCalls = 0;
  final Completer<void> firstCheckGate = Completer<void>();

  @override
  Future<bool> isMushafDownloaded() async {
    _checkCalls++;
    if (_checkCalls == 1) {
      await firstCheckGate.future;
    }
    return super.isMushafDownloaded();
  }
}

class FakeMushafRepository implements IMushafRepository {
  bool downloaded = false;
  int lastPage = 1;
  int downloadCalls = 0;

  @override
  Future<bool> isMushafDownloaded() async => downloaded;

  @override
  Future<void> downloadAndExtractMushaf({
    required Function(double progress, String status) onProgress,
  }) async {
    downloadCalls++;
    onProgress(0.5, "Downloading");
    onProgress(1.0, "Done");
    downloaded = true;
  }

  @override
  void cancelDownload() {}

  @override
  Future<void> deleteMushafData() async {
    downloaded = false;
    lastPage = 1;
  }

  @override
  Future<int> getLastReadPage() async => lastPage;

  @override
  Future<void> saveLastReadPage(int page) async {
    lastPage = page;
  }

  @override
  Future<String> getMushafBasePath() async => "/fake/path/mushaf";
}

class _FakeMushafBgService extends BackgroundDownloadService {
  final StreamController<MushafDownloadSnapshot> controller =
      StreamController<MushafDownloadSnapshot>.broadcast();
  MushafDownloadSnapshot currentSnapshot = const MushafDownloadSnapshot();

  @override
  bool get isNativeAndroidSupported => true;

  @override
  bool get isIosLocalNotificationSupported => false;

  @override
  Stream<MushafDownloadSnapshot> get mushafEvents => controller.stream;

  @override
  Future<void> ensureNotificationPermission() async {}

  @override
  Future<DownloadSnapshot> getSnapshot() async =>
      DownloadSnapshot(mushaf: currentSnapshot);

  @override
  void dispose() {
    controller.close();
  }
}

void main() {
  group("Mushaf Clean Architecture Tests", () {
    late FakeMushafRepository fakeRepo;
    late CheckMushafDownloadedUseCase checkDownloadedUseCase;
    late DownloadMushafUseCase downloadUseCase;
    late DeleteMushafUseCase deleteUseCase;
    late GetMushafLastPageUseCase getLastPageUseCase;
    late SaveMushafLastPageUseCase saveLastPageUseCase;

    setUp(() {
      fakeRepo = FakeMushafRepository();
      checkDownloadedUseCase = CheckMushafDownloadedUseCase(fakeRepo);
      downloadUseCase = DownloadMushafUseCase(fakeRepo);
      deleteUseCase = DeleteMushafUseCase(fakeRepo);
      getLastPageUseCase = GetMushafLastPageUseCase(fakeRepo);
      saveLastPageUseCase = SaveMushafLastPageUseCase(fakeRepo);
    });

    test("Initial state is not downloaded", () async {
      expect(await checkDownloadedUseCase(), isFalse);
      expect(await getLastPageUseCase(), equals(1));
    });

    test("Download and save page lifecycle", () async {
      final List<double> progressUpdates = [];
      await downloadUseCase(
        onProgress: (progress, status) {
          progressUpdates.add(progress);
        },
      );

      expect(await checkDownloadedUseCase(), isTrue);
      expect(progressUpdates, contains(1.0));

      await saveLastPageUseCase(150);
      expect(await getLastPageUseCase(), equals(150));

      await deleteUseCase();
      expect(await checkDownloadedUseCase(), isFalse);
    });

    test("MushafCubit opens at explicit initialPage when provided", () async {
      fakeRepo.downloaded = true;
      fakeRepo.lastPage = 10;

      final cubit = MushafCubit(
        checkDownloadedUseCase: checkDownloadedUseCase,
        downloadUseCase: downloadUseCase,
        deleteUseCase: deleteUseCase,
        getLastPageUseCase: getLastPageUseCase,
        saveLastPageUseCase: saveLastPageUseCase,
        getBasePathUseCase: GetMushafBasePathUseCase(fakeRepo),
      );

      await cubit.checkStatus(initialPage: 42);
      expect(cubit.state.dataReady, isTrue);
      expect(cubit.state.currentPage, equals(42));
      await cubit.close();
    });

    test(
      "MushafCubit ignores stale constructor checkStatus after explicit initialPage check",
      () async {
        final delayedRepo = _DelayedFirstCheckMushafRepository()
          ..downloaded = true
          ..lastPage = 10;

        final cubit = MushafCubit(
          checkDownloadedUseCase: CheckMushafDownloadedUseCase(delayedRepo),
          downloadUseCase: DownloadMushafUseCase(delayedRepo),
          deleteUseCase: DeleteMushafUseCase(delayedRepo),
          getLastPageUseCase: GetMushafLastPageUseCase(delayedRepo),
          saveLastPageUseCase: SaveMushafLastPageUseCase(delayedRepo),
          getBasePathUseCase: GetMushafBasePathUseCase(delayedRepo),
        );

        await cubit.checkStatus(initialPage: 108);
        delayedRepo.firstCheckGate.complete();
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.isChecking, isFalse);
        expect(cubit.state.dataReady, isTrue);
        expect(cubit.state.currentPage, equals(108));
        await cubit.close();
      },
    );

    test(
      "MushafCubit cancelDownload resets downloading state cleanly without error",
      () async {
        final cancelRepo = _CancellableMushafRepository();
        final cubit = MushafCubit(
          checkDownloadedUseCase: CheckMushafDownloadedUseCase(cancelRepo),
          downloadUseCase: DownloadMushafUseCase(cancelRepo),
          deleteUseCase: DeleteMushafUseCase(cancelRepo),
          getLastPageUseCase: GetMushafLastPageUseCase(cancelRepo),
          saveLastPageUseCase: SaveMushafLastPageUseCase(cancelRepo),
          getBasePathUseCase: GetMushafBasePathUseCase(cancelRepo),
        );

        await cubit.checkStatus();
        final downloadFuture = cubit.downloadMushaf();
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.isDownloading, isTrue);

        cubit.cancelDownload();
        await downloadFuture;

        expect(cancelRepo.cancelled, isTrue);
        expect(cubit.state.isDownloading, isFalse);
        expect(cubit.state.hasError, isFalse);
        expect(cubit.state.dataReady, isFalse);
        await cubit.close();
      },
    );

    test(
      "MushafCubit single-flight guard ignores duplicate download calls and prepareForOpen preserves active download",
      () async {
        final gateRepo = _CancellableMushafRepository();
        final cubit = MushafCubit(
          checkDownloadedUseCase: CheckMushafDownloadedUseCase(gateRepo),
          downloadUseCase: DownloadMushafUseCase(gateRepo),
          deleteUseCase: DeleteMushafUseCase(gateRepo),
          getLastPageUseCase: GetMushafLastPageUseCase(gateRepo),
          saveLastPageUseCase: SaveMushafLastPageUseCase(gateRepo),
          getBasePathUseCase: GetMushafBasePathUseCase(gateRepo),
        );

        await cubit.checkStatus();
        final firstCall = cubit.downloadMushaf();
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.isDownloading, isTrue);
        expect(cubit.state.downloadProgress, equals(0.25));

        // Simulate tapping download again or re-entering screen via prepareForOpen
        await cubit.downloadMushaf();
        await cubit.prepareForOpen(initialPage: 15);
        await cubit.checkStatus();

        expect(cubit.state.isDownloading, isTrue);
        expect(cubit.state.downloadProgress, equals(0.25));

        gateRepo.downloadGate.complete();
        await firstCall;
        expect(cubit.state.isDownloading, isFalse);
        expect(cubit.state.dataReady, isTrue);
        expect(cubit.state.currentPage, equals(15));
        await cubit.close();
      },
    );

    test(
      "MushafCubit syncs live progress and completion from BackgroundDownloadService",
      () async {
        final bg = _FakeMushafBgService()
          ..currentSnapshot = const MushafDownloadSnapshot(
            status: "downloading",
            progress: 0.35,
            message: "Downloading 17.0 / 49.0 MB",
          );
        final cubit = MushafCubit(
          checkDownloadedUseCase: checkDownloadedUseCase,
          downloadUseCase: downloadUseCase,
          deleteUseCase: deleteUseCase,
          getLastPageUseCase: getLastPageUseCase,
          saveLastPageUseCase: saveLastPageUseCase,
          getBasePathUseCase: GetMushafBasePathUseCase(fakeRepo),
          backgroundDownloadService: bg,
        );

        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.isDownloading, isTrue);
        expect(cubit.state.downloadProgress, closeTo(0.35, 0.001));

        // Events for other Mushaf types (e.g. indopak) must not affect Uthmani MushafCubit
        bg.controller.add(
          const MushafDownloadSnapshot(
            mushafId: "indopak",
            status: "failed",
            progress: 0.0,
            error: "other mushaf failure",
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.isDownloading, isTrue);
        expect(cubit.state.hasError, isFalse);

        bg.controller.add(
          const MushafDownloadSnapshot(
            status: "extracting",
            progress: 0.72,
            message: "Extracting Data...",
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.isExtracting, isTrue);
        expect(cubit.state.downloadProgress, closeTo(0.72, 0.001));

        bg.controller.add(
          const MushafDownloadSnapshot(
            status: "completed",
            progress: 1.0,
            message: "Done",
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(cubit.state.isDownloading, isFalse);
        expect(cubit.state.dataReady, isTrue);

        await cubit.close();
        bg.dispose();
      },
    );

    test(
      "MushafCubit prepareForOpen with autoDownload triggers download and lands on initialPage",
      () async {
        final gateRepo = _CancellableMushafRepository()..downloaded = false;
        final cubit = MushafCubit(
          checkDownloadedUseCase: CheckMushafDownloadedUseCase(gateRepo),
          downloadUseCase: DownloadMushafUseCase(gateRepo),
          deleteUseCase: DeleteMushafUseCase(gateRepo),
          getLastPageUseCase: GetMushafLastPageUseCase(gateRepo),
          saveLastPageUseCase: SaveMushafLastPageUseCase(gateRepo),
          getBasePathUseCase: GetMushafBasePathUseCase(gateRepo),
        );

        await cubit.prepareForOpen(initialPage: 42, autoDownload: true);
        expect(cubit.state.isDownloading, isTrue);

        gateRepo.downloadGate.complete();
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(cubit.state.isDownloading, isFalse);
        expect(cubit.state.dataReady, isTrue);
        expect(cubit.state.currentPage, equals(42));
        await cubit.close();
      },
    );
  });

  group("QuranQuickActionsBar Mushaf progress sync", () {
    testWidgets(
      "shows Mushaf download percentage badge when downloading and renders cleanly without MushafCubit",
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(null);

        // 1. Without MushafCubit in tree
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale("en"),
              home: Scaffold(body: QuranQuickActionsBar()),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text("Mushaf"), findsOneWidget);

        // 2. With MushafCubit actively downloading
        final gateRepo = _CancellableMushafRepository();
        final mushafCubit = MushafCubit(
          checkDownloadedUseCase: CheckMushafDownloadedUseCase(gateRepo),
          downloadUseCase: DownloadMushafUseCase(gateRepo),
          deleteUseCase: DeleteMushafUseCase(gateRepo),
          getLastPageUseCase: GetMushafLastPageUseCase(gateRepo),
          saveLastPageUseCase: SaveMushafLastPageUseCase(gateRepo),
          getBasePathUseCase: GetMushafBasePathUseCase(gateRepo),
        );
        await mushafCubit.checkStatus();
        final dlFuture = mushafCubit.downloadMushaf();
        await tester.pump();

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
              BlocProvider.value(value: mushafCubit),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale("en"),
              home: Scaffold(body: QuranQuickActionsBar()),
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.text("25%"), findsOneWidget);

        gateRepo.downloadGate.complete();
        await dlFuture;
        await mushafCubit.close();
        await languageCubit.close();
        await themeCubit.close();
      },
    );
  });

  group("MushafAppBar View Mode Switcher & Theme", () {
    testWidgets(
      "displays 3-mode switcher, dispatches callbacks, and triggers theme selection",
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(null);
        final switchedModes = <bool>[];
        final selectedThemes = <String>[];

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale("en"),
              home: Scaffold(
                appBar: MushafAppBar(
                  currentPage: 2,
                  isUiVisible: true,
                  onJumpPressed: () {},
                  onDeletePressed: () {},
                  onToggleFullscreen: () {},
                  onSwitchToScriptView: switchedModes.add,
                  currentThemeMode: "paper",
                  onThemeSelected: selectedThemes.add,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final switcherFinder = find.byIcon(FluentIcons.book_open_24_filled);
        expect(switcherFinder, findsOneWidget);

        await tester.tap(switcherFinder);
        await tester.pumpAndSettle();
        expect(find.text("Ayah by Ayah"), findsOneWidget);
        expect(find.text("Reading Mode"), findsOneWidget);
        expect(find.text("Mushaf (15-Line)"), findsOneWidget);

        await tester.tap(find.text("Ayah by Ayah"));
        await tester.pumpAndSettle();
        expect(switchedModes, equals([true]));

        await tester.tap(switcherFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text("Reading Mode"));
        await tester.pumpAndSettle();
        expect(switchedModes, equals([true, false]));

        await tester.tap(find.byIcon(Icons.more_vert_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text("Paper: Dark"));
        await tester.pumpAndSettle();
        expect(selectedThemes, equals(["dark"]));

        await languageCubit.close();
        await themeCubit.close();
      },
    );
  });

  group("MushafBottomBar Layout & Navigation Tests", () {
    testWidgets(
      "renders compactly at 360px without linear slider and triggers Next/Jump actions",
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(null);
        int nextCalls = 0;
        int jumpCalls = 0;

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale("en"),
              home: Scaffold(
                bottomNavigationBar: MushafBottomBar(
                  currentPage: 100,
                  isUiVisible: true,
                  onPageChanged: (_) {},
                  onNextPage: () => nextCalls++,
                  onPrevPage: () {},
                  onJumpPressed: () => jumpCalls++,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text("Page 100"), findsOneWidget);
        expect(find.byType(Slider), findsNothing);

        await tester.tap(find.text("Next"));
        await tester.tap(find.text("Page 100"));
        await tester.pump();
        expect(nextCalls, equals(1));
        expect(jumpCalls, equals(1));

        await languageCubit.close();
        await themeCubit.close();
      },
    );
  });

  group("MushafPageHelper Tests", () {
    test("Juz calculation for standard boundary pages", () {
      expect(MushafPageHelper.getJuzForPage(1), equals(1));
      expect(MushafPageHelper.getJuzForPage(21), equals(1));
      expect(MushafPageHelper.getJuzForPage(22), equals(2));
      expect(MushafPageHelper.getJuzForPage(293), equals(15));
      expect(MushafPageHelper.getJuzForPage(582), equals(30));
      expect(MushafPageHelper.getJuzForPage(604), equals(30));
    });

    test("Page details lookup returns accurate metadata", () {
      final page1 = MushafPageHelper.getPageDetails(1);
      expect(page1.surahNumber, equals(1));
      expect(page1.surahEnglishName, equals("Al-Fatihah"));
      expect(page1.surahArabicName, equals("الفاتحة"));
      expect(page1.juzNumber, equals(1));

      final page2 = MushafPageHelper.getPageDetails(2);
      expect(page2.surahNumber, equals(2));
      expect(page2.surahEnglishName, equals("Al-Baqarah"));
      expect(page2.juzNumber, equals(1));

      final page604 = MushafPageHelper.getPageDetails(604);
      expect(page604.juzNumber, equals(30));
    });

    test("Lists of all Surahs and Juzs are complete", () {
      final surahs = MushafPageHelper.getAllSurahs();
      expect(surahs.length, equals(114));
      expect(surahs.first.englishName, equals("Al-Fatihah"));
      expect(surahs.first.startPage, equals(1));
      expect(surahs.last.englishName, equals("An-Nas"));

      final juzs = MushafPageHelper.getAllJuzs();
      expect(juzs.length, equals(30));
      expect(juzs.first.juzNumber, equals(1));
      expect(juzs.first.startPage, equals(1));
      expect(juzs.last.juzNumber, equals(30));
      expect(juzs.last.startPage, equals(582));
    });

    test("Clamps out-of-bounds pages safely", () {
      final underflow = MushafPageHelper.getPageDetails(0);
      expect(underflow.pageNumber, equals(1));

      final overflow = MushafPageHelper.getPageDetails(999);
      expect(overflow.pageNumber, equals(604));
    });

    test(
      "computePageOpeningSurahNumbers preserves preceding Surah on multi-Surah pages",
      () {
        final fakePages = [
          {
            "lines": [
              {"line_type": "surah_name", "surah_number": 112},
              {"line_type": "ayah"},
              {"line_type": "surah_name", "surah_number": 113},
              {"line_type": "ayah"},
              {"line_type": "surah_name", "surah_number": 114},
            ],
          },
          {
            "lines": [
              {"line_type": "ayah"},
            ],
          },
        ];

        final openingSurahs = MushafPageHelper.computePageOpeningSurahNumbers(
          fakePages,
        );
        expect(openingSurahs, equals([1, 114]));

        // Simulate Juz 30 page: enters at 112 (left over from page 1), adds 113 mid-page
        final multiSurahPages = [
          {
            "lines": [
              {"line_type": "surah_name", "surah_number": 112},
            ],
          },
          {
            "lines": [
              {"line_type": "ayah"},
              {"line_type": "surah_name", "surah_number": 113},
              {"line_type": "ayah"},
            ],
          },
          {
            "lines": [
              {"line_type": "ayah"},
            ],
          },
        ];

        expect(
          MushafPageHelper.computePageOpeningSurahNumbers(multiSurahPages),
          equals([1, 112, 113]),
        );
      },
    );
  });
}
