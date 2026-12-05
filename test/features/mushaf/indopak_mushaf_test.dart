import "dart:async";
import "dart:convert";
import "dart:io";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/indopak_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/repositories/i_mushaf_repository.dart";
import "package:al_quran_v3/src/features/mushaf/domain/usecases/mushaf_usecases.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/indopak_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/mushaf_download_view.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_app_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_bottom_bar.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:path/path.dart" as p;
import "package:shared_preferences/shared_preferences.dart";

// Minimal 1x1 transparent PNG bytes (decoded cleanly by Flutter's image codec).
final List<int> _kSampleImageBytes = base64Decode(
  "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==",
);

class _FakeIndoPakDataSource extends IndoPakMushafDataSource {
  String fakeBasePath = "/fake/path/mushaf_indopak";
  int savedLastPage = 1;
  bool downloaded = false;
  Completer<void>? downloadGate;
  bool cancelled = false;
  int downloadCalls = 0;

  @override
  Future<String> getBasePath() async => fakeBasePath;

  @override
  Future<bool> isMushafDownloaded() async => downloaded;

  @override
  Future<int> getLastReadPage() async => savedLastPage;

  @override
  Future<void> saveLastReadPage(int page) async {
    savedLastPage = page.clamp(1, IndopakMushafMetadata.totalPages);
  }

  @override
  Future<void> downloadFullOfflinePackage({
    required void Function(double progress, String status) onProgress,
  }) async {
    downloadCalls++;
    cancelled = false;
    onProgress(0.4, "Downloading Indo-Pak Mushaf...");
    if (downloadGate != null) {
      await downloadGate!.future;
      if (cancelled) {
        throw const IndoPakDownloadCancelledException();
      }
    }
    onProgress(0.85, "Extracting pages...");
    downloaded = true;
    onProgress(1.0, "Done");
  }

  @override
  void cancelOfflineDownload() {
    cancelled = true;
    if (downloadGate != null && !downloadGate!.isCompleted) {
      downloadGate!.complete();
    }
  }

  @override
  Future<void> deleteAllData() async {
    downloaded = false;
  }
}

class _FakeUthmaniRepository implements IMushafRepository {
  bool downloaded = false;
  int lastPage = 1;

  @override
  Future<bool> isMushafDownloaded() async => downloaded;

  @override
  Future<void> downloadAndExtractMushaf({
    required Function(double progress, String status) onProgress,
  }) async {
    onProgress(0.5, "Downloading");
    onProgress(1.0, "Done");
    downloaded = true;
  }

  @override
  void cancelDownload() {}

  @override
  Future<void> deleteMushafData() async {
    downloaded = false;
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

MushafCubit _createUthmaniCubit(_FakeUthmaniRepository repo) {
  return MushafCubit(
    checkDownloadedUseCase: CheckMushafDownloadedUseCase(repo),
    downloadUseCase: DownloadMushafUseCase(repo),
    deleteUseCase: DeleteMushafUseCase(repo),
    getLastPageUseCase: GetMushafLastPageUseCase(repo),
    saveLastPageUseCase: SaveMushafLastPageUseCase(repo),
    getBasePathUseCase: GetMushafBasePathUseCase(repo),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group("IndopakMushafMetadata Tests", () {
    test("has valid 847 pages, 30 Juzs, and 114 monotonic Surah start pages", () {
      expect(IndopakMushafMetadata.totalPages, equals(847));
      expect(IndopakMushafMetadata.juzStartPages.length, equals(30));
      expect(IndopakMushafMetadata.surahStartPages.length, equals(114));

      for (int i = 0; i < IndopakMushafMetadata.juzStartPages.length; i++) {
        final page = IndopakMushafMetadata.juzStartPages[i];
        expect(page, greaterThanOrEqualTo(1));
        expect(page, lessThanOrEqualTo(847));
        if (i > 0) {
          expect(page, greaterThan(IndopakMushafMetadata.juzStartPages[i - 1]));
        }
      }

      for (int i = 0; i < IndopakMushafMetadata.surahStartPages.length; i++) {
        final page = IndopakMushafMetadata.surahStartPages[i];
        expect(page, greaterThanOrEqualTo(1));
        expect(page, lessThanOrEqualTo(847));
        if (i > 0) {
          expect(
            page,
            greaterThanOrEqualTo(IndopakMushafMetadata.surahStartPages[i - 1]),
          );
        }
      }

      expect(IndopakMushafMetadata.getSurahStartPage(1), equals(1));
      expect(IndopakMushafMetadata.getSurahStartPage(2), equals(2));
      expect(IndopakMushafMetadata.getSurahStartPage(9), equals(259));
      expect(IndopakMushafMetadata.getSurahStartPage(15), equals(363));
      expect(IndopakMushafMetadata.getSurahStartPage(17), equals(392));
      expect(IndopakMushafMetadata.getSurahStartPage(78), equals(818));
      expect(IndopakMushafMetadata.getSurahStartPage(111), equals(846));
      expect(IndopakMushafMetadata.getSurahStartPage(112), equals(846));
      expect(IndopakMushafMetadata.getSurahStartPage(113), equals(846));
      expect(IndopakMushafMetadata.getSurahStartPage(114), equals(847));
    });

    test("Juz and page details calculation at boundary pages", () {
      expect(IndopakMushafMetadata.getJuzForPage(1), equals(1));
      expect(IndopakMushafMetadata.getJuzForPage(27), equals(1));
      expect(IndopakMushafMetadata.getJuzForPage(28), equals(2));
      expect(IndopakMushafMetadata.getJuzForPage(392), equals(15));
      expect(IndopakMushafMetadata.getJuzForPage(818), equals(30));
      expect(IndopakMushafMetadata.getJuzForPage(847), equals(30));

      final p1 = IndopakMushafMetadata.getPageDetails(1);
      expect(p1.surahNumber, equals(1));
      expect(p1.juzNumber, equals(1));
      expect(p1.startAyah, equals(1));

      final p259 = IndopakMushafMetadata.getPageDetails(259);
      expect(p259.surahNumber, equals(9));
      expect(p259.juzNumber, equals(10));

      final p847 = IndopakMushafMetadata.getPageDetails(847);
      expect(p847.surahNumber, equals(114));
      expect(p847.juzNumber, equals(30));
    });

    test("getPageForAyahKey and convertPageBetweenTypes map accurately", () {
      expect(
        MushafPageHelper.getPageForAyahKey("1:1", MushafType.indopak),
        equals(1),
      );
      expect(
        MushafPageHelper.getPageForAyahKey("17:1", MushafType.indopak),
        equals(392),
      );
      expect(
        MushafPageHelper.getPageForAyahKey("78:1", MushafType.indopak),
        equals(818),
      );
      expect(
        MushafPageHelper.getPageForAyahKey("114:1", MushafType.indopak),
        equals(847),
      );

      expect(
        MushafPageHelper.convertPageBetweenTypes(
          282,
          from: MushafType.uthmani,
          to: MushafType.indopak,
        ),
        equals(392),
      );
      expect(
        MushafPageHelper.convertPageBetweenTypes(
          818,
          from: MushafType.indopak,
          to: MushafType.uthmani,
        ),
        equals(582),
      );
    });
  });

  group("IndoPakPaperTheme Color Matrix Tests", () {
    test("resolves auto theme based on system brightness", () {
      final autoLight = IndoPakPaperTheme.resolve("auto", Brightness.light);
      expect(autoLight.paperColor, equals(const Color(0xFFFAF6EC)));

      final autoDark = IndoPakPaperTheme.resolve("auto", Brightness.dark);
      expect(autoDark.paperColor, equals(const Color(0xFF121212)));
      expect(autoDark.inkColor, equals(const Color(0xFFEAE4D7)));

      final whiteTheme = IndoPakPaperTheme.resolve("white", Brightness.dark);
      expect(whiteTheme.isIdentity, isTrue);
    });

    test("color matrix maps pure black to inkColor and pure white to paperColor", () {
      const paper = Color(0xFF121212);
      const ink = Color(0xFFEAE4D7);
      final m = IndoPakPaperTheme.buildColorMatrix(
        paperColor: paper,
        inkColor: ink,
      );
      expect(m.length, equals(20));

      final blackOutR = (m[0] * 0 + m[4]).round();
      final blackOutG = (m[6] * 0 + m[9]).round();
      final blackOutB = (m[12] * 0 + m[14]).round();
      expect(blackOutR, equals(0xEA));
      expect(blackOutG, equals(0xE4));
      expect(blackOutB, equals(0xD7));

      final whiteOutR = (m[0] * 255 + m[4]).round();
      final whiteOutG = (m[6] * 255 + m[9]).round();
      final whiteOutB = (m[12] * 255 + m[14]).round();
      expect(whiteOutR, equals(0x12));
      expect(whiteOutG, equals(0x12));
      expect(whiteOutB, equals(0x12));
    });
  });

  group("IndoPakMushafCubit Offline Lifecycle Tests", () {
    test(
      "prepareForOpen loads saved page or clamps explicit initialPage when downloaded",
      () async {
        final ds = _FakeIndoPakDataSource()
          ..downloaded = true
          ..savedLastPage = 392;
        final cubit = IndoPakMushafCubit(dataSource: ds);

        await cubit.prepareForOpen();
        expect(cubit.state.dataReady, isTrue);
        expect(cubit.state.currentPage, equals(392));

        await cubit.prepareForOpen(initialPage: 999);
        expect(cubit.state.currentPage, equals(847));
        expect(ds.savedLastPage, equals(847));

        await cubit.setPage(0);
        expect(cubit.state.currentPage, equals(1));
        expect(ds.savedLastPage, equals(1));

        cubit.toggleUiVisibility();
        expect(cubit.state.isUiVisible, isFalse);

        await cubit.close();
      },
    );

    test(
      "prepareForOpen with autoDownload starts download automatically and opens at target page",
      () async {
        final ds = _FakeIndoPakDataSource()
          ..downloaded = false
          ..downloadGate = Completer<void>();
        final cubit = IndoPakMushafCubit(dataSource: ds);

        await cubit.prepareForOpen(initialPage: 392, autoDownload: true);
        expect(cubit.state.isDownloading, isTrue);
        expect(ds.downloadCalls, equals(1));

        ds.downloadGate!.complete();
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(cubit.state.isDownloading, isFalse);
        expect(cubit.state.dataReady, isTrue);
        expect(cubit.state.currentPage, equals(392));
        expect(ds.savedLastPage, equals(392));

        await cubit.close();
      },
    );

    test("offline download, cancellation, and delete update state cleanly", () async {
      final ds = _FakeIndoPakDataSource()..downloadGate = Completer<void>();
      final cubit = IndoPakMushafCubit(dataSource: ds);

      await cubit.checkStatus();
      final dlFuture = cubit.downloadMushaf();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.isDownloading, isTrue);

      cubit.cancelDownload();
      await dlFuture;
      expect(cubit.state.isDownloading, isFalse);
      expect(cubit.state.hasError, isFalse);
      expect(cubit.state.dataReady, isFalse);

      ds.downloadGate = null;
      await cubit.downloadMushaf();
      expect(cubit.state.dataReady, isTrue);

      await cubit.deleteMushaf();
      expect(cubit.state.dataReady, isFalse);

      await cubit.close();
    });
  });

  group("MushafDownloadView 2-Mushaf List Tests", () {
    testWidgets(
      "renders both 15-Line Uthmani and 13-Line Indo-Pak cards with previews, features, and download/open actions",
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(null);
        final uthmaniRepo = _FakeUthmaniRepository();
        final uthmaniCubit = _createUthmaniCubit(uthmaniRepo);
        final indoPakDs = _FakeIndoPakDataSource();
        final indoPakCubit = IndoPakMushafCubit(dataSource: indoPakDs);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
              BlocProvider.value(value: uthmaniCubit),
              BlocProvider.value(value: indoPakCubit),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale("en"),
              home: MushafDownloadView(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(tester.takeException(), isNull);
        expect(find.text("KFGQPC V4"), findsOneWidget);
        expect(find.text("~49 MB"), findsOneWidget);
        expect(find.text("13-Line Taj Company"), findsOneWidget);
        expect(find.text("847 Pages"), findsOneWidget);
        expect(find.text("~43 MB"), findsOneWidget);

        // Now mark both downloaded and verify Open buttons appear
        uthmaniRepo.downloaded = true;
        indoPakDs.downloaded = true;
        await uthmaniCubit.checkStatus();
        await indoPakCubit.checkStatus();
        await tester.pump();

        expect(find.text("Open"), findsNWidgets(2));

        await uthmaniCubit.close();
        await indoPakCubit.close();
        await languageCubit.close();
        await themeCubit.close();
      },
    );
  });

  group("IndopakMushafScreen Two-Finger Pinch-to-Zoom Tests", () {
    testWidgets(
      "allows zooming in with two-finger pinch gesture without PageView stealing the gesture",
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final tempDir = Directory.systemTemp.createTempSync(
          "indopak_pinch_test_",
        );
        addTearDown(() {
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });
        final pagesDir = Directory(p.join(tempDir.path, "pages"))
          ..createSync(recursive: true);
        File(
          p.join(pagesDir.path, "001.webp"),
        ).writeAsBytesSync(_kSampleImageBytes);
        File(
          p.join(pagesDir.path, "002.webp"),
        ).writeAsBytesSync(_kSampleImageBytes);
        File(
          p.join(pagesDir.path, "847.webp"),
        ).writeAsBytesSync(_kSampleImageBytes);
        File(
          p.join(tempDir.path, IndoPakMushafDataSource.readyMarkerFile),
        ).writeAsStringSync("ok");

        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(null);
        final indoPakDs = _FakeIndoPakDataSource()
          ..fakeBasePath = tempDir.path
          ..downloaded = true
          ..savedLastPage = 1;
        final indoPakCubit = IndoPakMushafCubit(dataSource: indoPakDs);
        await indoPakCubit.checkStatus(initialPage: 1);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
              BlocProvider.value(value: indoPakCubit),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale("en"),
              home: IndopakMushafScreen(initialPage: 1),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(InteractiveViewer), findsOneWidget);
        expect(find.text("Juz 1 • Page 1/847"), findsOneWidget);

        final InteractiveViewer viewerBefore = tester.widget(
          find.byType(InteractiveViewer),
        );
        final controller = viewerBefore.transformationController!;
        expect(controller.value.getMaxScaleOnAxis(), closeTo(1.0, 0.01));

        // Perform a two-finger pinch-out gesture at the center of the InteractiveViewer
        final Offset center = tester.getCenter(find.byType(InteractiveViewer));
        final TestGesture finger1 = await tester.startGesture(
          center - const Offset(20, 0),
          pointer: 1,
        );
        final TestGesture finger2 = await tester.startGesture(
          center + const Offset(20, 0),
          pointer: 2,
        );
        await tester.pump();

        for (int i = 1; i <= 5; i++) {
          await finger1.moveTo(center - Offset(20.0 + i * 24.0, 0));
          await finger2.moveTo(center + Offset(20.0 + i * 24.0, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }

        await finger1.up();
        await finger2.up();
        await tester.pumpAndSettle();

        expect(controller.value.getMaxScaleOnAxis(), greaterThan(1.5));
        expect(find.text("Juz 1 • Page 1/847"), findsOneWidget);

        await indoPakCubit.close();
        await languageCubit.close();
        await themeCubit.close();
      },
    );
  });

  group("Indo-Pak Shared Widget Tests", () {
    testWidgets(
      "MushafAppBar renders 847 total pages and switches to Uthmani Mushaf",
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(null);
        final switchedMushafs = <MushafType>[];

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
                  currentPage: 392,
                  isUiVisible: true,
                  mushafType: MushafType.indopak,
                  onJumpPressed: () {},
                  onDeletePressed: () {},
                  onToggleFullscreen: () {},
                  onSwitchToScriptView: (_) {},
                  onSwitchMushafType: switchedMushafs.add,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text("Juz 15 • Page 392/847"), findsOneWidget);

        await tester.tap(find.byIcon(FluentIcons.book_open_24_filled));
        await tester.pumpAndSettle();
        await tester.tap(find.text("Mushaf (15-Line)"));
        await tester.pumpAndSettle();
        expect(switchedMushafs, equals([MushafType.uthmani]));

        await languageCubit.close();
        await themeCubit.close();
      },
    );

    testWidgets(
      "MushafBottomBar supports 847 total pages without overflow at 360px",
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(null);
        final committed = <int>[];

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
                  currentPage: 847,
                  totalPages: 847,
                  isUiVisible: true,
                  onPageChanged: committed.add,
                  onNextPage: () {},
                  onPrevPage: () {},
                  onJumpPressed: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text("Page 847"), findsOneWidget);
        final Slider slider = tester.widget(find.byType(Slider));
        expect(slider.max, equals(847.0));

        await languageCubit.close();
        await themeCubit.close();
      },
    );
  });
}
