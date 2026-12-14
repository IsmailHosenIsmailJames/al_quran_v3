import "dart:io";

import "package:al_quran_v3/src/core/audio/audio_session_coordinator.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_surah.dart";
import "package:al_quran_v3/src/core/services/platform_services.dart"
    as platform_services;
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/data/resources/recitations.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/helpers/audio_functions.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:flutter/foundation.dart";
import "package:just_audio/just_audio.dart";
import "package:path/path.dart" as p;

/// Manages local file paths and storage statistics for both Continuous
/// Surah `.m4a` files and Ayah-by-Ayah `.mp3` files.
class AudioStorageHelper {
  AudioStorageHelper._();

  @visibleForTesting
  static Future<bool> Function()? internetConnectivityOverride;

  /// Checks whether the device can resolve remote recitation hosts.
  static Future<bool> hasInternetConnection() async {
    final override = internetConnectivityOverride;
    if (override != null) return override();
    if (kIsWeb) return true;

    try {
      final baseUri = Uri.tryParse(ContinuousAudioConfig.normalizedBaseUrl());
      final host = (baseUri != null && baseUri.host.isNotEmpty)
          ? baseUri.host
          : "everyayah.com";
      final result = await InternetAddress.lookup(
        host,
      ).timeout(const Duration(seconds: 4));
      if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) {
        return true;
      }
    } catch (_) {}

    try {
      final result = await InternetAddress.lookup(
        "everyayah.com",
      ).timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<void> ensureApplicationDataPath() async {
    if (kIsWeb) return;
    if (platform_services.applicationDataPath != null) return;
    try {
      platform_services.applicationDataPath = await platform_services
          .getApplicationDataPath();
    } catch (_) {}
  }

  static String reciterStorageKey(
    ReciterInfoModel reciter, {
    AudioPlaybackMode? mode,
  }) {
    final effectiveMode = mode ?? ReciterCubit.currentPlaybackMode;
    if (effectiveMode == AudioPlaybackMode.continuous &&
        reciter.supportsContinuous) {
      return "continuous|${reciter.continuousSlug}";
    }
    return "${reciter.name}|${reciter.style}";
  }

  // ---------------------------------------------------------------------------
  // Continuous Surah (.m4a) storage paths
  // ---------------------------------------------------------------------------

  static String? getExpectedContinuousReciterDirectory(
    ReciterInfoModel reciter,
  ) {
    final basePath = platform_services.applicationDataPath;
    final slug = reciter.continuousSlug;
    if (basePath == null || slug == null || slug.isEmpty) return null;
    return p.join(basePath, "recitations_continuous", slug);
  }

  static String? getExpectedContinuousSurahFile({
    required int surahNumber,
    required ReciterInfoModel reciter,
  }) {
    final dir = getExpectedContinuousReciterDirectory(reciter);
    if (dir == null) return null;
    final padded = surahNumber.toString().padLeft(3, "0");
    return p.join(dir, "$padded.m4a");
  }

  static Future<String?> getDownloadedContinuousSurahPath({
    required int surahNumber,
    required ReciterInfoModel reciter,
  }) async {
    if (kIsWeb) return null;
    await ensureApplicationDataPath();
    final path = getExpectedContinuousSurahFile(
      surahNumber: surahNumber,
      reciter: reciter,
    );
    if (path == null) return null;
    final file = File(path);
    if (await file.exists() && (await file.length()) > 0) {
      return path;
    }
    return null;
  }

  static Future<String?> _getCachedLockFilePath(Uri uri) async {
    if (kIsWeb || !AudioSessionCoordinator.supportsLockCaching) return null;
    try {
      // ignore: experimental_member_use
      final cacheFile = await LockCachingAudioSource(uri).cacheFile;
      if (await cacheFile.exists() && (await cacheFile.length()) > 0) {
        return cacheFile.path;
      }
    } catch (_) {}
    return null;
  }

  /// Resolves either a downloaded Continuous Surah `.m4a` file OR a cached
  /// `LockCachingAudioSource` `.m4a` file on disk for offline playback.
  static Future<String?> getCachedContinuousSurahPath({
    required int surahNumber,
    required ReciterInfoModel reciter,
  }) async {
    final downloaded = await getDownloadedContinuousSurahPath(
      surahNumber: surahNumber,
      reciter: reciter,
    );
    if (downloaded != null) return downloaded;
    final slug = reciter.continuousSlug;
    if (slug == null || slug.isEmpty) return null;
    final url = ContinuousAudioConfig.surahAudioUrl(slug, surahNumber);
    return _getCachedLockFilePath(Uri.parse(url));
  }

  // ---------------------------------------------------------------------------
  // Ayah-by-Ayah (.mp3) storage paths
  // ---------------------------------------------------------------------------

  static String? getExpectedReciterDirectoryLocation({
    required ReciterInfoModel reciterInfoModel,
  }) {
    final basePath = platform_services.applicationDataPath;
    if (basePath == null) return null;
    final styleFolder = (reciterInfoModel.style?.trim().isNotEmpty ?? false)
        ? reciterInfoModel.style!.trim()
        : "Standard";
    return p.join(
      basePath,
      "recitations",
      reciterInfoModel.name,
      styleFolder,
    );
  }

  static String? getExpectedSurahDirectoryLocation({
    required SurahInfoModel surahInfoModel,
    required ReciterInfoModel reciterInfoModel,
  }) {
    final reciterDir = getExpectedReciterDirectoryLocation(
      reciterInfoModel: reciterInfoModel,
    );
    if (reciterDir == null) return null;
    return p.join(reciterDir, surahInfoModel.id.toString().padLeft(3, "0"));
  }

  static String? getExpectedAudioFileLocation({
    required SurahInfoModel surahInfoModel,
    required int ayahNumber,
    required ReciterInfoModel reciterInfoModel,
  }) {
    final dir = getExpectedSurahDirectoryLocation(
      surahInfoModel: surahInfoModel,
      reciterInfoModel: reciterInfoModel,
    );
    if (dir == null) return null;
    return p.join(dir, "${ayahNumber.toString().padLeft(3, "0")}.mp3");
  }

  static Future<String?> getDownloadedPathOfAyah({
    required SurahInfoModel surahInfoModel,
    required int ayahNumber,
    required ReciterInfoModel reciterInfoModel,
  }) async {
    if (kIsWeb) return null;
    await ensureApplicationDataPath();
    final String? expectedPath = getExpectedAudioFileLocation(
      surahInfoModel: surahInfoModel,
      ayahNumber: ayahNumber,
      reciterInfoModel: reciterInfoModel,
    );
    if (expectedPath != null) {
      final f = File(expectedPath);
      if (await f.exists() && (await f.length()) > 0) {
        return expectedPath;
      }
    }
    return null;
  }

  static String _ayahKeyToAudioId(String ayahKey) {
    final parts = ayahKey.split(":");
    final surah = (int.tryParse(parts.first) ?? 1).toString().padLeft(3, "0");
    final ayah = (int.tryParse(parts.last) ?? 1).toString().padLeft(3, "0");
    return "$surah$ayah";
  }

  /// Resolves either a downloaded Ayah-by-Ayah `.mp3` OR a cached
  /// `LockCachingAudioSource` `.mp3` file on disk for [ayahKey].
  static Future<String?> getCachedLegacyAyahPath({
    required String ayahKey,
    required ReciterInfoModel reciter,
    bool checkLockCache = true,
  }) async {
    if (kIsWeb) return null;
    final parts = ayahKey.split(":");
    final int surahNum = int.tryParse(parts.first) ?? 1;
    final int ayahNum = int.tryParse(parts.last) ?? 1;
    final rawMeta = metaDataSurah["$surahNum"];
    if (rawMeta != null) {
      final surahInfoModel = SurahInfoModel.fromMap(
        Map<String, dynamic>.from(rawMeta),
      );
      final downloaded = await getDownloadedPathOfAyah(
        surahInfoModel: surahInfoModel,
        ayahNumber: ayahNum,
        reciterInfoModel: reciter,
      );
      if (downloaded != null) return downloaded;
    }

    if (checkLockCache && reciter.normalizedLink.isNotEmpty) {
      final url = "${reciter.normalizedLink}/${_ayahKeyToAudioId(ayahKey)}.mp3";
      return _getCachedLockFilePath(Uri.parse(url));
    }
    return null;
  }

  /// Searches for a previous-implementation Ayah-by-Ayah cached or downloaded
  /// reciter that has [ayahKey] available offline.
  static Future<ReciterInfoModel?> findCachedLegacyAyahReciter({
    required String ayahKey,
    required ReciterInfoModel preferredReciter,
    ReciterInfoModel? savedAyahReciter,
  }) async {
    if (kIsWeb) return null;
    await ensureApplicationDataPath();

    bool cacheDirExists = false;
    if (AudioSessionCoordinator.supportsLockCaching) {
      try {
        final dir = await getJustAudioCacheDirectory();
        cacheDirExists = await dir.exists();
      } catch (_) {}
    }

    // Priority 1 & 2: active reciter, then user's saved Ayah-by-Ayah reciter.
    final priority = <ReciterInfoModel>[
      preferredReciter,
      if (savedAyahReciter != null &&
          savedAyahReciter.normalizedLink != preferredReciter.normalizedLink)
        savedAyahReciter,
    ];
    for (final candidate in priority) {
      final hit = await getCachedLegacyAyahPath(
        ayahKey: ayahKey,
        reciter: candidate,
        checkLockCache: cacheDirExists,
      );
      if (hit != null) return candidate;
    }

    // Priority 3: scan catalog only if a legacy download dir or cache dir exists.
    final basePath = platform_services.applicationDataPath;
    bool recitationsDirExists = false;
    if (basePath != null) {
      try {
        recitationsDirExists = await Directory(
          p.join(basePath, "recitations"),
        ).exists();
      } catch (_) {}
    }
    if (!recitationsDirExists && !cacheDirExists) return null;

    final seenLinks = priority.map((r) => r.normalizedLink).toSet();
    final remaining = availableRecitations
        .where((r) => !seenLinks.contains(r.normalizedLink))
        .toList(growable: false);
    if (remaining.isEmpty) return null;

    final hits = await Future.wait(
      remaining.map((candidate) async {
        final path = await getCachedLegacyAyahPath(
          ayahKey: ayahKey,
          reciter: candidate,
          checkLockCache: cacheDirExists,
        );
        return path != null ? candidate : null;
      }),
    );
    for (final match in hits) {
      if (match != null) return match;
    }
    return null;
  }

  /// Checks whether [surah] is completely downloaded in the legacy Ayah-by-Ayah
  /// folder for [preferredReciter] or [savedAyahReciter].
  static Future<bool> hasAnyOfflineLegacySurahDownload({
    required SurahInfoModel surah,
    required ReciterInfoModel preferredReciter,
    ReciterInfoModel? savedAyahReciter,
  }) async {
    for (final candidate in <ReciterInfoModel>[
      preferredReciter,
      ?savedAyahReciter,
    ]) {
      final stats = await getSurahStorageStats(
        candidate,
        surah,
        mode: AudioPlaybackMode.ayahByAyah,
      );
      if (isSurahComplete(
        surah: surah,
        downloadedFiles: stats.downloadedFiles,
        reciter: candidate,
        mode: AudioPlaybackMode.ayahByAyah,
      )) {
        return true;
      }
    }
    return false;
  }

  // ---------------------------------------------------------------------------
  // Mode-aware stats and deletion
  // ---------------------------------------------------------------------------

  static Future<({int downloadedFiles, int totalBytes})> getSurahStorageStats(
    ReciterInfoModel reciter,
    SurahInfoModel surah, {
    AudioPlaybackMode? mode,
  }) async {
    if (kIsWeb) return (downloadedFiles: 0, totalBytes: 0);
    await ensureApplicationDataPath();
    final effectiveMode = mode ?? ReciterCubit.currentPlaybackMode;

    if (effectiveMode == AudioPlaybackMode.continuous &&
        reciter.supportsContinuous) {
      final filePath = getExpectedContinuousSurahFile(
        surahNumber: surah.id,
        reciter: reciter,
      );
      if (filePath == null) return (downloadedFiles: 0, totalBytes: 0);
      final file = File(filePath);
      try {
        if (await file.exists()) {
          final len = await file.length();
          if (len > 0) {
            return (downloadedFiles: 1, totalBytes: len);
          }
        }
      } catch (_) {}
      return (downloadedFiles: 0, totalBytes: 0);
    }

    final String? path = getExpectedSurahDirectoryLocation(
      surahInfoModel: surah,
      reciterInfoModel: reciter,
    );
    if (path == null) return (downloadedFiles: 0, totalBytes: 0);

    final dir = Directory(path);
    if (!await dir.exists()) return (downloadedFiles: 0, totalBytes: 0);

    int count = 0;
    int totalBytes = 0;
    try {
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is File && entity.path.toLowerCase().endsWith(".mp3")) {
          try {
            final len = await entity.length();
            if (len > 0) {
              count++;
              totalBytes += len;
            }
          } catch (_) {}
        }
      }
    } catch (_) {}
    return (downloadedFiles: count, totalBytes: totalBytes);
  }

  static bool isSurahComplete({
    required SurahInfoModel surah,
    required int downloadedFiles,
    required ReciterInfoModel reciter,
    AudioPlaybackMode? mode,
  }) {
    final effectiveMode = mode ?? ReciterCubit.currentPlaybackMode;
    if (effectiveMode == AudioPlaybackMode.continuous &&
        reciter.supportsContinuous) {
      return downloadedFiles >= 1;
    }
    return surah.versesCount > 0 && downloadedFiles >= surah.versesCount;
  }

  static Future<void> deleteSurahDownloads(
    ReciterInfoModel reciter,
    SurahInfoModel surah, {
    AudioPlaybackMode? mode,
  }) async {
    if (kIsWeb) return;
    await ensureApplicationDataPath();
    final effectiveMode = mode ?? ReciterCubit.currentPlaybackMode;

    if (effectiveMode == AudioPlaybackMode.continuous &&
        reciter.supportsContinuous) {
      final path = getExpectedContinuousSurahFile(
        surahNumber: surah.id,
        reciter: reciter,
      );
      if (path != null) {
        final f = File(path);
        if (await f.exists()) {
          await f.delete();
        }
      }
      return;
    }

    final path = getExpectedSurahDirectoryLocation(
      surahInfoModel: surah,
      reciterInfoModel: reciter,
    );
    if (path != null) {
      final dir = Directory(path);
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }
  }

  static Future<void> deleteReciterDownloads(
    ReciterInfoModel reciter, {
    AudioPlaybackMode? mode,
  }) async {
    if (kIsWeb) return;
    await ensureApplicationDataPath();
    final effectiveMode = mode ?? ReciterCubit.currentPlaybackMode;

    if (effectiveMode == AudioPlaybackMode.continuous &&
        reciter.supportsContinuous) {
      final path = getExpectedContinuousReciterDirectory(reciter);
      if (path != null) {
        final dir = Directory(path);
        if (await dir.exists()) {
          await dir.delete(recursive: true);
        }
      }
      return;
    }

    final path = getExpectedReciterDirectoryLocation(reciterInfoModel: reciter);
    if (path != null) {
      final dir = Directory(path);
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }
  }

  /// Calculates total bytes of legacy ayah-by-ayah `.mp3` downloads across all
  /// reciters so users can optionally clean them up from Audio Settings.
  static Future<({int fileCount, int totalBytes})>
  getLegacyAyahDownloadsStats() async {
    if (kIsWeb) return (fileCount: 0, totalBytes: 0);
    await ensureApplicationDataPath();
    final basePath = platform_services.applicationDataPath;
    if (basePath == null) return (fileCount: 0, totalBytes: 0);

    final dir = Directory(p.join(basePath, "recitations"));
    if (!await dir.exists()) return (fileCount: 0, totalBytes: 0);

    int count = 0;
    int bytes = 0;
    try {
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          try {
            bytes += await entity.length();
            count++;
          } catch (_) {}
        }
      }
    } catch (_) {}
    return (fileCount: count, totalBytes: bytes);
  }

  static Future<void> deleteAllLegacyAyahDownloads() async {
    if (kIsWeb) return;
    await ensureApplicationDataPath();
    final basePath = platform_services.applicationDataPath;
    if (basePath == null) return;
    final dir = Directory(p.join(basePath, "recitations"));
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  static String formatAudioStorageBytes(int bytes) {
    if (bytes <= 0) return "0 B";
    if (bytes < 1024) return "$bytes B";
    if (bytes < 1024 * 1024) {
      return "${(bytes / 1024).toStringAsFixed(1)} KB";
    }
    if (bytes < 1024 * 1024 * 1024) {
      return "${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB";
    }
    return "${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB";
  }
}
