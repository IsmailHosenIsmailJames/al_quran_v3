import "dart:async";
import "dart:developer";
import "dart:io";

import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:al_quran_v3/src/core/utils/navigator_key.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/adaptive_audio_downloader.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_storage_helper.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_download_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:fluttertoast/fluttertoast.dart";

/// Handles single-surah and bulk offline audio downloads for both
/// Continuous Surah `.m4a` (R2) and Ayah-by-Ayah `.mp3` (EveryAyah/Quran.com).
class AudioDownloadManager {
  AudioDownloadManager._();

  static final Dio _downloadDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 120),
      sendTimeout: const Duration(seconds: 60),
      headers: const {
        "User-Agent": "AlQuranApp/4.6",
        "Connection": "keep-alive",
      },
    ),
  );

  static final Map<String, AdaptiveRateLimiter> _dartHostLimiters = {};
  static final Map<String, ({bool available, DateTime checkedAt})>
  _continuousProbeCache = {};
  static const Duration _probeCacheTtl = Duration(minutes: 3);

  @visibleForTesting
  static Future<bool?> Function(ReciterInfoModel reciter, int surahId)?
  continuousProbeOverride;

  @visibleForTesting
  static void clearProbeCacheForTesting() {
    _continuousProbeCache.clear();
  }

  static const int maxParallelBulkSurahs = 3;

  static CancelToken? _downloadCancelToken;
  static String? lastDownloadError;
  static bool lastDownloadCancelled = false;
  static bool _isBulkDownloading = false;
  static bool _bulkDownloadCancelled = false;
  static int bulkCompletedSurahs = 0;
  static int bulkTotalSurahs = 0;

  static bool get isBulkDownloading {
    if (_isBulkDownloading) return true;
    try {
      if (getIt.isRegistered<AudioDownloadCubit>()) {
        return getIt<AudioDownloadCubit>().state.isBulkDownloading;
      }
    } catch (_) {}
    return false;
  }

  static AdaptiveRateLimiter _rateLimiterForUrl(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? "";
    return _dartHostLimiters.putIfAbsent(
      host,
      () => AdaptiveRateLimiter(policy: AdaptiveHostPolicy.forBaseUrl(url)),
    );
  }

  static String _surahDisplayName(int surahId) {
    return getSurahName(navigatorKey.currentContext, surahId);
  }

  static void cancelDownload() {
    _bulkDownloadCancelled = true;
    _downloadCancelToken?.cancel();
    try {
      if (getIt.isRegistered<BackgroundDownloadService>()) {
        final bg = getIt<BackgroundDownloadService>();
        if (bg.isNativeAndroidSupported) {
          bg.cancelAudioDownload();
        } else if (bg.isIosLocalNotificationSupported) {
          bg.cancelIosNotification(BackgroundDownloadService.audioNotifId);
        }
      }
    } catch (_) {}
  }

  static bool _shouldUseContinuous(
    ReciterInfoModel reciter,
    AudioPlaybackMode? modeOverride,
  ) {
    final mode = modeOverride ?? ReciterCubit.currentPlaybackMode;
    return mode == AudioPlaybackMode.continuous && reciter.supportsContinuous;
  }

  /// Resolves whether downloads for [reciter] should use Continuous R2 `.m4a`
  /// or fall back to Ayah-by-Ayah `.mp3` when R2 audio returns HTTP 404/410.
  static Future<AudioPlaybackMode> resolveEffectiveDownloadMode(
    ReciterInfoModel reciter, {
    int probeSurahId = 1,
    AudioPlaybackMode? modeOverride,
  }) async {
    if (!_shouldUseContinuous(reciter, modeOverride)) {
      return AudioPlaybackMode.ayahByAyah;
    }

    final existingM4a =
        await AudioStorageHelper.getDownloadedContinuousSurahPath(
          surahNumber: probeSurahId,
          reciter: reciter,
        );
    if (existingM4a != null) {
      return AudioPlaybackMode.continuous;
    }

    final slug = reciter.continuousSlug;
    if (slug == null || slug.isEmpty) {
      return AudioPlaybackMode.ayahByAyah;
    }

    bool? available;
    if (continuousProbeOverride != null) {
      available = await continuousProbeOverride!(reciter, probeSurahId);
    } else {
      final cached = _continuousProbeCache[slug];
      if (cached != null &&
          DateTime.now().difference(cached.checkedAt) < _probeCacheTtl) {
        available = cached.available;
      } else {
        available = await _probeContinuousAudioAvailable(slug, probeSurahId);
        if (available != null) {
          _continuousProbeCache[slug] = (
            available: available,
            checkedAt: DateTime.now(),
          );
        }
      }
    }

    if (available == false && reciter.normalizedLink.isNotEmpty) {
      return AudioPlaybackMode.ayahByAyah;
    }
    return AudioPlaybackMode.continuous;
  }

  static Future<bool?> _probeContinuousAudioAvailable(
    String slug,
    int surahId,
  ) async {
    final url = ContinuousAudioConfig.surahAudioUrl(slug, surahId);
    try {
      final res = await _downloadDio.head<void>(
        url,
        options: Options(
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
          validateStatus: (_) => true,
        ),
      );
      final code = res.statusCode ?? 0;
      if (code == 200 || code == 206) return true;
      if (code == 404 || code == 410) return false;
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> downloadSurah({
    required SurahInfoModel surahInfoModel,
    required ReciterInfoModel reciterInfoModel,
    required AudioDownloadCubit audioDownloadCubit,
    AudioPlaybackMode? modeOverride,
  }) async {
    if (audioDownloadCubit.state.isDownloading || isBulkDownloading) {
      return false;
    }

    final effectiveMode = await resolveEffectiveDownloadMode(
      reciterInfoModel,
      probeSurahId: surahInfoModel.id,
      modeOverride: modeOverride,
    );
    final useContinuous = effectiveMode == AudioPlaybackMode.continuous;
    final BackgroundDownloadService? bg =
        getIt.isRegistered<BackgroundDownloadService>()
        ? getIt<BackgroundDownloadService>()
        : null;

    if (bg != null && bg.isNativeAndroidSupported) {
      return _downloadSurahViaNativeService(
        bg: bg,
        surahInfoModel: surahInfoModel,
        reciterInfoModel: reciterInfoModel,
        audioDownloadCubit: audioDownloadCubit,
        useContinuous: useContinuous,
      );
    }

    return _downloadSurahInDart(
      surahInfoModel: surahInfoModel,
      reciterInfoModel: reciterInfoModel,
      audioDownloadCubit: audioDownloadCubit,
      bg: bg,
      isBulkItem: false,
      useContinuous: useContinuous,
    );
  }

  static Future<AudioSurahDownloadTarget?> _buildNativeTarget({
    required SurahInfoModel surah,
    required ReciterInfoModel reciter,
    required bool useContinuous,
  }) async {
    if (useContinuous) {
      final filePath = AudioStorageHelper.getExpectedContinuousSurahFile(
        surahNumber: surah.id,
        reciter: reciter,
      );
      final dirPath = AudioStorageHelper.getExpectedContinuousReciterDirectory(
        reciter,
      );
      if (filePath == null || dirPath == null) return null;
      return AudioSurahDownloadTarget(
        id: surah.id,
        name: _surahDisplayName(surah.id),
        versesCount: 1,
        surahDir: dirPath,
        baseUrl: reciter.normalizedContinuousAudioLink,
        isContinuous: true,
        continuousUrl: ContinuousAudioConfig.surahAudioUrl(
          reciter.continuousSlug!,
          surah.id,
        ),
        continuousFilePath: filePath,
      );
    }

    final surahDir = AudioStorageHelper.getExpectedSurahDirectoryLocation(
      surahInfoModel: surah,
      reciterInfoModel: reciter,
    );
    if (surahDir == null) return null;
    return AudioSurahDownloadTarget(
      id: surah.id,
      name: _surahDisplayName(surah.id),
      versesCount: surah.versesCount,
      surahDir: surahDir,
      baseUrl: reciter.normalizedLink,
    );
  }

  static Future<bool> _downloadSurahViaNativeService({
    required BackgroundDownloadService bg,
    required SurahInfoModel surahInfoModel,
    required ReciterInfoModel reciterInfoModel,
    required AudioDownloadCubit audioDownloadCubit,
    required bool useContinuous,
  }) async {
    await bg.ensureNotificationPermission();
    await AudioStorageHelper.ensureApplicationDataPath();

    final target = await _buildNativeTarget(
      surah: surahInfoModel,
      reciter: reciterInfoModel,
      useContinuous: useContinuous,
    );
    if (target == null) {
      lastDownloadError = "Storage directory unavailable.";
      Fluttertoast.showToast(msg: lastDownloadError!);
      return false;
    }

    lastDownloadError = null;
    lastDownloadCancelled = false;
    final reciterKey = AudioStorageHelper.reciterStorageKey(
      reciterInfoModel,
      mode: useContinuous
          ? AudioPlaybackMode.continuous
          : AudioPlaybackMode.ayahByAyah,
    );
    final surahName = _surahDisplayName(surahInfoModel.id);

    final completer = Completer<AudioDownloadState>();
    late final StreamSubscription<AudioDownloadState> sub;
    sub = audioDownloadCubit.stream.listen((s) {
      if (!s.isDownloading && !s.isBulkDownloading && !completer.isCompleted) {
        completer.complete(s);
      }
    });

    try {
      audioDownloadCubit.beginDownload(
        reciterKey: reciterKey,
        reciterName: reciterInfoModel.name,
        surahNumber: surahInfoModel.id,
        surahName: surahName,
        totalAyahs: useContinuous ? 0 : surahInfoModel.versesCount,
        isBulk: false,
      );

      await bg.startAudioDownload(
        reciterKey: reciterKey,
        reciterName: reciterInfoModel.name,
        isBulk: false,
        surahs: [target],
      );

      final finalState = await completer.future;
      lastDownloadCancelled = finalState.lastCancelled;
      lastDownloadError = finalState.errorMessage;
      return !finalState.lastCancelled && finalState.errorMessage == null;
    } catch (e) {
      lastDownloadError = "Download failed: $e";
      audioDownloadCubit.finishDownload(errorMessage: lastDownloadError);
      return false;
    } finally {
      await sub.cancel();
    }
  }

  static Future<bool> _downloadSurahInDart({
    required SurahInfoModel surahInfoModel,
    required ReciterInfoModel reciterInfoModel,
    required AudioDownloadCubit audioDownloadCubit,
    required BackgroundDownloadService? bg,
    required bool isBulkItem,
    required bool useContinuous,
    AdaptiveRateLimiter? sharedLimiter,
    CancelToken? cancelToken,
    void Function(double progress, int completedAyahs)? onSurahProgress,
  }) async {
    final surahName = _surahDisplayName(surahInfoModel.id);
    final reciterKey = AudioStorageHelper.reciterStorageKey(
      reciterInfoModel,
      mode: useContinuous
          ? AudioPlaybackMode.continuous
          : AudioPlaybackMode.ayahByAyah,
    );
    if (!isBulkItem) {
      await bg?.ensureNotificationPermission();
      audioDownloadCubit.beginDownload(
        reciterKey: reciterKey,
        reciterName: reciterInfoModel.name,
        surahNumber: surahInfoModel.id,
        surahName: surahName,
        totalAyahs: useContinuous ? 0 : surahInfoModel.versesCount,
        isBulk: false,
        bulkCompletedSurahs: 0,
        bulkTotalSurahs: 1,
      );
      _downloadCancelToken = cancelToken ?? CancelToken();
      lastDownloadError = null;
      lastDownloadCancelled = false;
    }

    final effectiveCancelToken = cancelToken ?? _downloadCancelToken;
    bool isCancelled() =>
        effectiveCancelToken?.isCancelled == true ||
        (isBulkItem && _bulkDownloadCancelled);

    try {
      await AudioStorageHelper.ensureApplicationDataPath();

      if (useContinuous) {
        final ok = await _downloadContinuousSurahInDart(
          surahInfoModel: surahInfoModel,
          reciterInfoModel: reciterInfoModel,
          surahName: surahName,
          audioDownloadCubit: audioDownloadCubit,
          bg: bg,
          cancelToken: effectiveCancelToken,
          isBulkItem: isBulkItem,
          onSurahProgress: onSurahProgress,
          isCancelled: isCancelled,
        );
        if (!ok) return false;
      } else {
        final ok = await _downloadAyahSurahInDart(
          surahInfoModel: surahInfoModel,
          reciterInfoModel: reciterInfoModel,
          surahName: surahName,
          audioDownloadCubit: audioDownloadCubit,
          bg: bg,
          sharedLimiter: sharedLimiter,
          cancelToken: effectiveCancelToken,
          isBulkItem: isBulkItem,
          onSurahProgress: onSurahProgress,
          isCancelled: isCancelled,
        );
        if (!ok) return false;
      }

      if (!isBulkItem && bg != null && bg.isIosLocalNotificationSupported) {
        await bg.cancelIosNotification(BackgroundDownloadService.audioNotifId);
        await bg.showIosResultNotification(
          id: BackgroundDownloadService.audioNotifId + 100,
          title: "Recitation Download Complete",
          body:
              "${reciterInfoModel.name} • $surahName is ready for offline listening.",
        );
      }
      return true;
    } on DownloadCancelledAudioException {
      lastDownloadCancelled = true;
      return false;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        lastDownloadCancelled = true;
        return false;
      }
      log("Error downloading surah ${surahInfoModel.id}: $e",
          name: "AudioDownload");
      lastDownloadError =
          "Download failed. Please check your internet connection.";
      Fluttertoast.showToast(msg: lastDownloadError!);
      return false;
    } catch (e) {
      log(
        "Unexpected error downloading surah ${surahInfoModel.id}: $e",
        name: "AudioDownload",
      );
      lastDownloadError = e is RateLimitedAudioException
          ? "Server rate limit reached. Please try again in a moment."
          : "Download failed. Please check your internet connection.";
      Fluttertoast.showToast(msg: lastDownloadError!);
      return false;
    } finally {
      if (!isBulkItem) {
        if (lastDownloadCancelled || lastDownloadError != null) {
          if (bg != null && bg.isIosLocalNotificationSupported) {
            await bg.cancelIosNotification(
              BackgroundDownloadService.audioNotifId,
            );
          }
        }
        audioDownloadCubit.finishDownload(
          cancelled: lastDownloadCancelled,
          errorMessage: lastDownloadError,
        );
      }
    }
  }

  static Future<bool> _downloadContinuousSurahInDart({
    required SurahInfoModel surahInfoModel,
    required ReciterInfoModel reciterInfoModel,
    required String surahName,
    required AudioDownloadCubit audioDownloadCubit,
    required BackgroundDownloadService? bg,
    required CancelToken? cancelToken,
    required bool isBulkItem,
    void Function(double progress, int completedAyahs)? onSurahProgress,
    required bool Function() isCancelled,
  }) async {
    final targetPath = AudioStorageHelper.getExpectedContinuousSurahFile(
      surahNumber: surahInfoModel.id,
      reciter: reciterInfoModel,
    );
    if (targetPath == null) {
      lastDownloadError = "Storage directory unavailable.";
      try {
        Fluttertoast.showToast(msg: lastDownloadError!);
      } catch (_) {}
      return false;
    }

    final targetFile = File(targetPath);
    if (await targetFile.exists() && (await targetFile.length()) > 0) {
      onSurahProgress?.call(1.0, 1);
      if (!isBulkItem) {
        audioDownloadCubit.updateDownloadProgress(
          progress: 1.0,
          downloadedAyahs: 1,
        );
      }
      return true;
    }

    if (!await targetFile.parent.exists()) {
      await targetFile.parent.create(recursive: true);
    }

    final url = ContinuousAudioConfig.surahAudioUrl(
      reciterInfoModel.continuousSlug!,
      surahInfoModel.id,
    );
    final tempPath = "$targetPath.tmp";
    final tempFile = File(tempPath);
    DateTime lastUiEmit = DateTime.fromMillisecondsSinceEpoch(0);
    DateTime lastNotifEmit = DateTime.fromMillisecondsSinceEpoch(0);

    try {
      await _downloadDio.download(
        url,
        tempPath,
        cancelToken: cancelToken,
        deleteOnError: true,
        onReceiveProgress: (received, total) {
          if (isCancelled() || total <= 0) return;
          final frac = (received / total).clamp(0.0, 1.0);
          final now = DateTime.now();
          if (frac >= 1.0 || now.difference(lastUiEmit).inMilliseconds >= 100) {
            lastUiEmit = now;
            onSurahProgress?.call(frac, 0);
            if (!isBulkItem) {
              audioDownloadCubit.updateDownloadProgress(
                progress: frac,
                downloadedAyahs: 0,
              );
            }
          }
          if (!isBulkItem &&
              bg != null &&
              bg.isIosLocalNotificationSupported &&
              (frac >= 1.0 ||
                  now.difference(lastNotifEmit).inMilliseconds >= 250)) {
            lastNotifEmit = now;
            bg.showIosProgressNotification(
              id: BackgroundDownloadService.audioNotifId,
              title: "Downloading $surahName",
              body: "${reciterInfoModel.name} • ${(frac * 100).round()}%",
              progress: frac,
            );
          }
        },
      );

      if (await tempFile.exists() && (await tempFile.length()) > 0) {
        if (await targetFile.exists()) {
          await targetFile.delete();
        }
        await tempFile.rename(targetPath);
        onSurahProgress?.call(1.0, 1);
        if (!isBulkItem) {
          audioDownloadCubit.updateDownloadProgress(
            progress: 1.0,
            downloadedAyahs: 1,
          );
        }
        return true;
      }
      throw Exception("Empty audio response");
    } catch (e) {
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      if (e is DioException &&
          (e.type == DioExceptionType.cancel || isCancelled())) {
        throw const DownloadCancelledAudioException();
      }
      rethrow;
    }
  }

  static Future<bool> _downloadAyahSurahInDart({
    required SurahInfoModel surahInfoModel,
    required ReciterInfoModel reciterInfoModel,
    required String surahName,
    required AudioDownloadCubit audioDownloadCubit,
    required BackgroundDownloadService? bg,
    required AdaptiveRateLimiter? sharedLimiter,
    required CancelToken? cancelToken,
    required bool isBulkItem,
    void Function(double progress, int completedAyahs)? onSurahProgress,
    required bool Function() isCancelled,
  }) async {
    final pendingAyahs = <({int ayah, String expectedPath})>[];
    Directory? surahDir;

    for (int i = 1; i <= surahInfoModel.versesCount; i++) {
      if (isCancelled()) {
        lastDownloadCancelled = true;
        return false;
      }
      final String? expectedPath = AudioStorageHelper.getExpectedAudioFileLocation(
        surahInfoModel: surahInfoModel,
        ayahNumber: i,
        reciterInfoModel: reciterInfoModel,
      );
      if (expectedPath == null) {
        lastDownloadError = "Storage directory unavailable.";
        try {
          Fluttertoast.showToast(msg: lastDownloadError!);
        } catch (_) {}
        return false;
      }

      final targetFile = File(expectedPath);
      surahDir ??= targetFile.parent;
      final alreadyValid =
          await targetFile.exists() && (await targetFile.length()) > 0;
      if (!alreadyValid) {
        pendingAyahs.add((ayah: i, expectedPath: expectedPath));
      }
    }

    final int initialCompleted =
        surahInfoModel.versesCount - pendingAyahs.length;

    if (pendingAyahs.isNotEmpty) {
      if (surahDir != null && !await surahDir.exists()) {
        await surahDir.create(recursive: true);
      }

      final limiter =
          sharedLimiter ?? _rateLimiterForUrl(reciterInfoModel.normalizedLink);
      final downloader = AdaptiveAudioDownloader(limiter: limiter);

      DateTime lastUiEmit = DateTime.fromMillisecondsSinceEpoch(0);
      DateTime lastNotifEmit = DateTime.fromMillisecondsSinceEpoch(0);
      int lastEmittedAyahs = -1;

      await downloader.downloadItems<({int ayah, String expectedPath})>(
        items: pendingAyahs,
        totalItems: surahInfoModel.versesCount,
        initialCompleted: initialCompleted,
        isCancelled: isCancelled,
        onProgress: (completedItems, progress) {
          final now = DateTime.now();
          if (completedItems != lastEmittedAyahs ||
              completedItems >= surahInfoModel.versesCount ||
              now.difference(lastUiEmit).inMilliseconds >= 100) {
            lastUiEmit = now;
            lastEmittedAyahs = completedItems;
            onSurahProgress?.call(progress, completedItems);
            if (!isBulkItem) {
              audioDownloadCubit.updateDownloadProgress(
                progress: progress,
                downloadedAyahs: completedItems,
              );
            }
          }
          if (!isBulkItem &&
              bg != null &&
              bg.isIosLocalNotificationSupported &&
              (completedItems >= surahInfoModel.versesCount ||
                  now.difference(lastNotifEmit).inMilliseconds >= 250)) {
            lastNotifEmit = now;
            bg.showIosProgressNotification(
              id: BackgroundDownloadService.audioNotifId,
              title: "Downloading $surahName",
              body:
                  "${reciterInfoModel.name} • Ayah $completedItems/${surahInfoModel.versesCount}",
              progress: progress,
            );
          }
        },
        downloadItem: (item, onItemProgress) async {
          final paddedSurah = surahInfoModel.id.toString().padLeft(3, "0");
          final paddedAyah = item.ayah.toString().padLeft(3, "0");
          final String url =
              "${reciterInfoModel.normalizedLink}/$paddedSurah$paddedAyah.mp3";
          final String tempPath = "${item.expectedPath}.tmp";
          final targetFile = File(item.expectedPath);
          final tempFile = File(tempPath);

          try {
            await _downloadDio.download(
              url,
              tempPath,
              cancelToken: cancelToken,
              deleteOnError: true,
              onReceiveProgress: onItemProgress,
            );
            if (await tempFile.exists() && (await tempFile.length()) > 0) {
              if (await targetFile.exists()) {
                await targetFile.delete();
              }
              await tempFile.rename(item.expectedPath);
            } else {
              throw Exception("Empty audio response");
            }
          } on DioException catch (e) {
            if (await tempFile.exists()) {
              try {
                await tempFile.delete();
              } catch (_) {}
            }
            if (e.type == DioExceptionType.cancel || isCancelled()) {
              throw const DownloadCancelledAudioException();
            }
            final statusCode = e.response?.statusCode;
            if (statusCode == 429 || statusCode == 503 || statusCode == 403) {
              final retryAfter = AdaptiveAudioDownloader.parseRetryAfter(
                e.response?.headers.value("retry-after"),
              );
              throw RateLimitedAudioException(
                statusCode: statusCode,
                retryAfter: retryAfter,
              );
            }
            if (statusCode == 404 || statusCode == 410) {
              throw NonRetryableAudioException(e);
            }
            rethrow;
          } catch (_) {
            if (await tempFile.exists()) {
              try {
                await tempFile.delete();
              } catch (_) {}
            }
            rethrow;
          }
        },
      );
    } else {
      onSurahProgress?.call(1.0, surahInfoModel.versesCount);
      if (!isBulkItem) {
        audioDownloadCubit.updateDownloadProgress(
          progress: 1.0,
          downloadedAyahs: surahInfoModel.versesCount,
        );
      }
    }
    return true;
  }

  static Future<({int completed, int failed, bool cancelled})>
  downloadAllSurahs({
    required List<SurahInfoModel> surahs,
    required ReciterInfoModel reciterInfoModel,
    required AudioDownloadCubit audioDownloadCubit,
    AudioPlaybackMode? modeOverride,
    void Function(int surahId, int downloadedCount, int bytes)? onSurahFinished,
  }) async {
    if (surahs.isEmpty ||
        _isBulkDownloading ||
        audioDownloadCubit.state.isDownloading ||
        audioDownloadCubit.state.isBulkDownloading) {
      return (completed: 0, failed: 0, cancelled: false);
    }

    final mode = await resolveEffectiveDownloadMode(
      reciterInfoModel,
      probeSurahId: surahs.first.id,
      modeOverride: modeOverride,
    );
    final useContinuous = mode == AudioPlaybackMode.continuous;
    final BackgroundDownloadService? bg =
        getIt.isRegistered<BackgroundDownloadService>()
        ? getIt<BackgroundDownloadService>()
        : null;

    if (bg != null && bg.isNativeAndroidSupported) {
      return _downloadAllSurahsViaNativeService(
        bg: bg,
        surahs: surahs,
        reciterInfoModel: reciterInfoModel,
        audioDownloadCubit: audioDownloadCubit,
        useContinuous: useContinuous,
        onSurahFinished: onSurahFinished,
      );
    }

    _isBulkDownloading = true;
    _bulkDownloadCancelled = false;
    bulkCompletedSurahs = 0;
    bulkTotalSurahs = surahs.length;
    lastDownloadError = null;
    lastDownloadCancelled = false;

    int completed = 0;
    int failed = 0;
    bool cancelled = false;
    final reciterKey = AudioStorageHelper.reciterStorageKey(
      reciterInfoModel,
      mode: mode,
    );
    final hostUrl = useContinuous
        ? reciterInfoModel.normalizedContinuousAudioLink
        : reciterInfoModel.normalizedLink;
    final sharedLimiter = _rateLimiterForUrl(hostUrl);
    await bg?.ensureNotificationPermission();

    final bulkCancelToken = CancelToken();
    _downloadCancelToken = bulkCancelToken;

    try {
      final pendingSurahs = <SurahInfoModel>[];
      for (final surah in surahs) {
        if (_bulkDownloadCancelled) {
          cancelled = true;
          break;
        }
        final stats = await AudioStorageHelper.getSurahStorageStats(
          reciterInfoModel,
          surah,
          mode: mode,
        );
        if (AudioStorageHelper.isSurahComplete(
          surah: surah,
          downloadedFiles: stats.downloadedFiles,
          reciter: reciterInfoModel,
          mode: mode,
        )) {
          completed++;
          bulkCompletedSurahs++;
          onSurahFinished?.call(
            surah.id,
            stats.downloadedFiles,
            stats.totalBytes,
          );
          continue;
        }
        pendingSurahs.add(surah);
      }

      if (!cancelled && pendingSurahs.isNotEmpty) {
        int nextIdx = 0;
        final activeFracs = <int, double>{};
        final activeDoneAyahs = <int, int>{};
        final activeNames = <int, String>{};
        DateTime lastEmit = DateTime.fromMillisecondsSinceEpoch(0);
        DateTime lastNotif = DateTime.fromMillisecondsSinceEpoch(0);

        void publishParallelState({bool force = false}) {
          final now = DateTime.now();
          if (!force && now.difference(lastEmit).inMilliseconds < 100) return;
          lastEmit = now;

          final inFlightSum = activeFracs.values.fold(0.0, (a, b) => a + b);
          final overallFrac = ((completed + inFlightSum) / surahs.length)
              .clamp(0.0, 1.0);
          final primaryId = activeFracs.isEmpty
              ? (pendingSurahs.first.id)
              : activeFracs.keys.reduce(
                  (a, b) => a < b ? a : b,
                );
          final primaryName = activeNames[primaryId] ?? _surahDisplayName(primaryId);
          final displayName = activeNames.length > 1
              ? "$primaryName (+${activeNames.length - 1})"
              : primaryName;

          audioDownloadCubit.updateBulkParallelProgress(
            reciterKey: reciterKey,
            reciterName: reciterInfoModel.name,
            bulkCompletedSurahs: completed,
            bulkTotalSurahs: surahs.length,
            activeSurahProgress: activeFracs,
            activeSurahDoneAyahs: activeDoneAyahs,
            primarySurahNumber: primaryId,
            primarySurahName: displayName,
            overallProgress: overallFrac,
          );

          if (bg != null &&
              bg.isIosLocalNotificationSupported &&
              (force || now.difference(lastNotif).inMilliseconds >= 250)) {
            lastNotif = now;
            final pct = (overallFrac * 100).round().clamp(0, 100);
            bg.showIosProgressNotification(
              id: BackgroundDownloadService.audioNotifId,
              title:
                  "Downloading ($completed/${surahs.length}) • ${activeNames.length} active",
              body: "${reciterInfoModel.name} • $pct%",
              progress: overallFrac,
            );
          }
        }

        final int workerCount = pendingSurahs.length < maxParallelBulkSurahs
            ? pendingSurahs.length
            : maxParallelBulkSurahs;

        Future<void> runWorker() async {
          while (true) {
            if (_bulkDownloadCancelled ||
                bulkCancelToken.isCancelled ||
                failed > 0) {
              break;
            }
            if (nextIdx >= pendingSurahs.length) break;
            final surah = pendingSurahs[nextIdx++];
            final surahName = _surahDisplayName(surah.id);
            activeFracs[surah.id] = 0.0;
            activeDoneAyahs[surah.id] = 0;
            activeNames[surah.id] = surahName;
            publishParallelState(force: true);

            final ok = await _downloadSurahInDart(
              surahInfoModel: surah,
              reciterInfoModel: reciterInfoModel,
              audioDownloadCubit: audioDownloadCubit,
              bg: bg,
              isBulkItem: true,
              useContinuous: useContinuous,
              sharedLimiter: sharedLimiter,
              cancelToken: bulkCancelToken,
              onSurahProgress: (frac, doneAyahs) {
                if (activeFracs.containsKey(surah.id)) {
                  activeFracs[surah.id] = frac;
                  activeDoneAyahs[surah.id] = doneAyahs;
                  publishParallelState();
                }
              },
            );

            activeFracs.remove(surah.id);
            activeDoneAyahs.remove(surah.id);
            activeNames.remove(surah.id);

            final afterStats = await AudioStorageHelper.getSurahStorageStats(
              reciterInfoModel,
              surah,
              mode: mode,
            );
            onSurahFinished?.call(
              surah.id,
              afterStats.downloadedFiles,
              afterStats.totalBytes,
            );

            if (!ok) {
              failed++;
              if (!bulkCancelToken.isCancelled) {
                bulkCancelToken.cancel("sibling_failed");
              }
              break;
            }
            if (_bulkDownloadCancelled ||
                lastDownloadCancelled ||
                bulkCancelToken.isCancelled) {
              cancelled = true;
              break;
            }
            completed++;
            bulkCompletedSurahs = completed;
            audioDownloadCubit.markSurahFinished(
              surahId: surah.id,
              bulkCompletedSurahs: completed,
            );
            publishParallelState(force: true);
          }
        }

        await Future.wait(
          List.generate(workerCount, (_) => runWorker()),
        );
      }
      if (failed > 0) {
        cancelled = false;
      }

      if (bg != null && bg.isIosLocalNotificationSupported) {
        await bg.cancelIosNotification(BackgroundDownloadService.audioNotifId);
        if (!cancelled && failed == 0) {
          await bg.showIosResultNotification(
            id: BackgroundDownloadService.audioNotifId + 100,
            title: "Recitation Download Complete",
            body:
                "${reciterInfoModel.name} • $completed Surah(s) ready for offline listening.",
          );
        }
      }

      return (completed: completed, failed: failed, cancelled: cancelled);
    } finally {
      _isBulkDownloading = false;
      _bulkDownloadCancelled = false;
      bulkCompletedSurahs = 0;
      bulkTotalSurahs = 0;
      audioDownloadCubit.finishDownload(
        cancelled: cancelled,
        errorMessage: failed > 0 ? lastDownloadError : null,
      );
    }
  }

  static Future<({int completed, int failed, bool cancelled})>
  _downloadAllSurahsViaNativeService({
    required BackgroundDownloadService bg,
    required List<SurahInfoModel> surahs,
    required ReciterInfoModel reciterInfoModel,
    required AudioDownloadCubit audioDownloadCubit,
    required bool useContinuous,
    void Function(int surahId, int downloadedCount, int bytes)? onSurahFinished,
  }) async {
    await bg.ensureNotificationPermission();
    await AudioStorageHelper.ensureApplicationDataPath();

    final mode = useContinuous
        ? AudioPlaybackMode.continuous
        : AudioPlaybackMode.ayahByAyah;
    final surahById = <int, SurahInfoModel>{for (final s in surahs) s.id: s};
    final targets = <AudioSurahDownloadTarget>[];
    int alreadyCompleted = 0;

    for (final surah in surahs) {
      final stats = await AudioStorageHelper.getSurahStorageStats(
        reciterInfoModel,
        surah,
        mode: mode,
      );
      if (AudioStorageHelper.isSurahComplete(
        surah: surah,
        downloadedFiles: stats.downloadedFiles,
        reciter: reciterInfoModel,
        mode: mode,
      )) {
        alreadyCompleted++;
        onSurahFinished?.call(
          surah.id,
          stats.downloadedFiles,
          stats.totalBytes,
        );
        continue;
      }
      final target = await _buildNativeTarget(
        surah: surah,
        reciter: reciterInfoModel,
        useContinuous: useContinuous,
      );
      if (target == null) {
        lastDownloadError = "Storage directory unavailable.";
        return (completed: alreadyCompleted, failed: 1, cancelled: false);
      }
      targets.add(target);
    }

    if (targets.isEmpty) {
      return (completed: alreadyCompleted, failed: 0, cancelled: false);
    }

    lastDownloadError = null;
    lastDownloadCancelled = false;
    final reciterKey = AudioStorageHelper.reciterStorageKey(
      reciterInfoModel,
      mode: mode,
    );
    int lastSeenTick = audioDownloadCubit.state.completionTick;

    final completer = Completer<AudioDownloadState>();
    late final StreamSubscription<AudioDownloadState> sub;
    sub = audioDownloadCubit.stream.listen((s) async {
      if (s.completionTick != lastSeenTick && s.lastCompletedSurahId > 0) {
        lastSeenTick = s.completionTick;
        final doneSurah = surahById[s.lastCompletedSurahId];
        if (doneSurah != null && onSurahFinished != null) {
          final stats = await AudioStorageHelper.getSurahStorageStats(
            reciterInfoModel,
            doneSurah,
            mode: mode,
          );
          onSurahFinished(doneSurah.id, stats.downloadedFiles, stats.totalBytes);
        }
      }
      if (!s.isDownloading && !s.isBulkDownloading && !completer.isCompleted) {
        completer.complete(s);
      }
    });

    try {
      audioDownloadCubit.beginDownload(
        reciterKey: reciterKey,
        reciterName: reciterInfoModel.name,
        surahNumber: targets.first.id,
        surahName: targets.first.name,
        totalAyahs: useContinuous ? 0 : targets.first.versesCount,
        isBulk: true,
        bulkCompletedSurahs: 0,
        bulkTotalSurahs: targets.length,
      );

      await bg.startAudioDownload(
        reciterKey: reciterKey,
        reciterName: reciterInfoModel.name,
        isBulk: true,
        surahs: targets,
      );

      final finalState = await completer.future;
      lastDownloadCancelled = finalState.lastCancelled;
      lastDownloadError = finalState.errorMessage;
      return (
        completed: alreadyCompleted + finalState.bulkCompletedSurahs,
        failed: finalState.errorMessage != null ? 1 : 0,
        cancelled: finalState.lastCancelled,
      );
    } catch (e) {
      lastDownloadError = "Download failed: $e";
      audioDownloadCubit.finishDownload(errorMessage: lastDownloadError);
      return (completed: alreadyCompleted, failed: 1, cancelled: false);
    } finally {
      await sub.cancel();
    }
  }
}
