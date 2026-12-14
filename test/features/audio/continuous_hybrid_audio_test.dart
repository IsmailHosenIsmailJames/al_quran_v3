import "dart:convert";
import "dart:io";
import "dart:typed_data";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/main.dart" as app_main;
import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:al_quran_v3/src/core/services/platform_services.dart"
    as platform_services;
import "package:al_quran_v3/src/core/utils/encode_decode.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_download_manager.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_storage_helper.dart";
import "package:al_quran_v3/src/features/audio/data/player/playback_resume_store.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/data/resources/recitations.dart";
import "package:al_quran_v3/src/features/audio/domain/services/audio_export_service.dart";
import "package:al_quran_v3/src/features/audio/domain/utils/segment_highlight_helper.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_download_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/segmented_resources_manager.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:path/path.dart" as p;

class _TestReciterCubit extends ReciterCubit {
  final bool segmentsReadyResult;
  _TestReciterCubit({required this.segmentsReadyResult});

  @override
  Future<bool> ensureActiveSegmentsReady() async => segmentsReadyResult;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDir;
  late Directory audioTempDir;
  String? prevAppDataPath;
  String? prevPlatformPath;

  setUpAll(() async {
    hiveDir = await Directory.systemTemp.createTemp("continuous_audio_hive_");
    audioTempDir = await Directory.systemTemp.createTemp(
      "continuous_audio_files_",
    );
    prevAppDataPath = app_main.applicationDataPath;
    prevPlatformPath = platform_services.applicationDataPath;
    app_main.applicationDataPath = audioTempDir.path;
    platform_services.applicationDataPath = audioTempDir.path;

    Hive.init(hiveDir.path);
    await Hive.openBox("user");
  });

  tearDownAll(() async {
    app_main.applicationDataPath = prevAppDataPath;
    platform_services.applicationDataPath = prevPlatformPath;
    await Hive.close();
    if (await hiveDir.exists()) {
      await hiveDir.delete(recursive: true);
    }
    if (await audioTempDir.exists()) {
      await audioTempDir.delete(recursive: true);
    }
  });

  group("ContinuousAudioConfig & Catalog", () {
    test("exposes all 6 R2 continuous reciters matching manifest slugs", () {
      expect(continuousRecitations.length, equals(6));
      final slugs = continuousRecitations
          .map((r) => r.continuousSlug)
          .whereType<String>()
          .toList();
      expect(
        slugs.toSet(),
        equals(ContinuousAudioConfig.hostedReciterSlugs.toSet()),
      );
      for (final reciter in continuousRecitations) {
        expect(reciter.supportsContinuous, isTrue);
        expect(
          reciter.hasWordSegmentsForMode(AudioPlaybackMode.continuous),
          isTrue,
        );
        expect(
          reciter.activeSegmentsUrl(AudioPlaybackMode.continuous),
          endsWith("/surah_segments.json.txt"),
        );
      }
    });

    test("generates unique Hive box names for all 6 surah_segments URLs", () {
      final boxNames = continuousRecitations
          .map(
            (r) => SegmentedResourcesManager.praseStringToBoxName(
              r.surahSegmentsUrl!,
            ),
          )
          .toSet();
      expect(boxNames.length, equals(6));
      for (final name in boxNames) {
        expect(name, startsWith("surah_seg_"));
      }
      // Legacy box name stays intact
      expect(
        SegmentedResourcesManager.praseStringToBoxName(
          "audio/audio_with_segments_compressed/ayah-recitation-mishari-rashid-al-afasy-murattal-hafs-953.json.txt",
        ),
        equals(
          "ayah_recitation_mishari_rashid_al_afasy_murattal_hafs_953_json_txt",
        ),
      );
    });
  });

  group("SegmentedResourcesManager surah timing lookup", () {
    test(
      "imports bzip2 surah segments and resolves preamble, ayahs, and word start ms",
      () async {
        final payload = {
          "1:1": {
            "surah_number": 1,
            "ayah_number": 1,
            "start_ms": 6365,
            "end_ms": 12130,
            "duration": 5765,
            "segments": [
              [1, 6365, 6980],
              [2, 6980, 7660],
              [3, 7660, 8740],
              [4, 8740, 12130],
            ],
          },
          "1:2": {
            "surah_number": 1,
            "ayah_number": 2,
            "start_ms": 12375,
            "end_ms": 17605,
            "duration": 5230,
            "segments": [
              [1, 12375, 13220],
              [2, 13220, 14200],
            ],
          },
        };
        final compressed = encodeToBZip2(jsonEncode(payload));
        const testUrl =
            "https://example.com/recitation/timestamps/test_reciter/surah_segments.json.txt";

        final ok = await SegmentedResourcesManager.importResourcesFromText(
          url: testUrl,
          compressedText: compressed,
        );
        expect(ok, isTrue);

        // Preamble before 1:1
        final pre = SegmentedResourcesManager.resolvePositionInSurah(1, 3000);
        expect(pre.inPreamble, isTrue);
        expect(pre.ayahKey, equals("1:1"));

        // Inside 1:1
        final inside1 = SegmentedResourcesManager.resolvePositionInSurah(
          1,
          7100,
        );
        expect(inside1.inPreamble, isFalse);
        expect(inside1.ayahKey, equals("1:1"));

        // Breath pause between 1:1 (12130) and 1:2 (12375) stays on 1:1
        final pause = SegmentedResourcesManager.resolvePositionInSurah(
          1,
          12250,
        );
        expect(pause.ayahKey, equals("1:1"));

        // Inside 1:2
        final inside2 = SegmentedResourcesManager.resolvePositionInSurah(
          1,
          13500,
        );
        expect(inside2.ayahKey, equals("1:2"));

        // Word start lookup for tap-to-seek
        expect(
          SegmentedResourcesManager.getWordStartMs("1:2:2"),
          equals(13220),
        );

        // Word highlight helper with surah-absolute segments & offset
        final segs = SegmentedResourcesManager.getAyahSegments(
          "1:2",
        )?.cast<List>();
        final activeWord = findActiveWordKeyForSegments(
          currentAyahKey: "1:2",
          segments: segs,
          position: const Duration(milliseconds: 13500),
        );
        expect(activeWord, equals("1:2:2"));

        // With clip offset (e.g. ClippingAudioSource starting at 12375ms)
        final clippedWord = findActiveWordKeyForSegments(
          currentAyahKey: "1:2",
          segments: segs,
          position: const Duration(milliseconds: 1125 + 12375),
        );
        expect(clippedWord, equals("1:2:2"));
      },
    );
  });

  group("AudioStorageHelper Continuous Mode", () {
    test("tracks single .m4a surah files separately from legacy .mp3", () async {
      final reciter = continuousRecitations.first;
      const surah = SurahInfoModel(
        id: 1,
        revelationPlace: "makkah",
        revelationOrder: 5,
        pagesRange: "1-1",
        versesCount: 7,
      );

      final m4aPath = AudioStorageHelper.getExpectedContinuousSurahFile(
        surahNumber: 1,
        reciter: reciter,
      )!;
      await File(m4aPath).parent.create(recursive: true);
      await File(m4aPath).writeAsBytes(List.filled(2048, 7));

      final stats = await AudioStorageHelper.getSurahStorageStats(
        reciter,
        surah,
        mode: AudioPlaybackMode.continuous,
      );
      expect(stats.downloadedFiles, equals(1));
      expect(stats.totalBytes, equals(2048));
      expect(
        AudioStorageHelper.isSurahComplete(
          surah: surah,
          downloadedFiles: stats.downloadedFiles,
          reciter: reciter,
          mode: AudioPlaybackMode.continuous,
        ),
        isTrue,
      );

      // Legacy .mp3 directory should remain unaffected
      final legacyStats = await AudioStorageHelper.getSurahStorageStats(
        reciter,
        surah,
        mode: AudioPlaybackMode.ayahByAyah,
      );
      expect(legacyStats.downloadedFiles, equals(0));

      await AudioStorageHelper.deleteSurahDownloads(
        reciter,
        surah,
        mode: AudioPlaybackMode.continuous,
      );
      final after = await AudioStorageHelper.getSurahStorageStats(
        reciter,
        surah,
        mode: AudioPlaybackMode.continuous,
      );
      expect(after.downloadedFiles, equals(0));
      expect(p.basename(m4aPath), equals("001.m4a"));
    });
  });

  group("PlaybackResumeStore & Hybrid Reciter Migration", () {
    test("persists and loads exact playback resume snapshot", () {
      PlaybackResumeStore.clear();
      expect(PlaybackResumeStore.load(), isNull);

      PlaybackResumeStore.saveThrottled(
        mode: AudioPlaybackMode.continuous,
        reciterKey: "continuous|mishari_rashid_alafasy_murattal",
        reciterName: "Mishari Rashid Alafasy",
        surahNumber: 2,
        ayahKey: "2:255",
        positionMs: 1234567,
        force: true,
      );

      final loaded = PlaybackResumeStore.load();
      expect(loaded, isNotNull);
      expect(loaded!.surahNumber, equals(2));
      expect(loaded.ayahKey, equals("2:255"));
      expect(loaded.positionMs, equals(1234567));
      expect(loaded.mode, equals(AudioPlaybackMode.continuous));
    });

    test(
      "migrates legacy reciter on first launch and switches modes cleanly",
      () async {
        final userBox = Hive.box("user");
        await userBox.clear();

        // Simulate an existing user who previously selected non-continuous reciter
        final legacyReciter = availableRecitations.firstWhere(
          (r) => !r.supportsContinuous,
        );
        await userBox.put(
          ReciterCubit.selectedReciterHiveKey,
          legacyReciter.toMap(),
        );

        final cubit = ReciterCubit();
        // Defaulted to continuous mode with a continuous reciter
        expect(
          ReciterCubit.currentPlaybackMode,
          equals(AudioPlaybackMode.continuous),
        );
        expect(cubit.state.supportsContinuous, isTrue);

        // Switching back to Ayah-by-Ayah restores their saved legacy reciter
        await cubit.switchPlaybackMode(AudioPlaybackMode.ayahByAyah);
        expect(
          ReciterCubit.currentPlaybackMode,
          equals(AudioPlaybackMode.ayahByAyah),
        );
        expect(cubit.state.link, equals(legacyReciter.link));

        // Switching back to Continuous restores the continuous reciter
        await cubit.switchPlaybackMode(AudioPlaybackMode.continuous);
        expect(
          ReciterCubit.currentPlaybackMode,
          equals(AudioPlaybackMode.continuous),
        );
        expect(cubit.state.supportsContinuous, isTrue);

        await cubit.close();
      },
    );
  });

  group("Offline Cache Fallback & No-Cache Dialog", () {
    tearDown(() async {
      AudioStorageHelper.internetConnectivityOverride = null;
      await SegmentedResourcesManager.clearActiveBox();
    });

    Future<BuildContext> mountTestContext(
      WidgetTester tester, {
      required _TestReciterCubit cubit,
    }) async {
      late BuildContext capturedContext;
      await tester.pumpWidget(
        BlocProvider<ReciterCubit>.value(
          value: cubit,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (ctx) {
                  capturedContext = ctx;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
      return capturedContext;
    }

    testWidgets(
      "falls back to saved legacy cached .mp3 when offline and timestamps unavailable",
      (tester) async {
        final legacyReciter = availableRecitations.firstWhere(
          (r) => !r.supportsContinuous,
        );
        final continuousReciter = continuousRecitations.first;
        late ReciterInfoModel resolvedReciter;
        late bool shouldAbort;
        late bool useContinuous;

        await tester.runAsync(() async {
          final userBox = Hive.box("user");
          await userBox.clear();
          await userBox.put(
            ReciterCubit.selectedAyahReciterKey,
            legacyReciter.toMap(),
          );
          await userBox.put(ReciterCubit.continuousMigrationDoneKey, true);

          const surah = SurahInfoModel(
            id: 1,
            revelationPlace: "makkah",
            revelationOrder: 5,
            pagesRange: "1-1",
            versesCount: 7,
          );
          final mp3Path = AudioStorageHelper.getExpectedAudioFileLocation(
            surahInfoModel: surah,
            ayahNumber: 1,
            reciterInfoModel: legacyReciter,
          )!;
          await File(mp3Path).parent.create(recursive: true);
          await File(mp3Path).writeAsBytes(List.filled(512, 1));
        });

        AudioStorageHelper.internetConnectivityOverride = () async => false;
        final cubit = (await tester.runAsync(
          () async => _TestReciterCubit(segmentsReadyResult: false),
        ))!;
        final ctx = await mountTestContext(tester, cubit: cubit);

        await tester.runAsync(() async {
          final strategy = await AudioPlayerManager.resolvePlaybackStrategy(
            ctx,
            requestedReciter: continuousReciter,
            targetAyahKey: "1:1",
            wantsContinuous: true,
            requestId: AudioPlayerManager.currentPlaybackRequestId,
          );
          shouldAbort = strategy.shouldAbort;
          useContinuous = strategy.useContinuous;
          resolvedReciter = strategy.reciter;
        });

        expect(shouldAbort, isFalse);
        expect(useContinuous, isFalse);
        expect(resolvedReciter.link, equals(legacyReciter.link));
        expect(find.byKey(const Key("offline_no_cache_dialog")), findsNothing);

        await tester.runAsync(() async {
          final reciterDir =
              AudioStorageHelper.getExpectedReciterDirectoryLocation(
                reciterInfoModel: legacyReciter,
              );
          if (reciterDir != null && await Directory(reciterDir).exists()) {
            await Directory(reciterDir).delete(recursive: true);
          }
          await cubit.close();
        });
      },
    );

    testWidgets(
      "shows offline popup dialog when offline and no cached audio exists",
      (tester) async {
        await tester.runAsync(() async {
          await Hive.box("user").clear();
        });

        final continuousReciter = continuousRecitations.first;
        AudioStorageHelper.internetConnectivityOverride = () async => false;
        final cubit = (await tester.runAsync(
          () async => _TestReciterCubit(segmentsReadyResult: false),
        ))!;
        final ctx = await mountTestContext(tester, cubit: cubit);

        ({
          bool shouldAbort,
          bool useContinuous,
          ReciterInfoModel reciter,
          String? infoMessage,
        })?
        strategy;
        bool finished = false;
        AudioPlayerManager.resolvePlaybackStrategy(
          ctx,
          requestedReciter: continuousReciter,
          targetAyahKey: "114:1",
          wantsContinuous: true,
          requestId: AudioPlayerManager.currentPlaybackRequestId,
        ).then((val) {
          strategy = val;
          finished = true;
        });

        for (int i = 0;
            i < 20 &&
                find.byKey(const Key("offline_no_cache_dialog")).evaluate().isEmpty;
            i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump();
        }
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key("offline_no_cache_dialog")),
          findsOneWidget,
        );
        expect(find.text("Internet Connection Required"), findsOneWidget);

        await tester.tap(find.text("Cancel"));
        await tester.pumpAndSettle();
        for (int i = 0; i < 10 && !finished; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }

        expect(finished, isTrue);
        expect(strategy, isNotNull);
        expect(strategy!.shouldAbort, isTrue);
        await tester.runAsync(() => cubit.close());
      },
    );

    testWidgets(
      "falls back to Ayah-by-Ayah online using the requested reciter even if another reciter is cached",
      (tester) async {
        final legacyReciter = availableRecitations.firstWhere(
          (r) => !r.supportsContinuous,
        );
        final targetReciter = continuousRecitations[1];

        await tester.runAsync(() async {
          final userBox = Hive.box("user");
          await userBox.clear();
          await userBox.put(
            ReciterCubit.selectedAyahReciterKey,
            legacyReciter.toMap(),
          );
          const surah = SurahInfoModel(
            id: 1,
            revelationPlace: "makkah",
            revelationOrder: 5,
            pagesRange: "1-1",
            versesCount: 7,
          );
          final mp3Path = AudioStorageHelper.getExpectedAudioFileLocation(
            surahInfoModel: surah,
            ayahNumber: 1,
            reciterInfoModel: legacyReciter,
          )!;
          await File(mp3Path).parent.create(recursive: true);
          await File(mp3Path).writeAsBytes(List.filled(512, 1));
        });

        AudioStorageHelper.internetConnectivityOverride = () async => true;
        final cubit = (await tester.runAsync(
          () async => _TestReciterCubit(segmentsReadyResult: false),
        ))!;
        final ctx = await mountTestContext(tester, cubit: cubit);

        late ({
          bool shouldAbort,
          bool useContinuous,
          ReciterInfoModel reciter,
          String? infoMessage,
        })
        strategy;
        await tester.runAsync(() async {
          strategy = await AudioPlayerManager.resolvePlaybackStrategy(
            ctx,
            requestedReciter: targetReciter,
            targetAyahKey: "1:1",
            wantsContinuous: true,
            requestId: AudioPlayerManager.currentPlaybackRequestId,
          );
        });

        expect(strategy.shouldAbort, isFalse);
        expect(strategy.useContinuous, isFalse);
        expect(strategy.reciter.link, equals(targetReciter.link));
        expect(find.byKey(const Key("offline_no_cache_dialog")), findsNothing);

        await tester.runAsync(() async {
          final reciterDir =
              AudioStorageHelper.getExpectedReciterDirectoryLocation(
                reciterInfoModel: legacyReciter,
              );
          if (reciterDir != null && await Directory(reciterDir).exists()) {
            await Directory(reciterDir).delete(recursive: true);
          }
          await cubit.close();
        });
      },
    );

    test(
      "shouldPrependLegacyBismillah matches top-button full surah vs specific ayah rules",
      () {
        expect(
          AudioPlayerManager.shouldPrependLegacyBismillah(
            uniqueAyahList: ["2:1", "2:2", "2:3"],
            initialUniqueIndex: 0,
            includePreamble: true,
            isRangeActive: false,
            perAyahRepeat: 1,
          ),
          isTrue,
        );
        expect(
          AudioPlayerManager.shouldPrependLegacyBismillah(
            uniqueAyahList: ["1:1", "1:2"],
            initialUniqueIndex: 0,
            includePreamble: true,
            isRangeActive: false,
            perAyahRepeat: 1,
          ),
          isFalse,
        );
        expect(
          AudioPlayerManager.shouldPrependLegacyBismillah(
            uniqueAyahList: ["9:1", "9:2"],
            initialUniqueIndex: 0,
            includePreamble: true,
            isRangeActive: false,
            perAyahRepeat: 1,
          ),
          isFalse,
        );
        expect(
          AudioPlayerManager.shouldPrependLegacyBismillah(
            uniqueAyahList: ["2:1", "2:2"],
            initialUniqueIndex: 1,
            includePreamble: true,
            isRangeActive: false,
            perAyahRepeat: 1,
          ),
          isFalse,
        );
        expect(
          AudioPlayerManager.shouldPrependLegacyBismillah(
            uniqueAyahList: ["2:1"],
            initialUniqueIndex: 0,
            includePreamble: true,
            isRangeActive: false,
            perAyahRepeat: 1,
          ),
          isFalse,
        );
        expect(
          AudioPlayerManager.shouldPrependLegacyBismillah(
            uniqueAyahList: ["2:1", "2:2"],
            initialUniqueIndex: 0,
            includePreamble: false,
            isRangeActive: false,
            perAyahRepeat: 1,
          ),
          isFalse,
        );
        expect(
          AudioPlayerManager.shouldPrependLegacyBismillah(
            uniqueAyahList: ["2:1", "2:2"],
            initialUniqueIndex: 0,
            includePreamble: true,
            isRangeActive: true,
            perAyahRepeat: 1,
          ),
          isFalse,
        );
      },
    );

    test(
      "ensureSegmentsForPlayback loads legacy segments during Ayah-by-Ayah fallback in Continuous mode",
      () async {
        final userBox = Hive.box("user");
        await userBox.clear();

        final yasser = continuousRecitations.firstWhere(
          (r) => r.continuousSlug == "yasser_ad_dussary_murattal",
        );
        expect(yasser.segmentsUrl, isNotNull);

        final compressed = encodeToBZip2(
          jsonEncode({
            "1:1": {
              "surah_number": 1,
              "ayah_number": 1,
              "segments": [
                [1, 0, 620],
                [2, 620, 1400],
              ],
            },
          }),
        );
        final imported = await SegmentedResourcesManager.importResourcesFromText(
          url: yasser.segmentsUrl!,
          compressedText: compressed,
        );
        expect(imported, isTrue);
        await SegmentedResourcesManager.clearActiveBox();

        final cubit = ReciterCubit();
        await cubit.switchPlaybackMode(AudioPlaybackMode.continuous);
        await cubit.changeReciter(yasser);

        final ok = await cubit.ensureSegmentsForPlayback(
          yasser,
          continuous: false,
        );
        expect(ok, isTrue);
        expect(
          cubit.getAyahSegments(
            "1:1",
            modeOverride: AudioPlaybackMode.ayahByAyah,
          ),
          hasLength(2),
        );

        await SegmentedResourcesManager.clearActiveBox();
        await cubit.close();
      },
    );

    test(
      "resolveEffectiveDownloadMode falls back to Ayah-by-Ayah when R2 probe returns 404",
      () async {
        final userBox = Hive.box("user");
        await userBox.clear();
        AudioDownloadManager.clearProbeCacheForTesting();

        final reciter = continuousRecitations.first;
        final cubit = ReciterCubit();
        await cubit.switchPlaybackMode(AudioPlaybackMode.continuous);

        AudioDownloadManager.continuousProbeOverride = (_, _) async => false;
        expect(
          await AudioDownloadManager.resolveEffectiveDownloadMode(reciter),
          equals(AudioPlaybackMode.ayahByAyah),
        );

        AudioDownloadManager.continuousProbeOverride = (_, _) async => true;
        expect(
          await AudioDownloadManager.resolveEffectiveDownloadMode(reciter),
          equals(AudioPlaybackMode.continuous),
        );

        AudioDownloadManager.continuousProbeOverride = null;
        await cubit.close();
      },
    );

    test(
      "parallel bulk download tracks 3 active surahs concurrently and clears on completion",
      () async {
        expect(AudioDownloadManager.maxParallelBulkSurahs, equals(3));

        final snap = AudioDownloadSnapshot.fromMap({
          "status": "downloading",
          "surahNumber": 1,
          "surahName": "Al-Fatihah (+2)",
          "isBulk": true,
          "bulkCompletedSurahs": 0,
          "bulkTotalSurahs": 114,
          "progress": 0.015,
          "activeSurahProgress": {"1": 0.9, "2": 0.5, "3": 0.25},
          "activeSurahDoneAyahs": {"1": 6, "2": 143, "3": 50},
        });
        expect(snap.activeSurahProgress, equals({1: 0.9, 2: 0.5, 3: 0.25}));
        expect(snap.activeSurahDoneAyahs, equals({1: 6, 2: 143, 3: 50}));

        final cubit = AudioDownloadCubit();
        cubit.updateBulkParallelProgress(
          reciterKey: "ayah|yasser",
          reciterName: "Yasser Ad-Dussary",
          bulkCompletedSurahs: 0,
          bulkTotalSurahs: 114,
          activeSurahProgress: const {1: 0.9, 2: 0.5, 3: 0.25},
          activeSurahDoneAyahs: const {1: 6, 2: 143, 3: 50},
          primarySurahNumber: 1,
          primarySurahName: "Al-Fatihah (+2)",
          overallProgress: 0.015,
        );
        expect(cubit.activeSurahProgress, hasLength(3));
        expect(cubit.activeSurahProgress[2], equals(0.5));
        expect(cubit.activeSurahDoneAyahs[2], equals(143));
        expect(cubit.activeSurahDoneAyahs[3], equals(50));
        expect(cubit.state.isBulkDownloading, isTrue);

        cubit.finishDownload();
        expect(cubit.activeSurahProgress, isEmpty);
        expect(cubit.activeSurahDoneAyahs, isEmpty);
        expect(cubit.state.isBulkDownloading, isFalse);
        await cubit.close();
      },
    );

    test(
      "AudioExportService strips ID3v2/ID3v1 tags cleanly and prepares surah export",
      () async {
        // Build synthetic MP3 with 15-byte ID3v2 header (10 + 5 syncsafe) + frames + 128B TAG footer
        final id3Header = Uint8List.fromList([
          0x49, 0x44, 0x33, // ID3
          0x03, 0x00, 0x00, // v2.3, flags=0
          0x00, 0x00, 0x00, 0x05, // syncsafe size = 5
          1, 2, 3, 4, 5,
        ]);
        final mpegFrames1 = Uint8List.fromList([0xff, 0xfb, 0x92, 0x40, 10, 11]);
        final mpegFrames2 = Uint8List.fromList([0xff, 0xfb, 0x92, 0x60, 20, 21]);
        final id3Footer = Uint8List(128)
          ..[0] = 0x54
          ..[1] = 0x41
          ..[2] = 0x47;

        final file1 = File(p.join(audioTempDir.path, "export_t1.mp3"));
        final file2 = File(p.join(audioTempDir.path, "export_t2.mp3"));
        await file1.writeAsBytes([...id3Header, ...mpegFrames1, ...id3Footer]);
        await file2.writeAsBytes([...id3Header, ...mpegFrames2, ...id3Footer]);

        final outPath = p.join(audioTempDir.path, "merged_export.mp3");
        final written = await AudioExportService.mergeMp3FilesCleanly(
          inputPaths: [file1.path, file2.path],
          outputPath: outPath,
        );
        expect(written, equals(mpegFrames1.length + mpegFrames2.length));
        expect(
          await File(outPath).readAsBytes(),
          equals([...mpegFrames1, ...mpegFrames2]),
        );

        final reciter = continuousRecitations.first;
        const surah = SurahInfoModel(
          id: 1,
          revelationPlace: "makkah",
          revelationOrder: 5,
          pagesRange: "1-1",
          versesCount: 7,
        );
        final m4aPath = AudioStorageHelper.getExpectedContinuousSurahFile(
          surahNumber: 1,
          reciter: reciter,
        )!;
        await File(m4aPath).parent.create(recursive: true);
        await File(m4aPath).writeAsBytes(List.filled(256, 7));

        final prepared = await AudioExportService.prepareSurahAudio(
          surah: surah,
          reciter: reciter,
          preferredMode: AudioPlaybackMode.continuous,
        );
        expect(prepared, isNotNull);
        expect(prepared!.isContinuousM4a, isTrue);
        expect(prepared.formatExtension, equals("M4A"));
        expect(prepared.mimeType, equals("audio/mp4"));
        expect(prepared.sizeBytes, equals(256));

        await AudioStorageHelper.deleteSurahDownloads(
          reciter,
          surah,
          mode: AudioPlaybackMode.continuous,
        );
      },
    );
  });
}
