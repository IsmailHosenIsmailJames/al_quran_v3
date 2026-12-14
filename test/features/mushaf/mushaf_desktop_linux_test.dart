import "dart:io";

import "package:archive/archive_io.dart";
import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/hafizi_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/indopak_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/madinah_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/data/services/mushaf_linux_font_service.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/repositories/i_mushaf_repository.dart";
import "package:al_quran_v3/src/features/mushaf/domain/usecases/mushaf_usecases.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/indopak_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/hafizi_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/madinah_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/mushaf_download_view.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_app_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_bottom_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_native_page_view.dart";
import "package:flutter/gestures.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:path/path.dart" as p;
import "package:shared_preferences/shared_preferences.dart";

class _FakeIndoPakDataSource extends IndoPakMushafDataSource {
  @override
  Future<String> getBasePath() async => "/tmp/fake_indopak";

  @override
  Future<bool> isMushafDownloaded() async => false;

  @override
  Future<int> getLastReadPage() async => 1;

  @override
  Future<void> saveLastReadPage(int page) async {}
}

class _FakeHafiziDataSource extends HafiziMushafDataSource {
  @override
  Future<String> getBasePath() async => "/tmp/fake_hafizi";

  @override
  Future<bool> isMushafDownloaded() async => false;

  @override
  Future<int> getLastReadPage() async => 1;

  @override
  Future<void> saveLastReadPage(int page) async {}
}

class _FakeMadinahDataSource extends MadinahMushafDataSource {
  @override
  Future<String> getBasePath() async => "/tmp/fake_madinah";

  @override
  Future<bool> isMushafDownloaded() async => false;

  @override
  Future<int> getLastReadPage() async => 1;

  @override
  Future<void> saveLastReadPage(int page) async {}
}

class _FakeUthmaniRepository implements IMushafRepository {
  @override
  Future<bool> isMushafDownloaded() async => true;

  @override
  Future<void> downloadAndExtractMushaf({
    required Function(double progress, String status) onProgress,
  }) async {}

  @override
  void cancelDownload() {}

  @override
  Future<void> deleteMushafData() async {}

  @override
  Future<int> getLastReadPage() async => 1;

  @override
  Future<void> saveLastReadPage(int page) async {}

  @override
  Future<String> getMushafBasePath() async => "/tmp/fake_uthmani";
}

MushafCubit _makeUthmaniCubit() {
  final repo = _FakeUthmaniRepository();
  return MushafCubit(
    checkDownloadedUseCase: CheckMushafDownloadedUseCase(repo),
    downloadUseCase: DownloadMushafUseCase(repo),
    deleteUseCase: DeleteMushafUseCase(repo),
    getLastPageUseCase: GetMushafLastPageUseCase(repo),
    saveLastPageUseCase: SaveMushafLastPageUseCase(repo),
    getBasePathUseCase: GetMushafBasePathUseCase(repo),
  );
}

Widget _wrapApp({
  required Widget child,
  required MushafCubit uthmaniCubit,
  required IndoPakMushafCubit indoPakCubit,
  HafiziMushafCubit? hafiziCubit,
  MadinahMushafCubit? madinahCubit,
}) {
  return MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => ThemeCubit()),
      BlocProvider(create: (_) => LanguageCubit(null)),
      BlocProvider.value(value: uthmaniCubit),
      BlocProvider.value(value: indoPakCubit),
      if (hafiziCubit != null) BlocProvider.value(value: hafiziCubit),
      if (madinahCubit != null) BlocProvider.value(value: madinahCubit),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale("en"),
      home: child,
    ),
  );
}

Future<String> _createTempTtfMushafFixture() async {
  final dir = await Directory.systemTemp.createTemp("mushaf_native_test_");
  final fontsDir = Directory(p.join(dir.path, "fonts"));
  final fontsTtfDir = Directory(p.join(dir.path, "fonts_ttf"));
  await fontsDir.create(recursive: true);
  await fontsTtfDir.create(recursive: true);

  // Copy real bundled Arabic TTF so FontLoader loads valid SFNT bytes.
  final ttfAsset = File("assets/fonts/Quran/QPC Hafs font.ttf");
  final bytes = await ttfAsset.readAsBytes();
  await File(p.join(fontsTtfDir.path, "bismillah.ttf")).writeAsBytes(bytes);
  await File(
    p.join(fontsTtfDir.path, "NeoHeader_COLOR-Regular.ttf"),
  ).writeAsBytes(bytes);
  await File(p.join(fontsTtfDir.path, "p1.ttf")).writeAsBytes(bytes);
  await File(p.join(fontsTtfDir.path, "p2.ttf")).writeAsBytes(bytes);
  return dir.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeFunctions.initThemeFunction();
  });

  group("Desktop & Responsive Mushaf UI Tests", () {
    testWidgets(
      "MushafDownloadView lays out all 4 cards in 2x2 grid on desktop (1280x800)",
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final uthmaniCubit = _makeUthmaniCubit();
        final indoPakCubit = IndoPakMushafCubit(
          dataSource: _FakeIndoPakDataSource(),
        );
        final hafiziCubit = HafiziMushafCubit(
          dataSource: _FakeHafiziDataSource(),
        );
        final madinahCubit = MadinahMushafCubit(
          dataSource: _FakeMadinahDataSource(),
        );
        await tester.pumpWidget(
          _wrapApp(
            uthmaniCubit: uthmaniCubit,
            indoPakCubit: indoPakCubit,
            hafiziCubit: hafiziCubit,
            madinahCubit: madinahCubit,
            child: const MushafDownloadView(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final uthmaniPos = tester.getTopLeft(find.text("Madani Mushaf Layout"));
        final madinahPos = tester.getTopLeft(find.text("Madinah Mushaf"));
        final indoPakPos = tester.getTopLeft(find.text("Indopak 13 Line"));
        final hafiziPos = tester.getTopLeft(find.text("Indopak 15 Line"));

        // 2x2 grid at 1280px: Uthmani & Madinah on row 1, Indopak 13 & 15 on row 2
        expect((uthmaniPos.dy - madinahPos.dy).abs(), lessThan(20));
        expect(madinahPos.dx, greaterThan(uthmaniPos.dx + 250));
        expect((indoPakPos.dy - hafiziPos.dy).abs(), lessThan(20));
        expect(hafiziPos.dx, greaterThan(indoPakPos.dx + 250));
        expect(indoPakPos.dy, greaterThan(uthmaniPos.dy + 150));
        expect(tester.takeException(), isNull);

        await uthmaniCubit.close();
        await indoPakCubit.close();
        await hafiziCubit.close();
        await madinahCubit.close();
      },
    );

    testWidgets(
      "MushafDownloadView stacks cards vertically on mobile (390x844)",
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final uthmaniCubit = _makeUthmaniCubit();
        final indoPakCubit = IndoPakMushafCubit(
          dataSource: _FakeIndoPakDataSource(),
        );
        await tester.pumpWidget(
          _wrapApp(
            uthmaniCubit: uthmaniCubit,
            indoPakCubit: indoPakCubit,
            child: const MushafDownloadView(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final uthmaniPos = tester.getTopLeft(find.text("Madani Mushaf Layout"));
        final indoPakPos = tester.getTopLeft(find.text("Indopak 13 Line"));

        expect(indoPakPos.dy, greaterThan(uthmaniPos.dy + 150));
        expect((indoPakPos.dx - uthmaniPos.dx).abs(), lessThan(20));
        expect(tester.takeException(), isNull);

        await uthmaniCubit.close();
        await indoPakCubit.close();
      },
    );

    testWidgets(
      "MushafAppBar & MushafBottomBar show constrained desktop controls without overflow",
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        int zoomInCalls = 0;
        int zoomOutCalls = 0;
        int zoomResetCalls = 0;
        int spreadToggleCalls = 0;

        final uthmaniCubit = _makeUthmaniCubit();
        final indoPakCubit = IndoPakMushafCubit(
          dataSource: _FakeIndoPakDataSource(),
        );
        await tester.pumpWidget(
          _wrapApp(
            uthmaniCubit: uthmaniCubit,
            indoPakCubit: indoPakCubit,
            child: Scaffold(
              body: Column(
                children: [
                  MushafAppBar(
                    currentPage: 1,
                    isUiVisible: true,
                    onJumpPressed: () {},
                    onDeletePressed: () {},
                    onToggleFullscreen: () {},
                    mushafType: MushafType.uthmani,
                    isDualPageSpread: true,
                    onToggleDualPageSpread: () => spreadToggleCalls++,
                    zoomScale: 1.2,
                    onZoomIn: () => zoomInCalls++,
                    onZoomOut: () => zoomOutCalls++,
                    onZoomReset: () => zoomResetCalls++,
                  ),
                  const Spacer(),
                  MushafBottomBar(
                    currentPage: 1,
                    totalPages: IndopakMushafMetadata.totalPages,
                    isUiVisible: true,
                    onPageChanged: (_) {},
                    onNextPage: () {},
                    onPrevPage: () {},
                    onJumpPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text("120%"), findsOneWidget);
        await tester.tap(find.text("120%"));
        await tester.tap(find.byTooltip("Zoom In (+)"));
        await tester.tap(find.byTooltip("Zoom Out (-)"));
        await tester.tap(find.byTooltip("Single Page View"));

        expect(zoomResetCalls, equals(1));
        expect(zoomInCalls, equals(1));
        expect(zoomOutCalls, equals(1));
        expect(spreadToggleCalls, equals(1));

        final bottomRowSize = tester.getSize(
          find
              .descendant(
                of: find.byType(MushafBottomBar),
                matching: find.byType(Row),
              )
              .first,
        );
        expect(bottomRowSize.width, lessThanOrEqualTo(760));
        expect(find.byType(Slider), findsNothing);
        expect(tester.takeException(), isNull);

        await uthmaniCubit.close();
        await indoPakCubit.close();
      },
    );

    testWidgets(
      "MushafNativePageView renders 2-page RTL spread and dispatches tap & secondary-tap word callbacks",
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        late String tempDir;
        await tester.runAsync(() async {
          tempDir = await _createTempTtfMushafFixture();
          final baseLoaded = await MushafLinuxFontService.ensureBaseFontsLoaded(
            tempDir,
          );
          final p1Font = await MushafLinuxFontService.ensurePageFontLoaded(
            tempDir,
            1,
          );
          final p2Font = await MushafLinuxFontService.ensurePageFontLoaded(
            tempDir,
            2,
          );
          expect(baseLoaded, isTrue);
          expect(p1Font, isNotNull);
          expect(p2Font, isNotNull);
        });
        addTearDown(() async {
          await tester.runAsync(() async {
            final d = Directory(tempDir);
            if (await d.exists()) await d.delete(recursive: true);
          });
        });

        final pagesData = <Map<String, dynamic>>[
          {
            "page_number": 1,
            "lines": [
              {
                "line_number": 1,
                "line_type": "surah_name",
                "is_centered": true,
                "surah_number": 1,
                "content": "Surah Name 1",
              },
              {
                "line_number": 2,
                "line_type": "ayah",
                "is_centered": true,
                "first_word_id": 1,
                "content": "بِسْمِ اللَّهِ",
              },
            ],
          },
          {
            "page_number": 2,
            "lines": [
              {
                "line_number": 1,
                "line_type": "surah_name",
                "is_centered": true,
                "surah_number": 2,
                "content": "Surah Name 2",
              },
              {
                "line_number": 2,
                "line_type": "basmallah",
                "is_centered": true,
                "content": "Basmallah",
              },
              {
                "line_number": 3,
                "line_type": "ayah",
                "is_centered": false,
                "first_word_id": 37,
                "content": "الم ذَٰلِكَ",
              },
            ],
          },
        ];

        final List<(int, int, int)> tapped = [];
        final List<(int, int, int)> longPressed = [];
        final uthmaniCubit = _makeUthmaniCubit();
        final indoPakCubit = IndoPakMushafCubit(
          dataSource: _FakeIndoPakDataSource(),
        );

        await tester.pumpWidget(
          _wrapApp(
            uthmaniCubit: uthmaniCubit,
            indoPakCubit: indoPakCubit,
            child: Scaffold(
              body: MushafNativePageView(
                baseDirPath: tempDir,
                pagesData: pagesData,
                surahNames: const ["الفاتحة", "البقرة"],
                openingSurahs: const [1, 2],
                currentPage: 1,
                themeMode: "paper",
                isDualPageSpread: true,
                onWordTap: (s, w, p) => tapped.add((s, w, p)),
                onWordLongPress: (s, w, p) => longPressed.add((s, w, p)),
                onToggleUi: () {},
                onNextPage: () {},
                onPrevPage: () {},
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        // Both page 1 and page 2 words are visible in 2-page desktop spread
        expect(find.text("بِسْمِ"), findsOneWidget);
        expect(find.text("ذَٰلِكَ"), findsOneWidget);

        // Tap word on page 1 -> wordId 1
        await tester.tap(find.text("بِسْمِ"));
        expect(tapped, equals([(1, 1, 1)]));

        // Right-click word on page 2 -> surah 2, wordId 38, page 2
        final rightClickPos = tester.getCenter(find.text("ذَٰلِكَ"));
        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryMouseButton,
        );
        await gesture.addPointer(location: rightClickPos);
        await gesture.down(rightClickPos);
        await gesture.up();
        await tester.pump();
        expect(longPressed, equals([(2, 38, 2)]));
        expect(tester.takeException(), isNull);

        // Verify dark mode wraps each page column in ColorFiltered so CPAL black
        // glyphs invert cleanly on dark paper.
        await tester.pumpWidget(
          _wrapApp(
            uthmaniCubit: uthmaniCubit,
            indoPakCubit: indoPakCubit,
            child: Scaffold(
              body: MushafNativePageView(
                baseDirPath: tempDir,
                pagesData: pagesData,
                surahNames: const ["الفاتحة", "البقرة"],
                openingSurahs: const [1, 2],
                currentPage: 1,
                themeMode: "dark",
                isDualPageSpread: true,
                onWordTap: (_, _, _) {},
                onWordLongPress: (_, _, _) {},
                onToggleUi: () {},
                onNextPage: () {},
                onPrevPage: () {},
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(ColorFiltered), findsNWidgets(2));
        expect(tester.takeException(), isNull);

        await uthmaniCubit.close();
        await indoPakCubit.close();
      },
    );

    testWidgets(
      "MushafNativePageView supports vertical continuous scroll and visible page tracking",
      (tester) async {
        tester.view.physicalSize = const Size(500, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        late String tempDir;
        await tester.runAsync(() async {
          tempDir = await _createTempTtfMushafFixture();
          await MushafLinuxFontService.ensureBaseFontsLoaded(tempDir);
          await MushafLinuxFontService.ensurePageFontLoaded(tempDir, 1);
          await MushafLinuxFontService.ensurePageFontLoaded(tempDir, 2);
        });

        final pagesData = [
          {
            "lines": [
              {
                "line_type": "ayah",
                "is_centered": false,
                "first_word_id": 1,
                "content": "بِسْمِ اللَّهِ",
              },
            ],
          },
          {
            "lines": [
              {
                "line_type": "ayah",
                "is_centered": false,
                "first_word_id": 37,
                "content": "الم ذَٰلِكَ",
              },
            ],
          },
        ];

        final visibleChanges = <int>[];
        final uthmaniCubit = _makeUthmaniCubit();
        final indoPakCubit = IndoPakMushafCubit(
          dataSource: _FakeIndoPakDataSource(),
        );

        await tester.pumpWidget(
          _wrapApp(
            uthmaniCubit: uthmaniCubit,
            indoPakCubit: indoPakCubit,
            child: Scaffold(
              body: MushafNativePageView(
                baseDirPath: tempDir,
                pagesData: pagesData,
                surahNames: const ["الفاتحة", "البقرة"],
                openingSurahs: const [1, 2],
                currentPage: 1,
                themeMode: "paper",
                isVertical: true,
                onVisiblePageChanged: visibleChanges.add,
                onWordTap: (_, _, _) {},
                onWordLongPress: (_, _, _) {},
                onToggleUi: () {},
                onNextPage: () {},
                onPrevPage: () {},
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        // Page 1 is at top, Page 2 is stacked vertically below Page 1
        final p1Pos = tester.getTopLeft(find.text("بِسْمِ"));
        final p2Pos = tester.getTopLeft(find.text("ذَٰلِكَ"));
        expect(p2Pos.dy, greaterThan(p1Pos.dy + 300));
        expect(tester.takeException(), isNull);

        await uthmaniCubit.close();
        await indoPakCubit.close();
      },
    );

    test(
      "IndoPakMushafDataSource isolate extraction runs cleanly when active future exists",
      () async {
        // Verify ZipFileEncoder -> Isolate extraction doesn't throw SendPort error
        final tempDir = await Directory.systemTemp.createTemp(
          "indopak_zip_test_",
        );
        addTearDown(() async {
          if (await tempDir.exists()) await tempDir.delete(recursive: true);
        });

        final srcDir = Directory(p.join(tempDir.path, "src"));
        await Directory(p.join(srcDir.path, "pages")).create(recursive: true);
        await File(
          p.join(srcDir.path, "pages", "001.webp"),
        ).writeAsBytes([1, 2, 3]);
        await File(
          p.join(srcDir.path, "pages", "847.webp"),
        ).writeAsBytes([4, 5, 6]);

        final zipPath = p.join(tempDir.path, "test.zip");
        final encoder = ZipFileEncoder();
        encoder.create(zipPath);
        await encoder.addDirectory(srcDir, includeDirName: false);
        await encoder.close();

        final outDir = p.join(tempDir.path, "out");
        await Directory(outDir).create(recursive: true);

        // Run extraction while _activeOfflineDownload Future and onProgress
        // closure are active, verifying no SendPort unsendable Future error.
        final ds = IndoPakMushafDataSource();
        final updates = <double>[];
        await ds.extractPackageWithActiveFutureForTest(
          zipFilePath: zipPath,
          baseDirPath: outDir,
          onProgress: (p, _) => updates.add(p),
        );
        expect(ds.isDownloadingOffline, isFalse);
        expect(updates, equals([0.80, 1.0]));
        expect(File(p.join(outDir, "pages", "001.webp")).existsSync(), isTrue);
        expect(File(p.join(outDir, "pages", "847.webp")).existsSync(), isTrue);
        expect(
          File(
            p.join(outDir, IndoPakMushafDataSource.readyMarkerFile),
          ).existsSync(),
          isTrue,
        );
      },
    );
  });
}
