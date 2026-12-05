import "dart:async";
import "dart:io";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/indopak_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/indopak_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_app_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_bottom_bar.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

class _FakeIndoPakDataSource extends IndoPakMushafDataSource {
  int savedLastPage = 1;
  bool fullyDownloaded = false;
  int cachedCount = 0;
  int prefetchCalls = 0;
  final List<int> prefetchedPages = [];
  Completer<void>? downloadGate;
  bool cancelled = false;

  @override
  Future<({bool isFullyDownloaded, int cachedPages})> getCacheStats() async => (
    isFullyDownloaded: fullyDownloaded,
    cachedPages: cachedCount,
  );

  @override
  Future<int> getLastReadPage() async => savedLastPage;

  @override
  Future<void> saveLastReadPage(int page) async {
    savedLastPage = page.clamp(1, IndopakMushafMetadata.totalPages);
  }

  @override
  void prefetchAdjacentPages(int page) {
    prefetchCalls++;
    prefetchedPages.add(page);
  }

  @override
  Future<File?> getCachedPageFile(int page) async => null;

  @override
  Future<File?> fetchAndCachePage(int page) async => null;

  @override
  Future<void> downloadFullOfflinePackage({
    required void Function(double progress, String status) onProgress,
  }) async {
    cancelled = false;
    onProgress(0.4, "Downloading Indo-Pak Mushaf...");
    if (downloadGate != null) {
      await downloadGate!.future;
      if (cancelled) {
        throw const IndoPakDownloadCancelledException();
      }
    }
    onProgress(0.85, "Extracting pages...");
    fullyDownloaded = true;
    cachedCount = IndopakMushafMetadata.totalPages;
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
    fullyDownloaded = false;
    cachedCount = 0;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group("IndopakMushafMetadata Tests", () {
    test("has valid 847 pages, 30 Juzs, and 114 monotonic Surah start pages", () {
      expect(IndopakMushafMetadata.totalPages, equals(847));
      expect(IndopakMushafMetadata.juzStartPages.length, equals(30));
      expect(IndopakMushafMetadata.surahStartPages.length, equals(114));

      for (int i = 0; i < IndopakMushafMetadata.juzStartPages.length; i++) {
        final p = IndopakMushafMetadata.juzStartPages[i];
        expect(p, greaterThanOrEqualTo(1));
        expect(p, lessThanOrEqualTo(847));
        if (i > 0) {
          expect(p, greaterThan(IndopakMushafMetadata.juzStartPages[i - 1]));
        }
      }

      for (int i = 0; i < IndopakMushafMetadata.surahStartPages.length; i++) {
        final p = IndopakMushafMetadata.surahStartPages[i];
        expect(p, greaterThanOrEqualTo(1));
        expect(p, lessThanOrEqualTo(847));
        if (i > 0) {
          expect(
            p,
            greaterThanOrEqualTo(IndopakMushafMetadata.surahStartPages[i - 1]),
          );
        }
      }

      // Exact verified landmark pages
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

      // Uthmani page 282 (Surah 17 Al-Isra start) -> Indo-Pak 392
      expect(
        MushafPageHelper.convertPageBetweenTypes(
          282,
          from: MushafType.uthmani,
          to: MushafType.indopak,
        ),
        equals(392),
      );
      // Indo-Pak page 818 (Surah 78 An-Naba start) -> Uthmani 582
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

      // Apply matrix to pure black (0, 0, 0)
      final blackOutR = (m[0] * 0 + m[4]).round();
      final blackOutG = (m[6] * 0 + m[9]).round();
      final blackOutB = (m[12] * 0 + m[14]).round();
      expect(blackOutR, equals(0xEA));
      expect(blackOutG, equals(0xE4));
      expect(blackOutB, equals(0xD7));

      // Apply matrix to pure white (255, 255, 255)
      final whiteOutR = (m[0] * 255 + m[4]).round();
      final whiteOutG = (m[6] * 255 + m[9]).round();
      final whiteOutB = (m[12] * 255 + m[14]).round();
      expect(whiteOutR, equals(0x12));
      expect(whiteOutG, equals(0x12));
      expect(whiteOutB, equals(0x12));
    });
  });

  group("IndoPakMushafCubit Tests", () {
    test("prepareForOpen loads saved page or clamps explicit initialPage", () async {
      final ds = _FakeIndoPakDataSource()..savedLastPage = 392;
      final cubit = IndoPakMushafCubit(dataSource: ds);

      await cubit.prepareForOpen();
      expect(cubit.state.currentPage, equals(392));
      expect(ds.prefetchedPages, contains(392));

      await cubit.prepareForOpen(initialPage: 999);
      expect(cubit.state.currentPage, equals(847));
      expect(ds.savedLastPage, equals(847));

      await cubit.setPage(0);
      expect(cubit.state.currentPage, equals(1));
      expect(ds.savedLastPage, equals(1));

      cubit.toggleUiVisibility();
      expect(cubit.state.isUiVisible, isFalse);

      await cubit.close();
    });

    test("offline download, cancellation, and delete update state cleanly", () async {
      final ds = _FakeIndoPakDataSource()..downloadGate = Completer<void>();
      final cubit = IndoPakMushafCubit(dataSource: ds);

      final dlFuture = cubit.downloadOfflinePackage();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.isDownloadingOffline, isTrue);

      cubit.cancelOfflineDownload();
      await dlFuture;
      expect(cubit.state.isDownloadingOffline, isFalse);
      expect(cubit.state.hasOfflineError, isFalse);
      expect(cubit.state.isFullyDownloaded, isFalse);

      ds.downloadGate = null;
      await cubit.downloadOfflinePackage();
      expect(cubit.state.isFullyDownloaded, isTrue);
      expect(cubit.state.cachedPageCount, equals(847));

      await cubit.deleteOfflineData();
      expect(cubit.state.isFullyDownloaded, isFalse);
      expect(cubit.state.cachedPageCount, equals(0));

      await cubit.close();
    });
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
                  onDownloadOfflinePressed: () {},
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
