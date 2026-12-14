import "dart:math" as math;

import "package:al_quran_v3/src/core/audio/audio_session_coordinator.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_surah.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_storage_helper.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_loop_cubit.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/segmented_resources_manager.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:flutter/widgets.dart";
import "package:just_audio/just_audio.dart";

/// Metadata for each source entry inside a continuous or clipped playlist.
class ContinuousSourceItem {
  final AudioSource source;
  final int surahNumber;
  final int clipStartMs;
  final String? fixedAyahKey;

  const ContinuousSourceItem({
    required this.source,
    required this.surahNumber,
    required this.clipStartMs,
    this.fixedAyahKey,
  });

  bool get isClippedPerAyah => fixedAyahKey != null;
}

class ContinuousPlaylistPlan {
  final List<ContinuousSourceItem> items;
  final int initialIndex;
  final Duration initialPosition;
  final bool usesPerAyahClips;

  const ContinuousPlaylistPlan({
    required this.items,
    required this.initialIndex,
    required this.initialPosition,
    required this.usesPerAyahClips,
  });
}

/// Builds `just_audio` [AudioSource] plans and resolves live surah/ayah
/// positions for R2-hosted Continuous Surah `.m4a` playback.
class ContinuousPlaybackEngine {
  ContinuousPlaybackEngine._();

  static MediaItemMetadata _buildMetadata(
    BuildContext context, {
    required int surahId,
    required ReciterInfoModel reciter,
    String? titleOverride,
    int? ayahNumber,
  }) {
    final surahTitle = getSurahName(context, surahId);
    final album = (reciter.style != null && reciter.style!.trim().isNotEmpty)
        ? "${reciter.name} (${reciter.style})"
        : reciter.name;
    final Uri? artUri = (reciter.img != null && reciter.img!.isNotEmpty)
        ? Uri.tryParse(reciter.img!)
        : null;
    return MediaItemMetadata(
      title: titleOverride ?? surahTitle,
      album: album,
      artist: reciter.name,
      artUri: artUri,
      extras: {
        "surahId": surahId,
        "ayahNumber": ?ayahNumber,
        "reciterName": reciter.name,
        "continuous": true,
      },
    );
  }

  static Future<UriAudioSource> _buildUriAudioSourceForClipping({
    required int surahNumber,
    required ReciterInfoModel reciter,
    required String id,
    required MediaItemMetadata meta,
  }) async {
    final localPath = await AudioStorageHelper.getCachedContinuousSurahPath(
      surahNumber: surahNumber,
      reciter: reciter,
    );
    final tag = AudioSessionCoordinator.buildMediaItem(
      id: id,
      title: meta.title,
      album: meta.album,
      artist: meta.artist,
      displaySubtitle: reciter.name,
      artUri: meta.artUri,
      extras: meta.extras,
    );
    if (localPath != null) {
      return AudioSource.file(localPath, tag: tag);
    }
    final url = ContinuousAudioConfig.surahAudioUrl(
      reciter.continuousSlug!,
      surahNumber,
    );
    return AudioSource.uri(Uri.parse(url), tag: tag);
  }

  static Future<AudioSource> _buildFullSurahSource({
    required int surahNumber,
    required ReciterInfoModel reciter,
    required String id,
    required MediaItemMetadata meta,
  }) async {
    final localPath = await AudioStorageHelper.getCachedContinuousSurahPath(
      surahNumber: surahNumber,
      reciter: reciter,
    );
    if (localPath != null) {
      return AudioSessionCoordinator.fileSource(
        localPath,
        id: id,
        title: meta.title,
        album: meta.album,
        artist: meta.artist,
        displaySubtitle: reciter.name,
        artUri: meta.artUri,
        extras: meta.extras,
      );
    }
    final url = ContinuousAudioConfig.surahAudioUrl(
      reciter.continuousSlug!,
      surahNumber,
    );
    return AudioSessionCoordinator.uriSource(
      Uri.parse(url),
      id: id,
      title: meta.title,
      album: meta.album,
      artist: meta.artist,
      displaySubtitle: reciter.name,
      artUri: meta.artUri,
      extras: meta.extras,
      useCache: AudioSessionCoordinator.supportsLockCaching,
    );
  }

  /// Builds a single-ayah [ClippingAudioSource] from the surah `.m4a` file.
  static Future<ContinuousSourceItem?> buildSingleAyahClip(
    BuildContext context, {
    required String ayahKey,
    required ReciterInfoModel reciter,
  }) async {
    final timing = SegmentedResourcesManager.getSurahAyahTiming(ayahKey);
    if (timing == null) return null;

    final meta = _buildMetadata(
      context,
      surahId: timing.surahNumber,
      reciter: reciter,
      titleOverride: "${getSurahName(context, timing.surahNumber)} • Ayah ${timing.ayahNumber}",
      ayahNumber: timing.ayahNumber,
    );
    final baseSource = await _buildUriAudioSourceForClipping(
      surahNumber: timing.surahNumber,
      reciter: reciter,
      id: "clip:$ayahKey",
      meta: meta,
    );
    final tag = AudioSessionCoordinator.buildMediaItem(
      id: ayahKey,
      title: meta.title,
      album: meta.album,
      artist: meta.artist,
      displaySubtitle: reciter.name,
      artUri: meta.artUri,
      extras: {...meta.extras, "ayahKey": ayahKey},
    );
    final clip = ClippingAudioSource(
      child: baseSource,
      start: Duration(milliseconds: timing.startMs),
      end: Duration(milliseconds: timing.endMs),
      tag: tag,
    );
    return ContinuousSourceItem(
      source: clip,
      surahNumber: timing.surahNumber,
      clipStartMs: timing.startMs,
      fixedAyahKey: ayahKey,
    );
  }

  /// Builds a continuous playlist plan for [uniqueAyahList] starting at
  /// [initialUniqueIndex].
  ///
  /// - When [loopState.isRangeActive] (Hifz/range repetition) or when the range
  ///   is a small partial slice, builds exact [ClippingAudioSource] entries so
  ///   per-ayah repeat, inter-ayah pause, and range cycle counting remain exact.
  /// - Otherwise builds gapless surah-level `.m4a` sources with an initial seek
  ///   offset into the starting ayah (or `0 ms` if starting at Ayah 1 with
  ///   [includeSurahPreamble]).
  static Future<ContinuousPlaylistPlan?> buildPlaylistPlan(
    BuildContext context, {
    required List<String> uniqueAyahList,
    required int initialUniqueIndex,
    required ReciterInfoModel reciter,
    required AudioLoopState loopState,
    required bool includeSurahPreamble,
    Duration? explicitInitialPosition,
  }) async {
    if (uniqueAyahList.isEmpty || !reciter.supportsContinuous) return null;

    final int safeIndex = initialUniqueIndex.clamp(0, uniqueAyahList.length - 1);
    final int perAyahRepeat =
        (loopState.isRangeActive && loopState.repeatEachAyah > 1)
        ? loopState.repeatEachAyah
        : 1;

    // Hifz Range Mode: use per-ayah ClippingAudioSource items so every
    // existing repeat/pause/cycle mechanic works identically.
    if (loopState.isRangeActive) {
      final List<ContinuousSourceItem> clipItems = [];
      for (final ayahKey in uniqueAyahList) {
        final timing = SegmentedResourcesManager.getSurahAyahTiming(ayahKey);
        if (timing == null) return null;

        final meta = _buildMetadata(
          context,
          surahId: timing.surahNumber,
          reciter: reciter,
          titleOverride:
              "${getSurahName(context, timing.surahNumber)} • Ayah ${timing.ayahNumber}",
          ayahNumber: timing.ayahNumber,
        );
        for (int r = 0; r < perAyahRepeat; r++) {
          final id = perAyahRepeat > 1 ? "$ayahKey#r$r" : ayahKey;
          final base = await _buildUriAudioSourceForClipping(
            surahNumber: timing.surahNumber,
            reciter: reciter,
            id: "base:$id",
            meta: meta,
          );
          final tag = AudioSessionCoordinator.buildMediaItem(
            id: id,
            title: meta.title,
            album: meta.album,
            artist: meta.artist,
            displaySubtitle: reciter.name,
            artUri: meta.artUri,
            extras: {...meta.extras, "ayahKey": ayahKey},
          );
          clipItems.add(
            ContinuousSourceItem(
              source: ClippingAudioSource(
                child: base,
                start: Duration(milliseconds: timing.startMs),
                end: Duration(milliseconds: timing.endMs),
                tag: tag,
              ),
              surahNumber: timing.surahNumber,
              clipStartMs: timing.startMs,
              fixedAyahKey: ayahKey,
            ),
          );
        }
      }
      return ContinuousPlaylistPlan(
        items: clipItems,
        initialIndex: safeIndex * perAyahRepeat,
        initialPosition: Duration.zero,
        usesPerAyahClips: true,
      );
    }

    // Standard Continuous Mode: group uniqueAyahList into surah runs.
    final List<({int surah, int firstAyah, int lastAyah})> surahRuns = [];
    for (final key in uniqueAyahList) {
      final parts = key.split(":");
      final s = int.tryParse(parts.first) ?? 1;
      final a = int.tryParse(parts.last) ?? 1;
      if (surahRuns.isEmpty || surahRuns.last.surah != s) {
        surahRuns.add((surah: s, firstAyah: a, lastAyah: a));
      } else {
        final prev = surahRuns.last;
        surahRuns[surahRuns.length - 1] = (
          surah: s,
          firstAyah: prev.firstAyah,
          lastAyah: a,
        );
      }
    }

    final initialKey = uniqueAyahList[safeIndex];
    final initialParts = initialKey.split(":");
    final int initialSurah = int.tryParse(initialParts.first) ?? 1;
    final int initialAyahNum = int.tryParse(initialParts.last) ?? 1;

    final List<ContinuousSourceItem> items = [];
    int startSourceIndex = 0;
    Duration startOffset = Duration.zero;

    for (int i = 0; i < surahRuns.length; i++) {
      final run = surahRuns[i];
      final rawMeta = metaDataSurah["${run.surah}"];
      final versesCount = rawMeta != null
          ? SurahInfoModel.fromMap(Map<String, dynamic>.from(rawMeta)).versesCount
          : run.lastAyah;

      final firstTiming = SegmentedResourcesManager.getSurahAyahTiming(
        "${run.surah}:${run.firstAyah}",
      );
      final lastTiming = SegmentedResourcesManager.getSurahAyahTiming(
        "${run.surah}:${run.lastAyah}",
      );
      if (firstTiming == null || lastTiming == null) return null;

      final bool isFullSurah =
          run.firstAyah == 1 && run.lastAyah >= versesCount;
      final meta = _buildMetadata(
        context,
        surahId: run.surah,
        reciter: reciter,
      );

      if (isFullSurah || run.lastAyah >= versesCount) {
        final source = await _buildFullSurahSource(
          surahNumber: run.surah,
          reciter: reciter,
          id: "surah:${reciter.continuousSlug}:${run.surah}",
          meta: meta,
        );
        items.add(
          ContinuousSourceItem(
            source: source,
            surahNumber: run.surah,
            clipStartMs: 0,
          ),
        );
      } else {
        // Partial surah slice (e.g., page-scoped playback): clip exact span
        // [startMs, endMs] so playback terminates cleanly at lastAyah.
        final int sliceStartMs =
            (run.firstAyah == 1 && includeSurahPreamble) ? 0 : firstTiming.startMs;
        final uriChild = await _buildUriAudioSourceForClipping(
          surahNumber: run.surah,
          reciter: reciter,
          id: "surah_slice:${reciter.continuousSlug}:${run.surah}:${run.firstAyah}-${run.lastAyah}",
          meta: meta,
        );
        final tag = AudioSessionCoordinator.buildMediaItem(
          id: "surah_slice:${run.surah}:${run.firstAyah}-${run.lastAyah}",
          title: meta.title,
          album: meta.album,
          artist: meta.artist,
          displaySubtitle: reciter.name,
          artUri: meta.artUri,
          extras: meta.extras,
        );
        items.add(
          ContinuousSourceItem(
            source: ClippingAudioSource(
              child: uriChild,
              start: Duration(milliseconds: sliceStartMs),
              end: Duration(milliseconds: lastTiming.endMs),
              tag: tag,
            ),
            surahNumber: run.surah,
            clipStartMs: sliceStartMs,
          ),
        );
      }

      if (run.surah == initialSurah) {
        startSourceIndex = i;
        final clipStart = items.last.clipStartMs;
        if (explicitInitialPosition != null) {
          final targetMs = math.max(
            0,
            explicitInitialPosition.inMilliseconds - clipStart,
          );
          startOffset = Duration(milliseconds: targetMs);
        } else if (initialAyahNum == 1 && includeSurahPreamble) {
          startOffset = Duration.zero;
        } else {
          final initTiming = SegmentedResourcesManager.getSurahAyahTiming(
            initialKey,
          );
          if (initTiming != null) {
            final targetMs = math.max(0, initTiming.startMs - clipStart);
            startOffset = Duration(milliseconds: targetMs);
          }
        }
      }
    }

    return ContinuousPlaylistPlan(
      items: items,
      initialIndex: startSourceIndex,
      initialPosition: startOffset,
      usesPerAyahClips: false,
    );
  }
}

class MediaItemMetadata {
  final String title;
  final String album;
  final String artist;
  final Uri? artUri;
  final Map<String, dynamic> extras;

  const MediaItemMetadata({
    required this.title,
    required this.album,
    required this.artist,
    required this.artUri,
    required this.extras,
  });
}
