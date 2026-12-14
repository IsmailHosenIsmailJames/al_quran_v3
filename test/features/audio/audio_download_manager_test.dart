import "dart:async";
import "dart:io";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/main.dart" as app_main;
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:al_quran_v3/src/core/services/platform_services.dart"
    as platform_services;
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_download_manager.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_storage_helper.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/data/resources/recitations.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_download_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/ayah_key_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/screens/audio_download_screen.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";
import "package:path/path.dart" as p;
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDir;
  late Directory audioTempDir;
  String? prevAppDataPath;
  String? prevPlatformServicePath;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeFunctions.initThemeFunction();
    hiveDir = await Directory.systemTemp.createTemp("audio_dl_hive_");
    audioTempDir = await Directory.systemTemp.createTemp("audio_dl_files_");
    prevAppDataPath = app_main.applicationDataPath;
    prevPlatformServicePath = platform_services.applicationDataPath;
    app_main.applicationDataPath = audioTempDir.path;
    platform_services.applicationDataPath = audioTempDir.path;

    Hive.init(hiveDir.path);
    if (!Hive.isBoxOpen("user")) {
      await Hive.openBox("user");
    }
    AudioDownloadManager.continuousProbeOverride = (_, _) async => true;
  });

  tearDownAll(() async {
    AudioDownloadManager.continuousProbeOverride = null;
    app_main.applicationDataPath = prevAppDataPath;
    platform_services.applicationDataPath = prevPlatformServicePath;
    await Hive.close();
    if (await hiveDir.exists()) {
      await hiveDir.delete(recursive: true);
    }
    if (await audioTempDir.exists()) {
      await audioTempDir.delete(recursive: true);
    }
  });

  group("Audio storage helpers", () {
    test("formatAudioStorageBytes formats B, KB, MB, and GB cleanly", () {
      expect(AudioPlayerManager.formatAudioStorageBytes(0), equals("0 B"));
      expect(AudioPlayerManager.formatAudioStorageBytes(-10), equals("0 B"));
      expect(AudioPlayerManager.formatAudioStorageBytes(512), equals("512 B"));
      expect(
        AudioPlayerManager.formatAudioStorageBytes(1536),
        equals("1.5 KB"),
      );
      expect(
        AudioPlayerManager.formatAudioStorageBytes(2 * 1024 * 1024),
        equals("2.0 MB"),
      );
      expect(
        AudioPlayerManager.formatAudioStorageBytes(
          (1.25 * 1024 * 1024 * 1024).round(),
        ),
        equals("1.25 GB"),
      );
    });

    test(
      "getSurahStorageStats counts non-empty mp3 files and deleteReciterDownloads removes all files",
      () async {
        final reciter = availableRecitations.first;
        const surah = SurahInfoModel(
          id: 1,
          revelationPlace: "makkah",
          revelationOrder: 5,
          pagesRange: "1-1",
          versesCount: 7,
        );

        final surahDir = AudioPlayerManager.getExpectedSurahDirectoryLocation(
          surahInfoModel: surah,
          reciterInfoModel: reciter,
        )!;
        await Directory(surahDir).create(recursive: true);
        await File(p.join(surahDir, "001.mp3")).writeAsBytes([1, 2, 3, 4]);
        await File(p.join(surahDir, "002.mp3")).writeAsBytes([5, 6, 7]);
        await File(p.join(surahDir, "003.mp3")).writeAsBytes([]); // empty
        await File(p.join(surahDir, "note.txt")).writeAsString("ignored");

        final stats = await AudioPlayerManager.getSurahStorageStats(
          reciter,
          surah,
          mode: AudioPlaybackMode.ayahByAyah,
        );
        expect(stats.downloadedFiles, equals(2));
        expect(stats.totalBytes, equals(7));

        await AudioPlayerManager.deleteReciterDownloads(
          reciter,
          mode: AudioPlaybackMode.ayahByAyah,
        );
        final afterStats = await AudioPlayerManager.getSurahStorageStats(
          reciter,
          surah,
          mode: AudioPlaybackMode.ayahByAyah,
        );
        expect(afterStats.downloadedFiles, equals(0));
        expect(afterStats.totalBytes, equals(0));
      },
    );
  });

  group("AudioDownloadScreen UI & scroll-to-surah", () {
    Widget buildScreen({
      SurahInfoModel? initSurah,
      required ReciterCubit reciterCubit,
    }) {
      return MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => LanguageCubit(null)),
          BlocProvider.value(value: reciterCubit),
          BlocProvider(create: (_) => AyahKeyCubit()),
          BlocProvider(create: (_) => AudioDownloadCubit()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale("en"),
          home: AudioDownloadScreen(initDownloadSurah: initSurah),
        ),
      );
    }

    testWidgets(
      "renders summary card (Downloaded Surahs, Used Storage, Download All, Delete All) at 360x780 without overflow",
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final reciterCubit = (await tester.runAsync(
          () async => ReciterCubit(),
        ))!;
        await tester.pumpWidget(buildScreen(reciterCubit: reciterCubit));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(tester.takeException(), isNull);
        expect(find.text("Downloaded Surahs"), findsOneWidget);
        expect(find.text("Used Storage"), findsOneWidget);
        expect(find.text("Download All"), findsOneWidget);
        expect(find.text("Delete All"), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump();
        await tester.runAsync(() => reciterCubit.close());
      },
    );

    testWidgets(
      "scrolls to an off-screen initDownloadSurah (Surah 50) without throwing",
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // Pre-populate Surah 50 as already downloaded so no network call is made.
        final reciter = continuousRecitations.first;
        const surah50 = SurahInfoModel(
          id: 50,
          revelationPlace: "makkah",
          revelationOrder: 34,
          pagesRange: "518-520",
          versesCount: 45,
        );
        final surah50M4a = AudioStorageHelper.getExpectedContinuousSurahFile(
          surahNumber: 50,
          reciter: reciter,
        )!;
        final reciterCubit = (await tester.runAsync(() async {
          await File(surah50M4a).parent.create(recursive: true);
          await File(surah50M4a).writeAsBytes([1, 2, 3, 4]);
          return ReciterCubit();
        }))!;
        await tester.pumpWidget(
          buildScreen(initSurah: surah50, reciterCubit: reciterCubit),
        );
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        for (int i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }

        expect(tester.takeException(), isNull);
        expect(find.text("surah050"), findsOneWidget);

        await tester.runAsync(
          () => AudioPlayerManager.deleteReciterDownloads(
            reciter,
            mode: AudioPlaybackMode.continuous,
          ),
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump();
        await tester.runAsync(() => reciterCubit.close());
      },
    );

    testWidgets(
      "scopes Surah spinner to matching reciterKey and displays active download banner",
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final fakeBg = _FakeAudioBgService()
          ..snapshot = const AudioDownloadSnapshot(
            status: "downloading",
            reciterKey: "Other Reciter|Murattal",
            reciterName: "Other Reciter",
            surahNumber: 1,
            surahName: "Al-Fatihah",
            progress: 0.5,
            downloadedAyahs: 3,
            totalAyahs: 7,
          );
        final cubit = AudioDownloadCubit(backgroundDownloadService: fakeBg);
        await cubit.syncFromBackground();
        final reciterCubit = (await tester.runAsync(
          () async => ReciterCubit(),
        ))!;

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => ThemeCubit()),
              BlocProvider(create: (_) => LanguageCubit(null)),
              BlocProvider.value(value: reciterCubit),
              BlocProvider(create: (_) => AyahKeyCubit()),
              BlocProvider.value(value: cubit),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale("en"),
              home: AudioDownloadScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        expect(find.text("Downloading Al-Fatihah"), findsOneWidget);
        expect(find.text("Other Reciter • 3/7 (50%)"), findsOneWidget);
        // Only the active-download banner shows a cancel button; Surah 1 stays downloadable for the active reciter.
        expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump();
        await tester.runAsync(() => reciterCubit.close());
        await cubit.close();
        fakeBg.dispose();
      },
    );
  });

  group("AudioDownloadCubit background sync", () {
    test("tracks reciter, ayah counts, bulk progress, and completionTick", () async {
      final fakeBg = _FakeAudioBgService();
      final cubit = AudioDownloadCubit(backgroundDownloadService: fakeBg);

      fakeBg.controller.add(
        const AudioDownloadSnapshot(
          status: "downloading",
          reciterKey: "Alafasy|Murattal",
          reciterName: "Mishari Rashid Alafasy",
          surahNumber: 2,
          surahName: "Al-Baqarah",
          progress: 0.25,
          downloadedAyahs: 71,
          totalAyahs: 286,
          isBulk: true,
          bulkCompletedSurahs: 1,
          bulkTotalSurahs: 114,
          lastCompletedSurahId: 1,
          completionTick: 1,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.isDownloading, isTrue);
      expect(cubit.state.reciterKey, equals("Alafasy|Murattal"));
      expect(cubit.state.surahNumber, equals(2));
      expect(cubit.state.downloadedAyahs, equals(71));
      expect(cubit.state.isBulkDownloading, isTrue);
      expect(cubit.state.bulkCompletedSurahs, equals(1));
      expect(cubit.state.completionTick, equals(1));

      fakeBg.controller.add(
        const AudioDownloadSnapshot(
          status: "completed",
          lastCompletedSurahId: 114,
          completionTick: 2,
          bulkCompletedSurahs: 114,
          bulkTotalSurahs: 114,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.isDownloading, isFalse);
      expect(cubit.state.isBulkDownloading, isFalse);
      expect(cubit.state.lastCompletedSurahId, equals(114));
      expect(cubit.state.completionTick, equals(2));

      await cubit.close();
      fakeBg.dispose();
    });
  });
}

class _FakeAudioBgService extends BackgroundDownloadService {
  final StreamController<AudioDownloadSnapshot> controller =
      StreamController<AudioDownloadSnapshot>.broadcast();
  AudioDownloadSnapshot snapshot = const AudioDownloadSnapshot();

  @override
  bool get isNativeAndroidSupported => true;

  @override
  bool get isIosLocalNotificationSupported => false;

  @override
  Stream<AudioDownloadSnapshot> get audioEvents => controller.stream;

  @override
  Future<DownloadSnapshot> getSnapshot() async =>
      DownloadSnapshot(audio: snapshot);

  @override
  void dispose() {
    controller.close();
  }
}
