import "dart:async";
import "dart:developer";

import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/data/resources/recitations.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/segmented_resources_manager.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:injectable/injectable.dart";

/// Unified cubit managing the active Quran reciter across both the Audio Tab
/// and the Quran Reader, supporting Hybrid Mode (Continuous R2 vs Ayah-by-Ayah).
@lazySingleton
class ReciterCubit extends Cubit<ReciterInfoModel> {
  static const String selectedReciterHiveKey = "last_selected_reciter";
  static const String selectedContinuousReciterKey =
      "last_selected_reciter_continuous";
  static const String selectedAyahReciterKey = "last_selected_reciter_ayah";
  static const String audioModeHiveKey = "audio_playback_mode";
  static const String continuousMigrationDoneKey =
      "continuous_audio_migrated_v1";

  int _segmentRequestToken = 0;

  ReciterCubit() : super(_loadInitialReciter());

  static AudioPlaybackMode get currentPlaybackMode {
    if (!Hive.isBoxOpen("user")) return AudioPlaybackMode.continuous;
    return AudioPlaybackMode.fromStorage(
      Hive.box("user").get(
        audioModeHiveKey,
        defaultValue: AudioPlaybackMode.continuous.name,
      ),
    );
  }

  static ReciterInfoModel _normalize(
    ReciterInfoModel model, {
    AudioPlaybackMode? mode,
  }) {
    final effectiveMode = mode ?? currentPlaybackMode;
    final normalizedLink = model.normalizedLink;
    var catalogMatch = availableRecitations
        .cast<ReciterInfoModel?>()
        .firstWhere(
          (r) => r != null && r.normalizedLink == normalizedLink,
          orElse: () => null,
        );
    catalogMatch ??= availableRecitations.cast<ReciterInfoModel?>().firstWhere(
      (r) =>
          r != null &&
          r.name == model.name &&
          (r.style ?? "Murattal") == (model.style ?? "Murattal"),
      orElse: () => null,
    );
    final merged = catalogMatch != null
        ? model.copyWith(
            link: catalogMatch.link,
            segmentsUrl: model.segmentsUrl ?? catalogMatch.segmentsUrl,
            style: model.style ?? catalogMatch.style,
            continuousSlug: catalogMatch.continuousSlug,
            continuousAudioUrl: catalogMatch.continuousAudioUrl,
            surahSegmentsUrl: catalogMatch.surahSegmentsUrl,
            surahsMetaUrl: catalogMatch.surahsMetaUrl,
          )
        : model;

    return merged.copyWith(
      supportWordSegmentation: merged.hasWordSegmentsForMode(effectiveMode),
      isDownloading: false,
    );
  }

  static ReciterInfoModel _loadInitialReciter() {
    if (Hive.isBoxOpen("user")) {
      final userBox = Hive.box("user");
      // One-time migration on update: preserve legacy reciter under
      // selectedAyahReciterKey and default users to Continuous Mode on R2.
      if (userBox.get(continuousMigrationDoneKey) != true) {
        final legacyRaw = userBox.get(selectedReciterHiveKey);
        if (legacyRaw is Map && !userBox.containsKey(selectedAyahReciterKey)) {
          userBox.put(selectedAyahReciterKey, legacyRaw);
        }
        userBox.put(audioModeHiveKey, AudioPlaybackMode.continuous.name);
        userBox.put(continuousMigrationDoneKey, true);
        final defaultReciter = _normalize(
          continuousRecitations.isNotEmpty
              ? continuousRecitations.first
              : ReciterInfoModel.fromMap(recitationsInfoList.first),
          mode: AudioPlaybackMode.continuous,
        );
        userBox.put(selectedContinuousReciterKey, defaultReciter.toMap());
        userBox.put(selectedReciterHiveKey, defaultReciter.toMap());
        return defaultReciter;
      }

      final mode = currentPlaybackMode;
      final modeKey = mode == AudioPlaybackMode.continuous
          ? selectedContinuousReciterKey
          : selectedAyahReciterKey;
      final raw = userBox.get(modeKey) ?? userBox.get(selectedReciterHiveKey);
      if (raw is Map) {
        try {
          return _normalize(
            ReciterInfoModel.fromMap(Map<String, dynamic>.from(raw)),
            mode: mode,
          );
        } catch (e) {
          log(
            "Invalid saved reciter in Hive, falling back: $e",
            name: "ReciterCubit",
          );
        }
      }
    }
    final openSegmentsReciter =
        SegmentedResourcesManager.getOpenSegmentsReciter();
    if (openSegmentsReciter != null) {
      return _normalize(openSegmentsReciter);
    }
    return _normalize(ReciterInfoModel.fromMap(recitationsInfoList.first));
  }

  void _saveSelection(ReciterInfoModel reciter, {AudioPlaybackMode? mode}) {
    if (!Hive.isBoxOpen("user")) return;
    final userBox = Hive.box("user");
    final effectiveMode = mode ?? currentPlaybackMode;
    final modeKey = effectiveMode == AudioPlaybackMode.continuous
        ? selectedContinuousReciterKey
        : selectedAyahReciterKey;
    final map = reciter.toMap();
    userBox.put(modeKey, map);
    userBox.put(selectedReciterHiveKey, map);
  }

  /// Switches between Continuous R2 and Ayah-by-Ayah EveryAyah mode,
  /// restoring each mode's saved reciter and loading its word segments.
  Future<void> switchPlaybackMode(AudioPlaybackMode targetMode) async {
    if (!Hive.isBoxOpen("user")) {
      await Hive.openBox("user");
    }
    final userBox = Hive.box("user");
    final prevMode = currentPlaybackMode;
    if (prevMode != targetMode) {
      _saveSelection(state, mode: prevMode);
    }
    await userBox.put(audioModeHiveKey, targetMode.name);

    final modeKey = targetMode == AudioPlaybackMode.continuous
        ? selectedContinuousReciterKey
        : selectedAyahReciterKey;
    final savedRaw = userBox.get(modeKey);
    ReciterInfoModel nextReciter;
    if (savedRaw is Map) {
      try {
        nextReciter = _normalize(
          ReciterInfoModel.fromMap(Map<String, dynamic>.from(savedRaw)),
          mode: targetMode,
        );
      } catch (_) {
        nextReciter = _defaultForMode(targetMode);
      }
    } else {
      nextReciter = _defaultForMode(targetMode);
    }
    await changeReciter(nextReciter, modeOverride: targetMode);
  }

  static ReciterInfoModel? getSavedAyahByAyahReciter() {
    if (!Hive.isBoxOpen("user")) return null;
    final userBox = Hive.box("user");
    final raw =
        userBox.get(selectedAyahReciterKey) ??
        userBox.get(selectedReciterHiveKey);
    if (raw is! Map) return null;
    try {
      return _normalize(
        ReciterInfoModel.fromMap(Map<String, dynamic>.from(raw)),
        mode: AudioPlaybackMode.ayahByAyah,
      );
    } catch (_) {
      return null;
    }
  }

  static ReciterInfoModel _defaultForMode(AudioPlaybackMode mode) {
    if (mode == AudioPlaybackMode.continuous &&
        continuousRecitations.isNotEmpty) {
      return _normalize(continuousRecitations.first, mode: mode);
    }
    return _normalize(
      ReciterInfoModel.fromMap(recitationsInfoList.first),
      mode: mode,
    );
  }

  /// Selects [reciter] as the active reciter across the entire app.
  Future<bool> changeReciter(
    ReciterInfoModel reciter, {
    AudioPlaybackMode? modeOverride,
  }) async {
    final mode = modeOverride ?? currentPlaybackMode;
    final normalized = _normalize(reciter, mode: mode);
    final token = ++_segmentRequestToken;

    _saveSelection(normalized, mode: mode);
    SegmentedResourcesManager.segmentsCache.clear();
    await AudioPlayerManager.invalidateIfReciterMismatch(
      normalized,
      mode: mode,
    );

    final url = normalized.activeSegmentsUrl(mode);
    if (url == null || url.isEmpty) {
      emit(normalized);
      await SegmentedResourcesManager.clearActiveBox();
      return true;
    }

    final boxName = SegmentedResourcesManager.praseStringToBoxName(url);

    if (await SegmentedResourcesManager.isAlreadyDownloaded(url)) {
      await SegmentedResourcesManager.changeSelectedBox(boxName);
      unawaited(SegmentedResourcesManager.ensureSurahsMetaLoaded(normalized));
      if (!isClosed && token == _segmentRequestToken) {
        emit(normalized.copyWith(isDownloading: false));
      }
      return true;
    }

    emit(normalized.copyWith(isDownloading: true));
    bool downloadSuccess = false;
    try {
      downloadSuccess = await SegmentedResourcesManager.downloadResources(
        null,
        url,
        reciterMeta: normalized,
      );
      if (!downloadSuccess) {
        await SegmentedResourcesManager.clearActiveBox();
      }
    } catch (e) {
      log(
        "Error loading segments for ${normalized.name}: $e",
        name: "ReciterCubit",
      );
      await SegmentedResourcesManager.clearActiveBox();
      downloadSuccess = false;
    } finally {
      if (!isClosed && token == _segmentRequestToken) {
        emit(normalized.copyWith(isDownloading: false));
      }
    }
    return downloadSuccess;
  }

  /// Opens or downloads the segment timing box matching [continuous] for
  /// [reciter] during active playback (including Ayah-by-Ayah fallback).
  Future<bool> ensureSegmentsForPlayback(
    ReciterInfoModel reciter, {
    required bool continuous,
  }) async {
    final targetMode = continuous
        ? AudioPlaybackMode.continuous
        : AudioPlaybackMode.ayahByAyah;
    final url = reciter.activeSegmentsUrl(targetMode);
    if (url == null || url.isEmpty) return false;
    if (SegmentedResourcesManager.isBoxLoadedForUrl(url)) {
      if (continuous) {
        unawaited(SegmentedResourcesManager.ensureSurahsMetaLoaded(reciter));
      }
      return true;
    }

    final token = ++_segmentRequestToken;
    if (await SegmentedResourcesManager.isAlreadyDownloaded(url)) {
      await SegmentedResourcesManager.changeSelectedBox(
        SegmentedResourcesManager.praseStringToBoxName(url),
      );
      if (continuous) {
        unawaited(SegmentedResourcesManager.ensureSurahsMetaLoaded(reciter));
      }
      if (!isClosed && token == _segmentRequestToken) {
        // Brief state pulse so listeners rebuild once the box switches.
        emit(state.copyWith(isDownloading: true));
        emit(
          state.copyWith(
            supportWordSegmentation: true,
            isDownloading: false,
          ),
        );
      }
      return true;
    }

    if (!isClosed) emit(state.copyWith(isDownloading: true));
    bool ok = false;
    try {
      ok = await SegmentedResourcesManager.downloadResources(
        null,
        url,
        reciterMeta: reciter,
      );
    } catch (_) {
      ok = false;
    } finally {
      if (!isClosed && token == _segmentRequestToken) {
        emit(
          state.copyWith(
            supportWordSegmentation: ok
                ? true
                : state.hasWordSegmentsForMode(targetMode),
            isDownloading: false,
          ),
        );
      }
    }
    return ok;
  }

  /// Ensures segment timings are opened or downloaded for the current reciter.
  /// Returns `true` when timings are ready (or not needed by the reciter).
  Future<bool> ensureActiveSegmentsReady() async {
    final current = state;
    final mode = currentPlaybackMode;
    final url = current.activeSegmentsUrl(mode);
    if (url == null || url.isEmpty) {
      await SegmentedResourcesManager.clearActiveBox();
      return true;
    }
    if (SegmentedResourcesManager.isBoxLoadedForUrl(url)) {
      unawaited(SegmentedResourcesManager.ensureSurahsMetaLoaded(current));
      return true;
    }

    if (await SegmentedResourcesManager.isAlreadyDownloaded(url)) {
      await SegmentedResourcesManager.changeSelectedBox(
        SegmentedResourcesManager.praseStringToBoxName(url),
      );
      unawaited(SegmentedResourcesManager.ensureSurahsMetaLoaded(current));
      if (!isClosed) emit(current.copyWith(isDownloading: false));
      return true;
    }
    return changeReciter(current, modeOverride: mode);
  }

  /// Returns word timing tuples for [ayahKey] only when the active playback
  /// mode's reciter supports word-by-word segmentation and has its box loaded.
  List<List>? getAyahSegments(
    String ayahKey, {
    AudioPlaybackMode? modeOverride,
  }) {
    final mode = modeOverride ?? AudioPlayerManager.effectiveSegmentPlaybackMode;
    final url = state.activeSegmentsUrl(mode);
    if (url == null || url.isEmpty) return null;
    if (!SegmentedResourcesManager.isBoxLoadedForUrl(url)) {
      return null;
    }
    final segments = SegmentedResourcesManager.getAyahSegments(ayahKey);
    return segments == null ? null : List<List>.from(segments);
  }

  /// Reloads persisted selection (e.g., after Cloud Sync completes).
  Future<void> reload() async {
    final loaded = _loadInitialReciter();
    emit(loaded);
    if (loaded.hasWordSegmentsForMode(currentPlaybackMode)) {
      await ensureActiveSegmentsReady();
    } else {
      await SegmentedResourcesManager.clearActiveBox();
    }
  }

  /// Resets to the default reciter (e.g., after full app reset).
  Future<void> reset() async {
    _segmentRequestToken++;
    final fallback = _defaultForMode(currentPlaybackMode);
    await SegmentedResourcesManager.clearActiveBox();
    if (!isClosed) {
      emit(fallback);
    }
  }
}
