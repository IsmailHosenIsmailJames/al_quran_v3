import "dart:async";
import "dart:convert";
import "dart:io";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/hafizi_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/indopak_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/madinah_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/repositories/i_mushaf_repository.dart";
import "package:al_quran_v3/src/features/mushaf/domain/usecases/mushaf_usecases.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/hafizi_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/indopak_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/hafizi_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/madinah_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/hafizi_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/madinah_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/mushaf_download_view.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_app_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_bottom_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_vertical_scroll_helper.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/auto_scroll/auto_scroll_floating_hud.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:path/path.dart" as p;
import "package:scrollable_positioned_list/scrollable_positioned_list.dart";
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

class _FakeHafiziDataSource extends HafiziMushafDataSource {
  String fakeBasePath = "/fake/path/mushaf_hafizi";
  int savedLastPage = 1;
  bool downloaded = false;

  @override
  Future<String> getBasePath() async => fakeBasePath;

  @override
  Future<bool> isMushafDownloaded() async => downloaded;

  @override
  Future<int> getLastReadPage() async => savedLastPage;

  @override
  Future<void> saveLastReadPage(int page) async {
    savedLastPage = page.clamp(1, HafiziMushafMetadata.totalPages);
  }

  @override
  Future<void> deleteAllData() async {
    downloaded = false;
  }
}

class _FakeMadinahDataSource extends MadinahMushafDataSource {
  String fakeBasePath = "/fake/path/mushaf_madinah";
  int savedLastPage = 1;
  bool downloaded = false;

  @override
  Future<String> getBasePath() async => fakeBasePath;

  @override
  Future<bool> isMushafDownloaded() async => downloaded;

  @override
  Future<int> getLastReadPage() async => savedLastPage;

  @override
  Future<void> saveLastReadPage(int page) async {
    savedLastPage = page.clamp(1, MadinahMushafDataSource.totalPages);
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

class _FakeImageMushafBgService extends BackgroundDownloadService {
  final StreamController<MushafDownloadSnapshot> controller =
      StreamController<MushafDownloadSnapshot>.broadcast();
  Map<String, MushafDownloadSnapshot> mushafSnapshots = {};
  String? startedMushafId;
  String? startedZipPath;
  String? cancelledMushafId;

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
      DownloadSnapshot(mushafs: mushafSnapshots);

  @override
  Future<void> startMushafDownload({
    String mushafId = "uthmani",
    String? title,
    String? resultTitle,
    String? resultBody,
    required String primaryUrl,
    required String fallbackUrl,
    required String zipFilePath,
    required String baseDirPath,
    required String readyMarkerFile,
  }) async {
    startedMushafId = mushafId;
    startedZipPath = zipFilePath;
  }

  @override
  Future<void> cancelMushafDownload({String mushafId = "uthmani"}) async {
    cancelledMushafId = mushafId;
  }

  @override
  void dispose() {
    controller.close();
  }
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

    test(
      "syncs live foreground download progress, completion, and isolates events by mushafId",
      () async {
        final bg = _FakeImageMushafBgService()
          ..mushafSnapshots = {
            "indopak": const MushafDownloadSnapshot(
              mushafId: "indopak",
              status: "downloading",
              progress: 0.42,
              message: "Downloading 18.0 / 43.0 MB",
            ),
          };
        final ds = _FakeIndoPakDataSource();
        final cubit = IndoPakMushafCubit(
          dataSource: ds,
          backgroundDownloadService: bg,
        );

        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.isDownloading, isTrue);
        expect(cubit.state.downloadProgress, closeTo(0.42, 0.001));

        // Events for another Mushaf (e.g., uthmani) must be ignored
        bg.controller.add(
          const MushafDownloadSnapshot(
            mushafId: "uthmani",
            status: "failed",
            progress: 0.0,
            error: "unrelated error",
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.isDownloading, isTrue);
        expect(cubit.state.hasError, isFalse);

        // Extraction event for indopak
        bg.controller.add(
          const MushafDownloadSnapshot(
            mushafId: "indopak",
            status: "extracting",
            progress: 0.78,
            message: "Extracting Data...",
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.isExtracting, isTrue);
        expect(cubit.state.downloadProgress, closeTo(0.78, 0.001));

        // Completion event for indopak
        ds.downloaded = true;
        bg.controller.add(
          const MushafDownloadSnapshot(
            mushafId: "indopak",
            status: "completed",
            progress: 1.0,
            message: "Done",
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(cubit.state.isDownloading, isFalse);
        expect(cubit.state.isExtracting, isFalse);
        expect(cubit.state.dataReady, isTrue);

        // Cancel routes the exact mushafId
        cubit.cancelDownload();
        expect(bg.cancelledMushafId, equals("indopak"));

        // Different Mushaf IDs get distinct iOS notification IDs
        expect(
          bg.iosProgressNotifIdFor("indopak"),
          isNot(equals(bg.iosProgressNotifIdFor("uthmani"))),
        );
        expect(
          bg.iosProgressNotifIdFor("warsh"),
          isNot(equals(bg.iosProgressNotifIdFor("indopak"))),
        );

        await cubit.close();
        bg.dispose();
      },
    );
  });

  group("MushafDownloadView 4-Mushaf List Tests", () {
    testWidgets(
      "renders 4 compact Mushaf cards without feature chips or Offline Ready badges",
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
        final hafiziDs = _FakeHafiziDataSource();
        final hafiziCubit = HafiziMushafCubit(dataSource: hafiziDs);
        final madinahDs = _FakeMadinahDataSource();
        final madinahCubit = MadinahMushafCubit(dataSource: madinahDs);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
              BlocProvider.value(value: uthmaniCubit),
              BlocProvider.value(value: indoPakCubit),
              BlocProvider.value(value: hafiziCubit),
              BlocProvider.value(value: madinahCubit),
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
        expect(find.text("Madani Mushaf Layout"), findsOneWidget);
        expect(find.text("~49 MB"), findsOneWidget);
        expect(find.text("Madinah Mushaf"), findsOneWidget);
        expect(find.text("604 Pages • King Fahd Classic"), findsOneWidget);
        expect(find.text("~115 MB"), findsOneWidget);
        expect(find.text("Indopak 13 Line"), findsOneWidget);
        expect(find.text("847 Pages • Taj Company"), findsOneWidget);
        expect(find.text("~42 MB"), findsOneWidget);
        expect(find.text("Indopak 15 Line"), findsOneWidget);
        expect(find.text("610 Pages • Hafizi"), findsOneWidget);
        expect(find.text("~60 MB"), findsOneWidget);
        // Feature chips removed for compact layout
        expect(find.text("KFGQPC V4"), findsNothing);
        expect(find.text("Word Audio"), findsNothing);

        // Now mark all four downloaded and verify Open buttons appear without Offline Ready
        uthmaniRepo.downloaded = true;
        indoPakDs.downloaded = true;
        hafiziDs.downloaded = true;
        madinahDs.downloaded = true;
        await uthmaniCubit.checkStatus();
        await indoPakCubit.checkStatus();
        await hafiziCubit.checkStatus();
        await madinahCubit.checkStatus();
        await tester.pump();

        expect(find.text("Open"), findsNWidgets(4));
        expect(find.text("Offline Ready"), findsNothing);

        await uthmaniCubit.close();
        await indoPakCubit.close();
        await hafiziCubit.close();
        await madinahCubit.close();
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

    testWidgets(
      "IndopakMushafScreen defaults to vertical scroll, syncs pages on drag, switches to horizontal, and drives Auto-Scroll",
      (tester) async {
        tester.view.physicalSize = const Size(420, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final tempDir = Directory.systemTemp.createTempSync(
          "indopak_vertical_test_",
        );
        addTearDown(() {
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });
        final pagesDir = Directory(p.join(tempDir.path, "pages"))
          ..createSync(recursive: true);
        for (int pNum = 1; pNum <= 8; pNum++) {
          final padded = pNum.toString().padLeft(3, "0");
          File(
            p.join(pagesDir.path, "$padded.webp"),
          ).writeAsBytesSync(_kSampleImageBytes);
        }
        File(
          p.join(tempDir.path, IndoPakMushafDataSource.readyMarkerFile),
        ).writeAsStringSync("ok");

        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(null);
        final autoScrollCubit = AutoScrollCubit();
        final indoPakDs = _FakeIndoPakDataSource()
          ..fakeBasePath = tempDir.path
          ..downloaded = true
          ..savedLastPage = 1;
        final indoPakCubit = IndoPakMushafCubit(dataSource: indoPakDs);
        await indoPakCubit.checkStatus(initialPage: 1);

        expect(MushafScrollModePreference.isVertical(), isTrue);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
              BlocProvider.value(value: indoPakCubit),
              BlocProvider.value(value: autoScrollCubit),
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

        // Vertical ScrollablePositionedList is active by default (no PageView or MushafBottomBar)
        expect(find.byType(ScrollablePositionedList), findsOneWidget);
        expect(find.byType(PageView), findsNothing);
        expect(find.byType(MushafBottomBar), findsNothing);
        expect(find.byType(AutoScrollFloatingHud), findsOneWidget);
        expect(find.text("Juz 1 • Page 1/847"), findsOneWidget);

        // Activate Auto-Scroll from floating FAB
        await tester.tap(find.byIcon(Icons.keyboard_double_arrow_down_rounded));
        await tester.pump();
        expect(autoScrollCubit.state.isActive, isTrue);
        expect(autoScrollCubit.state.isPlaying, isTrue);
        expect(find.text("Auto-Scroll"), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AutoScrollFloatingHud),
            matching: find.text("Page 1"),
          ),
          findsOneWidget,
        );
        expect(find.text("Active"), findsOneWidget);

        // Let Auto-Scroll advance downward through pages
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump(const Duration(milliseconds: 250));

        // Manual user drag pauses Auto-Scroll via pauseByTouch() and updates active page
        await tester.drag(
          find.byType(ScrollablePositionedList),
          const Offset(0, -500),
        );
        await tester.pump();
        await tester.drag(
          find.byType(ScrollablePositionedList),
          const Offset(0, -500),
        );
        await tester.pumpAndSettle();

        expect(autoScrollCubit.state.isActive, isTrue);
        expect(autoScrollCubit.state.isPlaying, isFalse);
        expect(autoScrollCubit.state.isPausedByTouch, isTrue);
        expect(find.text("Paused"), findsOneWidget);
        expect(indoPakDs.savedLastPage, greaterThan(1));

        // Dismiss Auto-Scroll HUD cleanly
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pump();
        expect(autoScrollCubit.state.isActive, isFalse);

        // Switch from Vertical Scroll to Horizontal Pages via MushafAppBar menu
        await tester.tap(find.byIcon(FluentIcons.book_open_24_filled));
        await tester.pumpAndSettle();
        await tester.tap(find.text("Horizontal Pages"));
        await tester.pumpAndSettle();

        expect(find.byType(PageView), findsOneWidget);
        expect(find.byType(MushafBottomBar), findsOneWidget);
        expect(find.byType(Slider), findsNothing);
        expect(find.byType(ScrollablePositionedList), findsNothing);
        expect(find.byType(AutoScrollFloatingHud), findsNothing);

        await indoPakCubit.close();
        await autoScrollCubit.close();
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
      "MushafBottomBar supports 847 total pages cleanly without linear slider or overflow at 360px",
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(null);
        int prevCalls = 0;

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
                  onPageChanged: (_) {},
                  onNextPage: () {},
                  onPrevPage: () => prevCalls++,
                  onJumpPressed: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text("Page 847"), findsOneWidget);
        expect(find.byType(Slider), findsNothing);

        await tester.tap(find.text("Previous"));
        expect(prevCalls, equals(1));

        await languageCubit.close();
        await themeCubit.close();
      },
    );
  });

  group("HafiziMushafMetadata & HafiziMushafScreen Tests", () {
    test("has valid 610 pages, 30 Juzs, and 114 monotonic Surah start pages", () {
      expect(HafiziMushafMetadata.totalPages, equals(610));
      expect(HafiziMushafMetadata.juzStartPages.length, equals(30));
      expect(HafiziMushafMetadata.surahStartPages.length, equals(114));

      for (int i = 0; i < HafiziMushafMetadata.juzStartPages.length; i++) {
        final page = HafiziMushafMetadata.juzStartPages[i];
        expect(page, greaterThanOrEqualTo(1));
        expect(page, lessThanOrEqualTo(610));
        if (i > 0) {
          expect(page, greaterThan(HafiziMushafMetadata.juzStartPages[i - 1]));
        }
      }

      for (int i = 0; i < HafiziMushafMetadata.surahStartPages.length; i++) {
        final page = HafiziMushafMetadata.surahStartPages[i];
        expect(page, greaterThanOrEqualTo(1));
        expect(page, lessThanOrEqualTo(610));
        if (i > 0) {
          expect(
            page,
            greaterThanOrEqualTo(HafiziMushafMetadata.surahStartPages[i - 1]),
          );
        }
      }

      expect(HafiziMushafMetadata.getSurahStartPage(1), equals(1));
      expect(HafiziMushafMetadata.getSurahStartPage(2), equals(2));
      expect(HafiziMushafMetadata.getSurahStartPage(18), equals(293));
      expect(HafiziMushafMetadata.getSurahStartPage(78), equals(586));
      expect(HafiziMushafMetadata.getSurahStartPage(114), equals(610));
      expect(HafiziMushafMetadata.getJuzForPage(1), equals(1));
      expect(HafiziMushafMetadata.getJuzForPage(586), equals(30));
      expect(HafiziMushafMetadata.getJuzForPage(610), equals(30));

      expect(
        MushafPageHelper.totalPagesFor(MushafType.hafizi),
        equals(610),
      );
      expect(
        MushafPageHelper.getPageForAyahKey("78:1", MushafType.hafizi),
        equals(586),
      );
    });

    testWidgets(
      "HafiziMushafScreen opens at requested page with edge-to-edge mobile width",
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final tempDir = Directory.systemTemp.createTempSync("hafizi_test_");
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final pagesDir = Directory(p.join(tempDir.path, "pages"))
          ..createSync(recursive: true);
        for (int pNum in [1, 2, 610]) {
          File(
            p.join(pagesDir.path, "${pNum.toString().padLeft(3, '0')}.webp"),
          ).writeAsBytesSync(_kSampleImageBytes);
        }
        File(p.join(tempDir.path, ".hafizi_ready")).writeAsStringSync("ok");

        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(null);
        final hafiziDs = _FakeHafiziDataSource()
          ..fakeBasePath = tempDir.path
          ..downloaded = true
          ..savedLastPage = 1;
        final hafiziCubit = HafiziMushafCubit(dataSource: hafiziDs);
        await hafiziCubit.checkStatus(initialPage: 1);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
              BlocProvider.value(value: hafiziCubit),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale("en"),
              home: HafiziMushafScreen(initialPage: 1),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text("Juz 1 • Page 1/610"), findsOneWidget);
        expect(find.byType(ScrollablePositionedList), findsOneWidget);

        await hafiziCubit.close();
        await languageCubit.close();
        await themeCubit.close();
      },
    );
  });

  group("MadinahMushafScreen & 604-page Color Mushaf Tests", () {
    test("MushafPageHelper maps Madinah 604 pages 1:1 with Uthmani", () {
      expect(ImageMushafConfig.madinahColor.preserveOriginalColors, isTrue);
      expect(ImageMushafConfig.forType(MushafType.madinah), ImageMushafConfig.madinahColor);
      expect(MushafPageHelper.totalPagesFor(MushafType.madinah), equals(604));
      expect(
        MushafPageHelper.getPageForAyahKey("78:1", MushafType.madinah),
        equals(582),
      );
      expect(
        MushafPageHelper.convertPageBetweenTypes(
          123,
          from: MushafType.uthmani,
          to: MushafType.madinah,
        ),
        equals(123),
      );
      expect(
        MushafPageHelper.convertPageBetweenTypes(
          456,
          from: MushafType.madinah,
          to: MushafType.uthmani,
        ),
        equals(456),
      );
    });

    testWidgets(
      "MadinahMushafScreen opens at requested page preserving light colors",
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final tempDir = Directory.systemTemp.createTempSync("madinah_test_");
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final pagesDir = Directory(p.join(tempDir.path, "pages"))
          ..createSync(recursive: true);
        for (int pNum in [1, 2, 604]) {
          File(
            p.join(pagesDir.path, "${pNum.toString().padLeft(3, '0')}.webp"),
          ).writeAsBytesSync(_kSampleImageBytes);
        }
        File(p.join(tempDir.path, ".madinah_ready")).writeAsStringSync("ok");

        SharedPreferences.setMockInitialValues({});
        await ThemeFunctions.initThemeFunction();
        final themeCubit = ThemeCubit();
        final languageCubit = LanguageCubit(null);
        final madinahDs = _FakeMadinahDataSource()
          ..fakeBasePath = tempDir.path
          ..downloaded = true
          ..savedLastPage = 1;
        final madinahCubit = MadinahMushafCubit(dataSource: madinahDs);
        await madinahCubit.checkStatus(initialPage: 1);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themeCubit),
              BlocProvider.value(value: languageCubit),
              BlocProvider.value(value: madinahCubit),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale("en"),
              home: MadinahMushafScreen(initialPage: 1),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text("Juz 1 • Page 1/604"), findsOneWidget);
        expect(find.byType(ScrollablePositionedList), findsOneWidget);

        // In default light mode, colorFilter is null so original colors remain intact.
        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
        expect(scaffold.backgroundColor, equals(Colors.white));

        await madinahCubit.close();
        await languageCubit.close();
        await themeCubit.close();
      },
    );
  });
}
