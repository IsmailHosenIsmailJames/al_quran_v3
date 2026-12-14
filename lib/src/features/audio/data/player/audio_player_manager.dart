import "dart:async";
import "dart:developer";
import "dart:math" as math;

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/audio/audio_session_coordinator.dart";
import "package:al_quran_v3/src/core/audio/background_audio_helper.dart";
import "package:al_quran_v3/src/core/audio/quran_audio_handler.dart";
import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_surah.dart";
import "package:al_quran_v3/src/core/utils/navigator_key.dart";
import "package:al_quran_v3/src/features/audio/data/models/audio_player_position_model.dart";
import "package:al_quran_v3/src/features/audio/data/models/ayahkey_management_model.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_download_manager.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_storage_helper.dart";
import "package:al_quran_v3/src/features/audio/data/player/continuous_playback_engine.dart";
import "package:al_quran_v3/src/features/audio/data/player/playback_resume_store.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/domain/utils/segment_highlight_helper.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_download_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_loop_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_sleep_timer_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_ui_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/ayah_key_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/player_position_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/player_state_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/screens/audio_download_screen.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_script_function.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/segmented_resources_manager.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/gen_ayahs_key.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/word_playing_state_cubit.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:hive_ce/hive.dart";
import "package:just_audio/just_audio.dart";
import "package:material_ui/material_ui.dart";

/// Central coordinator for Quran audio playback across both Hybrid modes:
/// - **Continuous Surah Mode** (`.m4a` + `surah_segments.json.txt` on Cloudflare R2)
/// - **Ayah-by-Ayah Mode** (`.mp3` per ayah on EveryAyah/Quran.com)
///
/// Storage & path logic lives in [AudioStorageHelper], downloads in
/// [AudioDownloadManager], resume persistence in [PlaybackResumeStore], and
/// continuous source planning in [ContinuousPlaybackEngine].
class AudioPlayerManager {
  static const String _ownerId = "quran";

  static bool isListening = false;
  static bool isWordPlaying = false;

  static AudioPlayer? _audioPlayer;
  static AudioPlayer get audioPlayer => _audioPlayer ??= AudioPlayer(
    handleInterruptions: !QuranAudioHandler.isSupportedPlatform,
    handleAudioSessionActivation: !QuranAudioHandler.isSupportedPlatform,
  );
  static bool get hasActivePlayer =>
      _audioPlayer != null && _audioPlayer!.audioSource != null;

  // Forwarding getters & methods for download/storage compatibility
  static String? get lastDownloadError => AudioDownloadManager.lastDownloadError;
  static bool get lastDownloadCancelled =>
      AudioDownloadManager.lastDownloadCancelled;
  static bool get isBulkDownloading => AudioDownloadManager.isBulkDownloading;
  static int get bulkCompletedSurahs =>
      AudioDownloadManager.bulkCompletedSurahs;
  static int get bulkTotalSurahs => AudioDownloadManager.bulkTotalSurahs;

  static String reciterStorageKey(
    ReciterInfoModel reciter, {
    AudioPlaybackMode? mode,
  }) => AudioStorageHelper.reciterStorageKey(reciter, mode: mode);

  static String formatAudioStorageBytes(int bytes) =>
      AudioStorageHelper.formatAudioStorageBytes(bytes);

  static String? getExpectedSurahDirectoryLocation({
    required SurahInfoModel surahInfoModel,
    required ReciterInfoModel reciterInfoModel,
  }) => AudioStorageHelper.getExpectedSurahDirectoryLocation(
    surahInfoModel: surahInfoModel,
    reciterInfoModel: reciterInfoModel,
  );

  static Future<({int downloadedFiles, int totalBytes})> getSurahStorageStats(
    ReciterInfoModel reciter,
    SurahInfoModel surah, {
    AudioPlaybackMode? mode,
  }) => AudioStorageHelper.getSurahStorageStats(reciter, surah, mode: mode);

  static Future<int> getFilesCount(
    ReciterInfoModel reciter,
    SurahInfoModel surah,
  ) async {
    final stats = await AudioStorageHelper.getSurahStorageStats(reciter, surah);
    return stats.downloadedFiles;
  }

  static Future<void> deleteReciterDownloads(
    ReciterInfoModel reciter, {
    AudioPlaybackMode? mode,
  }) => AudioStorageHelper.deleteReciterDownloads(reciter, mode: mode);

  static void cancelDownload() => AudioDownloadManager.cancelDownload();

  static Future<bool> downloadSurah({
    required SurahInfoModel surahInfoModel,
    required ReciterInfoModel reciterInfoModel,
    required AudioDownloadCubit audioDownloadCubit,
    AudioPlaybackMode? modeOverride,
  }) => AudioDownloadManager.downloadSurah(
    surahInfoModel: surahInfoModel,
    reciterInfoModel: reciterInfoModel,
    audioDownloadCubit: audioDownloadCubit,
    modeOverride: modeOverride,
  );

  static Future<({int completed, int failed, bool cancelled})>
  downloadAllSurahs({
    required List<SurahInfoModel> surahs,
    required ReciterInfoModel reciterInfoModel,
    required AudioDownloadCubit audioDownloadCubit,
    AudioPlaybackMode? modeOverride,
    void Function(int surahId, int downloadedCount, int bytes)? onSurahFinished,
  }) => AudioDownloadManager.downloadAllSurahs(
    surahs: surahs,
    reciterInfoModel: reciterInfoModel,
    audioDownloadCubit: audioDownloadCubit,
    modeOverride: modeOverride,
    onSurahFinished: onSurahFinished,
  );

  // Active playback state & subscriptions
  static StreamSubscription? positionStream;
  static StreamSubscription? errorStream;
  static StreamSubscription? playerEventStream;
  static StreamSubscription? processingStateStream;
  static StreamSubscription? durationStream;
  static StreamSubscription? bufferedPositionStream;
  static StreamSubscription? currentIndexStream;
  static StreamSubscription? _wordPlayerSub;

  static int? _lastStreamIndex;
  static bool _isManualSeek = false;
  static int _playbackRequestId = 0;
  static List<String> _playlistAyahKeys = const [];
  static List<String> _uniqueAyahKeys = const [];
  static String? _currentAyahKey;
  static double _currentPlaybackSpeed = 1.0;
  static Timer? _pauseBetweenTimer;
  static DateTime? _lastErrorShownAt;
  static VoidCallback? _lastRetryAction;

  // Continuous-mode session state
  static bool _isContinuousSession = false;
  static bool _continuousUsesPerAyahClips = false;
  static bool _legacyHasPreambleTrack = false;
  static List<ContinuousSourceItem> _continuousSources = const [];
  static ReciterInfoModel? _activeReciter;

  static bool get isContinuousSession => _isContinuousSession;

  /// Effective playback mode for word-by-word segment lookup: follows the
  /// active player pipeline (including Ayah-by-Ayah fallback while Continuous
  /// Mode is selected) rather than stalling on a missing R2 box.
  static AudioPlaybackMode get effectiveSegmentPlaybackMode =>
      (isListening || hasActivePlayer)
          ? (_isContinuousSession
                ? AudioPlaybackMode.continuous
                : AudioPlaybackMode.ayahByAyah)
          : ReciterCubit.currentPlaybackMode;

  static AudioSessionCoordinator? _fallbackCoordinator;
  static AudioSessionCoordinator get _coordinator {
    try {
      if (getIt.isRegistered<AudioSessionCoordinator>()) {
        return getIt<AudioSessionCoordinator>();
      }
    } catch (_) {}
    return _fallbackCoordinator ??= AudioSessionCoordinator();
  }

  static Future<void> _requestNotificationPermissionIfNeeded() async {
    await BackgroundAudioHelper.ensureNotificationPermission();
  }

  static QuranAudioCallbacks _buildAudioHandlerCallbacks() {
    return QuranAudioCallbacks(
      onPlay: () async {
        final player = _audioPlayer;
        if (player == null || player.audioSource == null) return;
        _pauseBetweenTimer?.cancel();
        _pauseBetweenTimer = null;
        if (player.processingState == ProcessingState.completed) {
          _isManualSeek = true;
          await player.seek(Duration.zero, index: 0);
        }
        await QuranAudioHandler.instance?.activateAudioSession();
        await player.play();
      },
      onPause: pausePlayback,
      onStop: () => stopPlayback(hideUi: true),
      onSeek: seekToPosition,
      onSkipToPrevious: seekToPreviousAyah,
      onSkipToNext: seekToNextAyah,
      onSkipToQueueItem: (index) async {
        final player = _audioPlayer;
        if (player == null || player.audioSource == null) return;
        cancelPauseBetweenTimer();
        _isManualSeek = true;
        await player.seek(Duration.zero, index: index);
      },
      onRewind: () => seekRelative(const Duration(seconds: -5)),
      onFastForward: () => seekRelative(const Duration(seconds: 5)),
      onToggleLoop: () async {
        final ctx = navigatorKey.currentContext;
        final AudioLoopCubit? loopCubit = getIt.isRegistered<AudioLoopCubit>()
            ? getIt<AudioLoopCubit>()
            : (ctx != null && ctx.mounted ? ctx.read<AudioLoopCubit>() : null);
        if (loopCubit != null && !loopCubit.isClosed) {
          await loopCubit.toggleQuickLoopMode();
        }
      },
      onCycleSpeed: () async {
        const speeds = <double>[0.75, 1.0, 1.25, 1.5, 2.0];
        final ctx = navigatorKey.currentContext;
        final quranViewCubit = (ctx != null && ctx.mounted)
            ? ctx.read<QuranViewCubit>()
            : null;
        final double current =
            (quranViewCubit != null && !quranViewCubit.isClosed)
            ? quranViewCubit.state.playbackSpeed
            : _currentPlaybackSpeed;
        final nextIndex =
            speeds.indexWhere((s) => (s - current).abs() < 0.05) + 1;
        final nextSpeed = speeds[nextIndex >= speeds.length ? 0 : nextIndex];
        _currentPlaybackSpeed = nextSpeed;
        if (quranViewCubit != null && !quranViewCubit.isClosed) {
          quranViewCubit.setViewOptions(playbackSpeed: nextSpeed);
        } else {
          try {
            if (Hive.isBoxOpen("user")) {
              await Hive.box("user").put("playback_speed", nextSpeed);
            }
          } catch (_) {}
        }
        await setSpeed(nextSpeed);
      },
      canSkipPrevious: () {
        if (_uniqueAyahKeys.isNotEmpty && _currentAyahKey != null) {
          return _uniqueAyahKeys.indexOf(_currentAyahKey!) > 0;
        }
        final ctx = navigatorKey.currentContext;
        if (ctx == null || !ctx.mounted) return false;
        final ayahState = ctx.read<AyahKeyCubit>().state;
        return ayahState.ayahList.indexOf(ayahState.current) > 0;
      },
      canSkipNext: () {
        if (_uniqueAyahKeys.isNotEmpty && _currentAyahKey != null) {
          final idx = _uniqueAyahKeys.indexOf(_currentAyahKey!);
          return idx != -1 && idx < _uniqueAyahKeys.length - 1;
        }
        final ctx = navigatorKey.currentContext;
        if (ctx == null || !ctx.mounted) return false;
        final ayahState = ctx.read<AyahKeyCubit>().state;
        final idx = ayahState.ayahList.indexOf(ayahState.current);
        return idx != -1 && idx < ayahState.ayahList.length - 1;
      },
      loopLabel: () {
        final ctx = navigatorKey.currentContext;
        final AudioLoopCubit? loopCubit = getIt.isRegistered<AudioLoopCubit>()
            ? getIt<AudioLoopCubit>()
            : (ctx != null && ctx.mounted ? ctx.read<AudioLoopCubit>() : null);
        if (loopCubit == null || loopCubit.isClosed) return "Loop";
        final loop = loopCubit.state;
        if (loop.isRangeActive) return "Range";
        return switch (loop.loopMode) {
          LoopMode.off => "Loop: Off",
          LoopMode.all => "Loop: All",
          LoopMode.one => "Loop: One",
        };
      },
      currentSpeed: () {
        final ctx = navigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          final quranViewCubit = ctx.read<QuranViewCubit>();
          if (!quranViewCubit.isClosed) {
            return quranViewCubit.state.playbackSpeed;
          }
        }
        return _currentPlaybackSpeed;
      },
      isHifzPauseActive: () => _pauseBetweenTimer != null,
    );
  }

  static Future<void> _releaseFromCoordinator() async {
    await stopListeningAudioPlayerState(hideUi: true);
  }

  static void _cancelSubscriptions() {
    positionStream?.cancel();
    positionStream = null;
    errorStream?.cancel();
    errorStream = null;
    playerEventStream?.cancel();
    playerEventStream = null;
    processingStateStream?.cancel();
    processingStateStream = null;
    durationStream?.cancel();
    durationStream = null;
    bufferedPositionStream?.cancel();
    bufferedPositionStream = null;
    currentIndexStream?.cancel();
    currentIndexStream = null;
    _wordPlayerSub?.cancel();
    _wordPlayerSub = null;
    _pauseBetweenTimer?.cancel();
    _pauseBetweenTimer = null;
  }

  static void _showDebouncedPlaybackError(String message) {
    final now = DateTime.now();
    if (_lastErrorShownAt != null &&
        now.difference(_lastErrorShownAt!) < const Duration(seconds: 3)) {
      return;
    }
    _lastErrorShownAt = now;

    final ctx = navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      final messenger = ScaffoldMessenger.maybeOf(ctx);
      if (messenger != null) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            action: _lastRetryAction != null
                ? SnackBarAction(
                    label: "Retry",
                    onPressed: () => _lastRetryAction?.call(),
                  )
                : null,
          ),
        );
        return;
      }
    }
    Fluttertoast.showToast(msg: message);
  }

  static bool _isBenignPlayerError(Object error) {
    final msg = error.toString().toLowerCase();
    return msg.contains("abort") ||
        msg.contains("interrupted") ||
        msg.contains("cancelled") ||
        msg.contains("canceled");
  }

  static bool _isOfflineDialogOpen = false;
  static DateTime? _lastInfoNoticeAt;

  static void _showInfoNotice(String message) {
    final now = DateTime.now();
    if (_lastInfoNoticeAt != null &&
        now.difference(_lastInfoNoticeAt!) < const Duration(seconds: 4)) {
      return;
    }
    _lastInfoNoticeAt = now;
    try {
      Fluttertoast.showToast(msg: message);
    } catch (_) {}
  }

  /// Shows a popup explaining that an active internet connection is required
  /// because no cached or downloaded audio is available offline.
  static Future<void> showOfflineNoCacheDialog(
    BuildContext context, {
    required String ayahKey,
    required ReciterInfoModel reciter,
  }) async {
    if (_isOfflineDialogOpen || !context.mounted) return;
    _isOfflineDialogOpen = true;
    final int surahNum = int.tryParse(ayahKey.split(":").first) ?? 1;
    final rawMeta = metaDataSurah["$surahNum"];
    final SurahInfoModel? surahInfoModel = rawMeta != null
        ? SurahInfoModel.fromMap(Map<String, dynamic>.from(rawMeta))
        : null;

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          final l10n = AppLocalizations.of(dialogContext);
          return AlertDialog(
            key: const Key("offline_no_cache_dialog"),
            insetPadding: const EdgeInsets.all(16),
            title: const Row(
              children: [
                Icon(FluentIcons.wifi_off_24_regular),
                SizedBox(width: 10),
                Expanded(child: Text("Internet Connection Required")),
              ],
            ),
            content: const Text(
              "No cached or downloaded audio is available offline for this recitation. Please stay connected to the internet to stream or download it.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.cancel),
              ),
              if (surahInfoModel != null)
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AudioDownloadScreen(
                          initDownloadSurah: surahInfoModel,
                          reciterInfoModel: reciter,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(FluentIcons.arrow_download_24_regular),
                  label: Text(l10n.download),
                ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _lastRetryAction?.call();
                },
                child: const Text("Retry"),
              ),
            ],
          );
        },
      );
    } finally {
      _isOfflineDialogOpen = false;
    }
  }

  @visibleForTesting
  static int get currentPlaybackRequestId => _playbackRequestId;

  /// Resolves whether playback should run in Continuous R2 Mode, fall back to
  /// cached/streaming Ayah-by-Ayah mode, or abort with an offline popup dialog.
  @visibleForTesting
  static Future<
    ({
      bool shouldAbort,
      bool useContinuous,
      ReciterInfoModel reciter,
      String? infoMessage,
    })
  >
  resolvePlaybackStrategy(
    BuildContext context, {
    required ReciterInfoModel requestedReciter,
    required String targetAyahKey,
    required bool wantsContinuous,
    required int requestId,
  }) async {
    Future<void> showOffline() async {
      if (context.mounted) {
        await showOfflineNoCacheDialog(
          context,
          ayahKey: targetAyahKey,
          reciter: requestedReciter,
        );
      }
    }

    if (wantsContinuous) {
      final bool segmentsReady = await context
          .read<ReciterCubit>()
          .ensureActiveSegmentsReady();
      if (requestId != _playbackRequestId || !context.mounted) {
        return (
          shouldAbort: true,
          useContinuous: false,
          reciter: requestedReciter,
          infoMessage: null,
        );
      }

      final bool timingReady =
          segmentsReady &&
          SegmentedResourcesManager.getSurahAyahTiming(targetAyahKey) != null;
      final int surahNum = int.tryParse(targetAyahKey.split(":").first) ?? 1;

      if (timingReady) {
        final localContinuous =
            await AudioStorageHelper.getCachedContinuousSurahPath(
              surahNumber: surahNum,
              reciter: requestedReciter,
            );
        if (requestId != _playbackRequestId || !context.mounted) {
          return (
            shouldAbort: true,
            useContinuous: false,
            reciter: requestedReciter,
            infoMessage: null,
          );
        }
        if (localContinuous != null) {
          return (
            shouldAbort: false,
            useContinuous: true,
            reciter: requestedReciter,
            infoMessage: null,
          );
        }

        final bool hasInternet =
            await AudioStorageHelper.hasInternetConnection();
        if (requestId != _playbackRequestId || !context.mounted) {
          return (
            shouldAbort: true,
            useContinuous: false,
            reciter: requestedReciter,
            infoMessage: null,
          );
        }
        if (hasInternet) {
          return (
            shouldAbort: false,
            useContinuous: true,
            reciter: requestedReciter,
            infoMessage: null,
          );
        }

        // Offline without continuous .m4a cache: try legacy Ayah-by-Ayah cache.
        final legacyReciter =
            await AudioStorageHelper.findCachedLegacyAyahReciter(
              ayahKey: targetAyahKey,
              preferredReciter: requestedReciter,
              savedAyahReciter: ReciterCubit.getSavedAyahByAyahReciter(),
            );
        if (requestId != _playbackRequestId || !context.mounted) {
          return (
            shouldAbort: true,
            useContinuous: false,
            reciter: requestedReciter,
            infoMessage: null,
          );
        }
        if (legacyReciter != null) {
          return (
            shouldAbort: false,
            useContinuous: false,
            reciter: legacyReciter,
            infoMessage: "Offline mode: playing from cached audio",
          );
        }

        await showOffline();
        return (
          shouldAbort: true,
          useContinuous: false,
          reciter: requestedReciter,
          infoMessage: null,
        );
      }

      // Timestamps unavailable (e.g. just updated offline, or R2 unavailable).
      final bool hasInternet = await AudioStorageHelper.hasInternetConnection();
      if (requestId != _playbackRequestId || !context.mounted) {
        return (
          shouldAbort: true,
          useContinuous: false,
          reciter: requestedReciter,
          infoMessage: null,
        );
      }

      if (!hasInternet) {
        final legacyReciter =
            await AudioStorageHelper.findCachedLegacyAyahReciter(
              ayahKey: targetAyahKey,
              preferredReciter: requestedReciter,
              savedAyahReciter: ReciterCubit.getSavedAyahByAyahReciter(),
            );
        if (requestId != _playbackRequestId || !context.mounted) {
          return (
            shouldAbort: true,
            useContinuous: false,
            reciter: requestedReciter,
            infoMessage: null,
          );
        }
        if (legacyReciter != null) {
          return (
            shouldAbort: false,
            useContinuous: false,
            reciter: legacyReciter,
            infoMessage: "Offline mode: playing from cached audio",
          );
        }
        await showOffline();
        return (
          shouldAbort: true,
          useContinuous: false,
          reciter: requestedReciter,
          infoMessage: null,
        );
      }

      // Online, timestamps unavailable/failed: fall back to Ayah-by-Ayah
      // using the requested reciter itself (not a previous reciter's cache).
      if (requestedReciter.normalizedLink.isNotEmpty) {
        return (
          shouldAbort: false,
          useContinuous: false,
          reciter: requestedReciter,
          infoMessage: "Playing Ayah-by-Ayah (timestamps unavailable)",
        );
      }

      _showDebouncedPlaybackError(
        "Recitation timestamps unavailable. Check internet or switch to Ayah-by-Ayah mode in Settings.",
      );
      return (
        shouldAbort: true,
        useContinuous: false,
        reciter: requestedReciter,
        infoMessage: null,
      );
    }

    // Legacy / Ayah-by-Ayah mode
    final localAyah = await AudioStorageHelper.getCachedLegacyAyahPath(
      ayahKey: targetAyahKey,
      reciter: requestedReciter,
    );
    if (requestId != _playbackRequestId || !context.mounted) {
      return (
        shouldAbort: true,
        useContinuous: false,
        reciter: requestedReciter,
        infoMessage: null,
      );
    }
    if (localAyah != null) {
      return (
        shouldAbort: false,
        useContinuous: false,
        reciter: requestedReciter,
        infoMessage: null,
      );
    }

    final bool hasInternet = await AudioStorageHelper.hasInternetConnection();
    if (requestId != _playbackRequestId || !context.mounted) {
      return (
        shouldAbort: true,
        useContinuous: false,
        reciter: requestedReciter,
        infoMessage: null,
      );
    }
    if (hasInternet) {
      return (
        shouldAbort: false,
        useContinuous: false,
        reciter: requestedReciter,
        infoMessage: null,
      );
    }

    await showOffline();
    return (
      shouldAbort: true,
      useContinuous: false,
      reciter: requestedReciter,
      infoMessage: null,
    );
  }

  static int _currentWordOffsetMs(int? sourceIndex) {
    if (!_isContinuousSession) return 0;
    final idx = sourceIndex ?? _audioPlayer?.currentIndex ?? 0;
    if (idx < 0 || idx >= _continuousSources.length) return 0;
    return _continuousSources[idx].clipStartMs;
  }

  static void _persistResumeSnapshot(Duration pos, {bool force = false}) {
    final reciter = _activeReciter;
    final ayahKey = _currentAyahKey;
    if (reciter == null || ayahKey == null) return;
    if (!_isContinuousSession || _continuousUsesPerAyahClips) return;

    final idx = _audioPlayer?.currentIndex ?? 0;
    if (idx < 0 || idx >= _continuousSources.length) return;
    final src = _continuousSources[idx];
    final absPosMs = pos.inMilliseconds + src.clipStartMs;

    PlaybackResumeStore.saveThrottled(
      mode: AudioPlaybackMode.continuous,
      reciterKey: reciterStorageKey(reciter),
      reciterName: reciter.name,
      surahNumber: src.surahNumber,
      ayahKey: ayahKey,
      positionMs: absPosMs,
      force: force,
    );
  }

  static void startListeningAudioPlayerState() {
    if (isListening) return;
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    isListening = true;
    final player = audioPlayer;
    final playerPositionCubit = context.read<PlayerPositionCubit>();
    final playerStateCubit = context.read<PlayerStateCubit>();
    final ayahKeyCubit = context.read<AyahKeyCubit>();
    final audioLoopCubit = context.read<AudioLoopCubit>();
    final audioUICubit = context.read<AudioUiCubit>();

    QuranAudioHandler.instance?.attachPlayer(
      player,
      callbacks: _buildAudioHandlerCallbacks(),
    );

    if (getIt.isRegistered<AudioSleepTimerCubit>()) {
      getIt<AudioSleepTimerCubit>().attachExpirationHandler(() async {
        await pausePlayback();
        Fluttertoast.showToast(msg: "Sleep timer finished — playback paused");
      });
    }

    positionStream = player.positionStream.listen((event) {
      if (_isContinuousSession && !_continuousUsesPerAyahClips) {
        _handleContinuousPositionTick(
          player: player,
          position: event,
          playerPositionCubit: playerPositionCubit,
          ayahKeyCubit: ayahKeyCubit,
          audioLoopCubit: audioLoopCubit,
        );
        return;
      }

      if (!playerPositionCubit.isClosed &&
          durationToTickMs(playerPositionCubit.state.currentDuration) !=
              durationToTickMs(event)) {
        final bool inLegacyPreamble =
            _legacyHasPreambleTrack && (player.currentIndex ?? -1) == 0;
        playerPositionCubit.changeCurrentPosition(
          event,
          wordSegmentOffsetMs: _currentWordOffsetMs(player.currentIndex),
          isPreambleActive: inLegacyPreamble ? true : null,
          preambleLabel: inLegacyPreamble ? "Bismillah" : null,
          clearPreamble: !inLegacyPreamble,
        );
      }
    });

    errorStream = player.errorStream.listen((event) {
      final msg = event.message ?? "Audio playback error";
      log("Audio player errorStream: $msg", name: "AudioPlayerManager");
      if (!playerStateCubit.isClosed) {
        playerStateCubit.changeState(
          isPlaying: false,
          processingState: ProcessingState.idle,
        );
      }
      if (!_isBenignPlayerError(msg)) {
        _showDebouncedPlaybackError(msg);
      }
    });

    playerEventStream = player.playerEventStream.listen((event) {
      if (!playerStateCubit.isClosed) {
        playerStateCubit.changeState(isPlaying: event.playing);
      }
      if (!event.playing && player.position > Duration.zero) {
        _persistResumeSnapshot(player.position, force: true);
      }
    });

    processingStateStream = player.processingStateStream.listen((event) async {
      if (event == ProcessingState.completed) {
        if (getIt.isRegistered<AudioSleepTimerCubit>()) {
          final sleepCubit = getIt<AudioSleepTimerCubit>();
          if (!sleepCubit.isClosed &&
              (sleepCubit.state.mode == SleepTimerMode.endOfAyah ||
                  sleepCubit.state.mode == SleepTimerMode.endOfSurah)) {
            await player.pause();
            await player.seek(Duration.zero, index: 0);
            if (!playerPositionCubit.isClosed) {
              playerPositionCubit.changeCurrentPosition(
                Duration.zero,
                wordSegmentOffsetMs: _currentWordOffsetMs(0),
                clearPreamble: true,
              );
            }
            if (!playerStateCubit.isClosed) {
              playerStateCubit.changeState(
                isPlaying: false,
                processingState: ProcessingState.ready,
              );
            }
            await sleepCubit.triggerExpiration();
            return;
          }
        }

        if (!audioLoopCubit.isClosed && audioLoopCubit.state.isRangeActive) {
          final shouldContinue = audioLoopCubit.onPlaylistCycleFinished();
          if (shouldContinue) {
            final pauseSeconds = audioLoopCubit.state.pauseBetweenAyahsSeconds;
            await player.seek(Duration.zero, index: 0);
            if (pauseSeconds > 0) {
              await player.pause();
              _pauseBetweenTimer?.cancel();
              _pauseBetweenTimer = Timer(Duration(seconds: pauseSeconds), () {
                if (_audioPlayer == player && isListening) {
                  player.play();
                }
              });
            } else {
              await player.play();
            }
            return;
          }
        }

        await player.pause();
        await player.seek(Duration.zero, index: 0);
        if (!audioUICubit.isClosed) {
          audioUICubit.expand(false);
        }
        if (!playerPositionCubit.isClosed) {
          playerPositionCubit.changeCurrentPosition(
            Duration.zero,
            wordSegmentOffsetMs: _currentWordOffsetMs(0),
            clearPreamble: true,
          );
        }
        if (!playerStateCubit.isClosed) {
          playerStateCubit.changeState(isPlaying: false, processingState: event);
        }
        return;
      }
      if (!playerStateCubit.isClosed) {
        playerStateCubit.changeState(processingState: event);
      }
    });

    durationStream = player.durationStream.listen((event) {
      if (!playerPositionCubit.isClosed &&
          durationToTickMs(playerPositionCubit.state.totalDuration) !=
              durationToTickMs(event)) {
        playerPositionCubit.changeTotalDuration(event);
      }
    });

    bufferedPositionStream = player.bufferedPositionStream.listen((event) {
      if (!playerPositionCubit.isClosed &&
          durationToTickMs(playerPositionCubit.state.bufferDuration) !=
              durationToTickMs(event)) {
        playerPositionCubit.changeBufferPosition(event);
      }
    });

    currentIndexStream = player.currentIndexStream.listen((event) async {
      if (event == null) return;

      if (_isContinuousSession && !_continuousUsesPerAyahClips) {
        if (event < 0 || event >= _continuousSources.length) return;
        final prevSurahIdx = _lastStreamIndex;
        final bool isManual = _isManualSeek;
        _isManualSeek = false;

        if (!isManual &&
            prevSurahIdx != null &&
            prevSurahIdx != event &&
            getIt.isRegistered<AudioSleepTimerCubit>()) {
          final sleepCubit = getIt<AudioSleepTimerCubit>();
          if (!sleepCubit.isClosed &&
              (sleepCubit.state.mode == SleepTimerMode.endOfSurah ||
                  sleepCubit.state.mode == SleepTimerMode.endOfAyah)) {
            _lastStreamIndex = event;
            final surahNum = _continuousSources[event].surahNumber;
            final nextKey = "$surahNum:1";
            _currentAyahKey = nextKey;
            if (!ayahKeyCubit.isClosed) {
              ayahKeyCubit.changeCurrentAyahKey(nextKey);
            }
            await player.pause();
            await player.seek(Duration.zero, index: event);
            await sleepCubit.triggerExpiration();
            return;
          }
        }

        _lastStreamIndex = event;
        if (!isManual) {
          final surahNum = _continuousSources[event].surahNumber;
          final resolved = SegmentedResourcesManager.resolvePositionInSurah(
            surahNum,
            _continuousSources[event].clipStartMs,
          );
          if (resolved.ayahKey != null && _currentAyahKey != resolved.ayahKey) {
            _currentAyahKey = resolved.ayahKey;
            if (!ayahKeyCubit.isClosed &&
                ayahKeyCubit.state.current != resolved.ayahKey) {
              ayahKeyCubit.changeCurrentAyahKey(resolved.ayahKey!);
            }
            QuranAudioHandler.instance?.refreshNotificationState();
          }
        }
        return;
      }

      // Per-ayah playlist (Ayah-by-Ayah mode OR Clipped Hifz Range mode)
      final activeKeys = _playlistAyahKeys.isNotEmpty
          ? _playlistAyahKeys
          : (ayahKeyCubit.isClosed
                ? const <String>[]
                : ayahKeyCubit.state.ayahList);
      if (event < 0 || event >= activeKeys.length) return;

      final previousIndex = _lastStreamIndex;
      final bool isManual = _isManualSeek;
      _isManualSeek = false;

      if (!isManual &&
          previousIndex != null &&
          previousIndex != event &&
          !(_legacyHasPreambleTrack && previousIndex == 0 && event == 1) &&
          previousIndex < activeKeys.length &&
          getIt.isRegistered<AudioSleepTimerCubit>()) {
        final sleepCubit = getIt<AudioSleepTimerCubit>();
        final prevAyahKey = activeKeys[previousIndex];
        final nextAyahKey = activeKeys[event];
        final prevSurah = prevAyahKey.split(":").first;
        final nextSurah = nextAyahKey.split(":").first;

        final bool reachedEndOfAyah =
            !sleepCubit.isClosed &&
            sleepCubit.state.mode == SleepTimerMode.endOfAyah;
        final bool reachedEndOfSurah =
            !sleepCubit.isClosed &&
            sleepCubit.state.mode == SleepTimerMode.endOfSurah &&
            prevSurah != nextSurah;

        if (reachedEndOfAyah || reachedEndOfSurah) {
          _currentAyahKey = nextAyahKey;
          if (!ayahKeyCubit.isClosed &&
              ayahKeyCubit.state.current != nextAyahKey) {
            ayahKeyCubit.changeCurrentAyahKey(nextAyahKey);
          }
          _lastStreamIndex = event;
          await player.pause();
          await player.seek(Duration.zero);
          if (!playerPositionCubit.isClosed) {
            playerPositionCubit.changeCurrentPosition(
              Duration.zero,
              wordSegmentOffsetMs: _currentWordOffsetMs(event),
              clearPreamble: true,
            );
          }
          await sleepCubit.triggerExpiration();
          return;
        }
      }

      final nextKey = activeKeys[event];
      _currentAyahKey = nextKey;
      if (!ayahKeyCubit.isClosed && ayahKeyCubit.state.current != nextKey) {
        ayahKeyCubit.changeCurrentAyahKey(nextKey);
      }
      QuranAudioHandler.instance?.refreshNotificationState();
      if (!audioLoopCubit.isClosed &&
          audioLoopCubit.state.isRangeActive &&
          audioLoopCubit.state.repeatEachAyah > 1) {
        final repeatNum = (event % audioLoopCubit.state.repeatEachAyah) + 1;
        audioLoopCubit.updateCurrentAyahRepeat(repeatNum);
      }

      if (!isManual &&
          previousIndex != null &&
          previousIndex > event &&
          event == 0 &&
          !audioLoopCubit.isClosed &&
          audioLoopCubit.state.isRangeActive) {
        final shouldContinue = audioLoopCubit.onPlaylistCycleFinished();
        if (!shouldContinue) {
          await player.pause();
          await player.seek(Duration.zero, index: 0);
          if (!playerPositionCubit.isClosed) {
            playerPositionCubit.changeCurrentPosition(
              Duration.zero,
              wordSegmentOffsetMs: _currentWordOffsetMs(0),
              clearPreamble: true,
            );
          }
          _lastStreamIndex = 0;
          return;
        }
      }

      if (!isManual &&
          previousIndex != null &&
          previousIndex != event &&
          !audioLoopCubit.isClosed &&
          audioLoopCubit.state.isRangeActive &&
          audioLoopCubit.state.pauseBetweenAyahsSeconds > 0 &&
          player.playing) {
        final pauseSec = audioLoopCubit.state.pauseBetweenAyahsSeconds;
        await player.pause();
        await player.seek(Duration.zero);
        if (!playerPositionCubit.isClosed) {
          playerPositionCubit.changeCurrentPosition(
            Duration.zero,
            wordSegmentOffsetMs: _currentWordOffsetMs(event),
            clearPreamble: true,
          );
        }
        _pauseBetweenTimer?.cancel();
        _pauseBetweenTimer = Timer(Duration(seconds: pauseSec), () {
          _pauseBetweenTimer = null;
          if (_audioPlayer == player && isListening) {
            player.play();
          }
        });
      }

      _lastStreamIndex = event;
    });
  }

  static Future<void> _handleContinuousPositionTick({
    required AudioPlayer player,
    required Duration position,
    required PlayerPositionCubit playerPositionCubit,
    required AyahKeyCubit ayahKeyCubit,
    required AudioLoopCubit audioLoopCubit,
  }) async {
    final idx = player.currentIndex ?? 0;
    if (idx < 0 || idx >= _continuousSources.length) return;
    final src = _continuousSources[idx];
    final absPosMs = position.inMilliseconds + src.clipStartMs;

    final resolved = SegmentedResourcesManager.resolvePositionInSurah(
      src.surahNumber,
      absPosMs,
    );

    if (!playerPositionCubit.isClosed) {
      final posChanged =
          durationToTickMs(playerPositionCubit.state.currentDuration) !=
          durationToTickMs(position);
      final preambleChanged =
          playerPositionCubit.state.isPreambleActive != resolved.inPreamble ||
          playerPositionCubit.state.preambleLabel != resolved.preambleLabel ||
          playerPositionCubit.state.wordSegmentOffsetMs != src.clipStartMs;

      if (posChanged || preambleChanged) {
        playerPositionCubit.changeCurrentPosition(
          position,
          wordSegmentOffsetMs: src.clipStartMs,
          isPreambleActive: resolved.inPreamble,
          preambleLabel: resolved.preambleLabel,
          clearPreamble: !resolved.inPreamble,
        );
      }
    }

    final resolvedKey = resolved.ayahKey;
    if (resolvedKey != null && _currentAyahKey != resolvedKey) {
      final prevKey = _currentAyahKey;

      if (!audioLoopCubit.isClosed &&
          audioLoopCubit.state.loopMode == LoopMode.one &&
          !audioLoopCubit.state.isRangeActive &&
          prevKey != null &&
          player.playing &&
          !_isManualSeek) {
        final prevTiming = SegmentedResourcesManager.getSurahAyahTiming(prevKey);
        if (prevTiming != null && absPosMs >= prevTiming.endMs) {
          final targetMs = math.max(0, prevTiming.startMs - src.clipStartMs);
          await player.seek(Duration(milliseconds: targetMs), index: idx);
          return;
        }
      }

      if (prevKey != null &&
          !_isManualSeek &&
          getIt.isRegistered<AudioSleepTimerCubit>()) {
        final sleepCubit = getIt<AudioSleepTimerCubit>();
        if (!sleepCubit.isClosed &&
            sleepCubit.state.mode == SleepTimerMode.endOfAyah) {
          _currentAyahKey = resolvedKey;
          if (!ayahKeyCubit.isClosed &&
              ayahKeyCubit.state.current != resolvedKey) {
            ayahKeyCubit.changeCurrentAyahKey(resolvedKey);
          }
          await player.pause();
          await sleepCubit.triggerExpiration();
          return;
        }
      }

      _currentAyahKey = resolvedKey;
      if (!ayahKeyCubit.isClosed && ayahKeyCubit.state.current != resolvedKey) {
        ayahKeyCubit.changeCurrentAyahKey(resolvedKey);
      }
      QuranAudioHandler.instance?.refreshNotificationState();
    }

    if (player.playing) {
      _persistResumeSnapshot(position);
    }
  }

  static Future<void> stopListeningAudioPlayerState({
    bool hideUi = true,
  }) async {
    final existing = _audioPlayer;
    if (existing != null && existing.position > Duration.zero) {
      _persistResumeSnapshot(existing.position, force: true);
    }

    final wasListening = isListening;
    isListening = false;
    isWordPlaying = false;
    _lastStreamIndex = null;
    _isManualSeek = false;
    _isContinuousSession = false;
    _continuousUsesPerAyahClips = false;
    _legacyHasPreambleTrack = false;
    _continuousSources = const [];
    _activeReciter = null;
    _playlistAyahKeys = const [];
    _uniqueAyahKeys = const [];
    _currentAyahKey = null;
    _cancelSubscriptions();
    await QuranAudioHandler.instance?.clearSession();

    final ctx = navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      if (hideUi) {
        final audioUICubit = ctx.read<AudioUiCubit>();
        audioUICubit.expand(false);
        audioUICubit.showUI(false);
        audioUICubit.isPlayList(false);
        audioUICubit.changeIsInsideQuran(false);
      }

      final playerPositionCubit = ctx.read<PlayerPositionCubit>();
      playerPositionCubit.changeData(const AudioPlayerPositionModel());
      ctx.read<PlayerStateCubit>().changeState(
        isPlaying: false,
        processingState: ProcessingState.idle,
      );
      ctx.read<WordPlayingStateCubit>().changeState(null);
    }

    _audioPlayer = null;
    if (existing != null) {
      try {
        await existing.stop();
      } catch (_) {}
      try {
        await existing.dispose();
      } catch (_) {}
    } else if (!wasListening) {
      _coordinator.unregisterIfOwner(_ownerId);
      return;
    }

    _coordinator.unregisterIfOwner(_ownerId);
  }

  /// Returns whether the currently loaded player session matches [reciter]
  /// and [mode] (always comparing link and continuous slug).
  static bool isActiveReciterMatching(
    ReciterInfoModel reciter,
    AudioPlaybackMode mode,
  ) {
    final active = _activeReciter;
    if (active == null) return false;
    final bool wantsContinuous =
        mode == AudioPlaybackMode.continuous && reciter.supportsContinuous;
    if (wantsContinuous) {
      if (_isContinuousSession) {
        return active.continuousSlug != null &&
            active.continuousSlug == reciter.continuousSlug;
      }
      // Online Ayah-by-Ayah fallback while still in Continuous mode matches on link.
      return active.normalizedLink == reciter.normalizedLink;
    }
    return !_isContinuousSession &&
        active.normalizedLink == reciter.normalizedLink;
  }

  /// Stops and disposes the active player if the user switched to a different
  /// reciter or playback mode, keeping UI state intact so Play starts fresh.
  static Future<void> invalidateIfReciterMismatch(
    ReciterInfoModel newReciter, {
    required AudioPlaybackMode mode,
  }) async {
    if (!hasActivePlayer && _activeReciter == null) return;
    if (isActiveReciterMatching(newReciter, mode)) return;
    await invalidateStalePlayerKeepUi();
  }

  /// Stops and clears the current [AudioPlayer] without hiding controller UI.
  static Future<void> invalidateStalePlayerKeepUi() async {
    _playbackRequestId++;
    await stopListeningAudioPlayerState(hideUi: false);
    await _coordinator.releaseOwner(_ownerId, invokeCallback: false);
  }

  static Future<void> togglePlayPause() async {
    final player = _audioPlayer;
    final ctx = navigatorKey.currentContext;
    ReciterInfoModel? activeCubitReciter;
    if (ctx != null && ctx.mounted) {
      try {
        activeCubitReciter = ctx.read<ReciterCubit>().state;
      } catch (_) {}
    }

    final bool reciterMatches = activeCubitReciter == null
        ? true
        : isActiveReciterMatching(
            activeCubitReciter,
            ReciterCubit.currentPlaybackMode,
          );

    if (player != null && player.audioSource != null && reciterMatches) {
      _pauseBetweenTimer?.cancel();
      _pauseBetweenTimer = null;
      if (player.playing) {
        await player.pause();
      } else {
        await QuranAudioHandler.instance?.activateAudioSession();
        await player.play();
      }
      return;
    }

    // Stale or cleared player (e.g. after switching reciter/mode while paused):
    // restart cleanly from current AyahKeyCubit selection using current reciter.
    if (ctx == null || !ctx.mounted || activeCubitReciter == null) return;
    final ayahState = ctx.read<AyahKeyCubit>().state;
    final audioUiState = ctx.read<AudioUiCubit>().state;
    final loopState = ctx.read<AudioLoopCubit>().state;

    if (ayahState.ayahList.length > 1 || loopState.isRangeActive) {
      final idx = ayahState.ayahList.indexOf(ayahState.current);
      await playMultipleAyahAsPlaylist(
        startAyahKey: ayahState.ayahList.isNotEmpty
            ? ayahState.ayahList.first
            : ayahState.current,
        endAyahKey: ayahState.ayahList.isNotEmpty
            ? ayahState.ayahList.last
            : ayahState.current,
        isInsideQuran: audioUiState.isInsideQuranPlayer,
        reciterInfoModel: activeCubitReciter,
        initialIndex: idx >= 0 ? idx : 0,
        instantPlay: true,
        preserveRange: loopState.isRangeActive,
      );
    } else {
      await playSingleAyah(
        ayahKey: ayahState.current,
        reciterInfoModel: activeCubitReciter,
        isInsideQuran: audioUiState.isInsideQuranPlayer,
        instantPlay: true,
        preserveRange: loopState.isRangeActive,
      );
    }
  }

  static Future<void> pausePlayback() async {
    _pauseBetweenTimer?.cancel();
    _pauseBetweenTimer = null;
    if (_audioPlayer != null) {
      try {
        _persistResumeSnapshot(_audioPlayer!.position, force: true);
        await _audioPlayer!.pause();
      } catch (_) {}
    }
  }

  static Future<void> stopPlayback({bool hideUi = true}) async {
    _playbackRequestId++;
    if (hideUi) {
      await _coordinator.releaseOwner(_ownerId, invokeCallback: true);
    } else {
      await stopListeningAudioPlayerState(hideUi: false);
      await _coordinator.releaseOwner(_ownerId, invokeCallback: false);
    }
  }

  static Future<void> seekRelative(Duration offset) async {
    final player = _audioPlayer;
    if (player == null || player.audioSource == null) return;
    final duration = player.duration;
    if (duration == null) return;
    var target = player.position + offset;
    if (target < Duration.zero) target = Duration.zero;
    if (target > duration) target = duration;
    await player.seek(target);
  }

  static Future<void> seekToPosition(Duration position) async {
    final player = _audioPlayer;
    if (player == null || player.audioSource == null) return;
    await player.seek(position);
  }

  static Future<void> seekToPreviousAyah() async {
    final player = _audioPlayer;
    if (player == null || player.audioSource == null) return;
    final ctx = navigatorKey.currentContext;
    final ayahState = (ctx != null && ctx.mounted)
        ? ctx.read<AyahKeyCubit>().state
        : null;
    final uniqueList = _uniqueAyahKeys.isNotEmpty
        ? _uniqueAyahKeys
        : (ayahState?.ayahList ?? const <String>[]);
    final currentKey = _currentAyahKey ?? ayahState?.current;
    if (uniqueList.isEmpty || currentKey == null) return;

    final currentUniqueIdx = uniqueList.indexOf(currentKey);
    if (currentUniqueIdx <= 0) return;

    await seekToAyahKey(uniqueList[currentUniqueIdx - 1]);
  }

  static Future<void> seekToNextAyah() async {
    final player = _audioPlayer;
    if (player == null || player.audioSource == null) return;
    final ctx = navigatorKey.currentContext;
    final ayahState = (ctx != null && ctx.mounted)
        ? ctx.read<AyahKeyCubit>().state
        : null;
    final uniqueList = _uniqueAyahKeys.isNotEmpty
        ? _uniqueAyahKeys
        : (ayahState?.ayahList ?? const <String>[]);
    final currentKey = _currentAyahKey ?? ayahState?.current;
    if (uniqueList.isEmpty || currentKey == null) return;

    final currentUniqueIdx = uniqueList.indexOf(currentKey);
    if (currentUniqueIdx == -1 || currentUniqueIdx >= uniqueList.length - 1) {
      return;
    }

    await seekToAyahKey(uniqueList[currentUniqueIdx + 1]);
  }

  static void cancelPauseBetweenTimer() {
    _pauseBetweenTimer?.cancel();
    _pauseBetweenTimer = null;
  }

  static Future<void> clearActiveRangeEffects({
    required bool hadPerAyahRepeat,
  }) async {
    cancelPauseBetweenTimer();
    final player = _audioPlayer;
    if (player == null) return;
    try {
      await player.setLoopMode(LoopMode.off);
    } catch (_) {}

    if ((!hadPerAyahRepeat &&
            !(_isContinuousSession && _continuousUsesPerAyahClips)) ||
        player.audioSource == null) {
      return;
    }
    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    final ayahState = ctx.read<AyahKeyCubit>().state;
    if (ayahState.ayahList.isEmpty) return;

    final int currentUniqueIdx = ayahState.ayahList.indexOf(ayahState.current);
    final bool wasPlaying = player.playing;
    final audioUiState = ctx.read<AudioUiCubit>().state;
    final reciter = ctx.read<ReciterCubit>().state;

    await playMultipleAyahAsPlaylist(
      startAyahKey: ayahState.ayahList.first,
      endAyahKey: ayahState.ayahList.last,
      isInsideQuran: audioUiState.isInsideQuranPlayer,
      initialIndex: currentUniqueIdx >= 0 ? currentUniqueIdx : 0,
      instantPlay: wasPlaying,
      preserveRange: false,
      reciterInfoModel: reciter,
    );
  }

  static Future<void> seekToAyahKey(String ayahKey) async {
    final player = _audioPlayer;
    if (player == null || player.audioSource == null) return;
    cancelPauseBetweenTimer();

    if (_isContinuousSession && !_continuousUsesPerAyahClips) {
      final parts = ayahKey.split(":");
      final surahNum = int.tryParse(parts.first) ?? 1;
      final sourceIdx = _continuousSources.indexWhere(
        (s) => s.surahNumber == surahNum,
      );
      if (sourceIdx == -1) return;
      final timing = SegmentedResourcesManager.getSurahAyahTiming(ayahKey);
      if (timing == null) return;

      final targetMs = math.max(
        0,
        timing.startMs - _continuousSources[sourceIdx].clipStartMs,
      );
      _isManualSeek = true;
      _currentAyahKey = ayahKey;
      final ctx = navigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        final ayahCubit = ctx.read<AyahKeyCubit>();
        if (!ayahCubit.isClosed && ayahCubit.state.current != ayahKey) {
          ayahCubit.changeCurrentAyahKey(ayahKey);
        }
      }
      QuranAudioHandler.instance?.refreshNotificationState();
      await player.seek(Duration(milliseconds: targetMs), index: sourceIdx);
      return;
    }

    final startSearchIdx = _legacyHasPreambleTrack ? 1 : 0;
    final targetPlaylistIdx = _playlistAyahKeys.indexOf(
      ayahKey,
      startSearchIdx,
    );
    if (targetPlaylistIdx == -1) return;
    _isManualSeek = true;
    await player.seek(Duration.zero, index: targetPlaylistIdx);
  }

  /// Seeks directly to the start timestamp of [wordKey] (`"surah:ayah:word"`).
  ///
  /// Uses Continuous R2 surah timestamps when available, falls back to
  /// per-ayah word segment offsets in Ayah-by-Ayah mode, or starts playing
  /// from the target Ayah when word timings are unavailable.
  static Future<bool> seekToWordKey(
    String wordKey, {
    bool isInsideQuran = true,
  }) async {
    final parts = wordKey.split(":");
    if (parts.length != 3) return false;
    final surahNum = int.tryParse(parts[0]) ?? 1;
    final ayahNum = int.tryParse(parts[1]) ?? 1;
    final wordNum = int.tryParse(parts[2]) ?? 1;
    final ayahKey = "$surahNum:$ayahNum";

    if (isWordPlaying) {
      await stopWordPlayback();
    }

    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return false;
    final reciterCubit = ctx.read<ReciterCubit>();
    final reciter = reciterCubit.state;
    final rawMeta = metaDataSurah["$surahNum"];
    final versesCount = rawMeta != null
        ? SurahInfoModel.fromMap(Map<String, dynamic>.from(rawMeta)).versesCount
        : ayahNum;

    if (ReciterCubit.currentPlaybackMode == AudioPlaybackMode.continuous &&
        reciter.supportsContinuous) {
      final surahSegUrl = reciter.surahSegmentsUrl;
      if (surahSegUrl != null &&
          surahSegUrl.isNotEmpty &&
          (await SegmentedResourcesManager.isAlreadyDownloaded(surahSegUrl) ||
              await AudioStorageHelper.hasInternetConnection())) {
        await reciterCubit.ensureActiveSegmentsReady();
      }
      final continuousStartMs = SegmentedResourcesManager.getWordStartMs(
        wordKey,
      );
      if (continuousStartMs != null) {
        if (_isContinuousSession &&
            !_continuousUsesPerAyahClips &&
            hasActivePlayer) {
          final sourceIdx = _continuousSources.indexWhere(
            (s) => s.surahNumber == surahNum,
          );
          if (sourceIdx != -1) {
            final targetMs = math.max(
              0,
              continuousStartMs - _continuousSources[sourceIdx].clipStartMs,
            );
            _isManualSeek = true;
            _currentAyahKey = ayahKey;
            ctx.read<AyahKeyCubit>().changeCurrentAyahKey(ayahKey);
            await audioPlayer.seek(
              Duration(milliseconds: targetMs),
              index: sourceIdx,
            );
            if (!audioPlayer.playing) {
              await QuranAudioHandler.instance?.activateAudioSession();
              await audioPlayer.play();
            }
            return true;
          }
        }

        await playMultipleAyahAsPlaylist(
          startAyahKey: "$surahNum:1",
          endAyahKey: "$surahNum:$versesCount",
          isInsideQuran: isInsideQuran,
          reciterInfoModel: reciter,
          initialIndex: (ayahNum - 1).clamp(0, versesCount - 1),
          instantPlay: true,
          includePreambleOverride: false,
          explicitInitialPosition: Duration(milliseconds: continuousStartMs),
        );
        return true;
      }
    }

    if (reciter.normalizedLink.isEmpty) return false;

    int ayahWordStartMs = 0;
    final segUrl = reciter.segmentsUrl;
    if (reciter.hasWordSegments && segUrl != null && segUrl.isNotEmpty) {
      if (await SegmentedResourcesManager.isAlreadyDownloaded(segUrl) ||
          await AudioStorageHelper.hasInternetConnection()) {
        await reciterCubit.ensureSegmentsForPlayback(
          reciter,
          continuous: false,
        );
      }
      if (!ctx.mounted) return false;
      final segments = reciterCubit.getAyahSegments(
        ayahKey,
        modeOverride: AudioPlaybackMode.ayahByAyah,
      );
      ayahWordStartMs =
          findWordStartMsInSegments(segments: segments, wordNumber: wordNum) ??
          0;
    }

    if (!_isContinuousSession &&
        hasActivePlayer &&
        isActiveReciterMatching(reciter, AudioPlaybackMode.ayahByAyah)) {
      final startSearchIdx = _legacyHasPreambleTrack ? 1 : 0;
      final targetIdx = _playlistAyahKeys.indexOf(ayahKey, startSearchIdx);
      if (targetIdx != -1 && ctx.mounted) {
        _isManualSeek = true;
        _currentAyahKey = ayahKey;
        ctx.read<AyahKeyCubit>().changeCurrentAyahKey(ayahKey);
        ctx.read<PlayerPositionCubit>().changeWordOffsetAndPreamble(
          wordSegmentOffsetMs: 0,
          isPreambleActive: false,
          preambleLabel: null,
        );
        await audioPlayer.seek(
          Duration(milliseconds: ayahWordStartMs),
          index: targetIdx,
        );
        if (!audioPlayer.playing) {
          await QuranAudioHandler.instance?.activateAudioSession();
          await audioPlayer.play();
        }
        return true;
      }
    }

    await playMultipleAyahAsPlaylist(
      startAyahKey: "$surahNum:1",
      endAyahKey: "$surahNum:$versesCount",
      isInsideQuran: isInsideQuran,
      reciterInfoModel: reciter,
      initialIndex: (ayahNum - 1).clamp(0, versesCount - 1),
      instantPlay: true,
      allowContinuous: false,
      includePreambleOverride: false,
      explicitInitialPosition: ayahWordStartMs > 0
          ? Duration(milliseconds: ayahWordStartMs)
          : null,
    );
    return true;
  }

  /// Resumes the last persisted Continuous Mode session at its exact saved ms.
  static Future<bool> resumeLastPlayback({bool isInsideQuran = false}) async {
    final snapshot = PlaybackResumeStore.load();
    if (snapshot == null) return false;
    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return false;

    final reciter = ctx.read<ReciterCubit>().state;
    if (!reciter.supportsContinuous) return false;
    final surahNum = snapshot.surahNumber.clamp(1, 114);
    final rawMeta = metaDataSurah["$surahNum"];
    final versesCount = rawMeta != null
        ? SurahInfoModel.fromMap(Map<String, dynamic>.from(rawMeta)).versesCount
        : 7;
    final parts = snapshot.ayahKey.split(":");
    final ayahNum = int.tryParse(parts.last) ?? 1;

    await playMultipleAyahAsPlaylist(
      startAyahKey: "$surahNum:1",
      endAyahKey: "$surahNum:$versesCount",
      isInsideQuran: isInsideQuran,
      reciterInfoModel: reciter,
      initialIndex: (ayahNum - 1).clamp(0, versesCount - 1),
      instantPlay: true,
      explicitInitialPosition: Duration(milliseconds: snapshot.positionMs),
    );
    return true;
  }

  static Future<void> setSpeed(double speed) async {
    _currentPlaybackSpeed = speed;
    if (_audioPlayer != null) {
      try {
        await _audioPlayer!.setSpeed(speed);
        QuranAudioHandler.instance?.refreshNotificationState();
      } catch (_) {}
    }
  }

  static bool _useContinuousPlayback(ReciterInfoModel reciter) =>
      ReciterCubit.currentPlaybackMode == AudioPlaybackMode.continuous &&
      reciter.supportsContinuous;

  static Future<void> playSingleAyah({
    required String ayahKey,
    required ReciterInfoModel reciterInfoModel,
    required bool isInsideQuran,
    bool instantPlay = true,
    bool preserveRange = false,
    bool allowContinuous = true,
  }) async {
    final requestId = ++_playbackRequestId;
    await _requestNotificationPermissionIfNeeded();
    if (requestId != _playbackRequestId) return;
    if (allowContinuous) {
      _lastRetryAction = () => playSingleAyah(
        ayahKey: ayahKey,
        reciterInfoModel: reciterInfoModel,
        isInsideQuran: isInsideQuran,
        instantPlay: instantPlay,
        preserveRange: preserveRange,
      );
    }
    QuranAudioHandler.instance?.setFallbackPlayHandler(
      () => playSingleAyah(
        ayahKey: ayahKey,
        reciterInfoModel: reciterInfoModel,
        isInsideQuran: isInsideQuran,
        instantPlay: true,
        preserveRange: preserveRange,
      ),
    );

    final BuildContext? context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    if (!await shouldContinuePlaying(context, reciterInfoModel, ayahKey)) {
      return;
    }
    if (requestId != _playbackRequestId || !context.mounted) return;

    final audioLoopCubit = context.read<AudioLoopCubit>();
    if (!preserveRange) {
      await audioLoopCubit.clearRangeIfActive();
    }

    final playerStateCubit = context.read<PlayerStateCubit>();
    playerStateCubit.changeState(processingState: ProcessingState.loading);

    final bool wantsContinuous =
        allowContinuous && _useContinuousPlayback(reciterInfoModel);
    final strategy = await resolvePlaybackStrategy(
      context,
      requestedReciter: reciterInfoModel,
      targetAyahKey: ayahKey,
      wantsContinuous: wantsContinuous,
      requestId: requestId,
    );
    if (requestId != _playbackRequestId || !context.mounted) return;
    if (strategy.shouldAbort) {
      playerStateCubit.changeState(
        isPlaying: false,
        processingState: ProcessingState.idle,
      );
      return;
    }

    final bool useContinuous = strategy.useContinuous;
    final ReciterInfoModel effectiveReciter = strategy.reciter;
    if (!useContinuous && isInsideQuran && effectiveReciter.hasWordSegments) {
      final reciterCubit = context.read<ReciterCubit>();
      final segUrl = effectiveReciter.segmentsUrl;
      if (segUrl != null &&
          await SegmentedResourcesManager.isAlreadyDownloaded(segUrl)) {
        await reciterCubit.ensureSegmentsForPlayback(
          effectiveReciter,
          continuous: false,
        );
      } else if (await AudioStorageHelper.hasInternetConnection()) {
        unawaited(
          reciterCubit.ensureSegmentsForPlayback(
            effectiveReciter,
            continuous: false,
          ),
        );
      }
    }

    await _coordinator.acquire(_ownerId, onRelease: _releaseFromCoordinator);
    if (requestId != _playbackRequestId || !context.mounted) return;

    isWordPlaying = false;
    context.read<WordPlayingStateCubit>().changeState(null);
    startListeningAudioPlayerState();

    final player = audioPlayer;
    final audioUICubit = context.read<AudioUiCubit>();
    final ayahKeyCubit = context.read<AyahKeyCubit>();
    final double playbackSpeed = context
        .read<QuranViewCubit>()
        .state
        .playbackSpeed;

    final int surahNum = int.tryParse(ayahKey.split(":").first) ?? 1;
    final SurahInfoModel surahInfoModel = SurahInfoModel.fromMap(
      metaDataSurah["$surahNum"]!,
    );

    try {
      playerStateCubit.changeState(processingState: ProcessingState.loading);

      AudioSource audioSource;
      if (useContinuous) {
        final clipItem = await ContinuousPlaybackEngine.buildSingleAyahClip(
          context,
          ayahKey: ayahKey,
          reciter: effectiveReciter,
        );
        if (clipItem == null) {
          playerStateCubit.changeState(
            isPlaying: false,
            processingState: ProcessingState.idle,
          );
          if (effectiveReciter.normalizedLink.isNotEmpty) {
            await playSingleAyah(
              ayahKey: ayahKey,
              reciterInfoModel: effectiveReciter,
              isInsideQuran: isInsideQuran,
              instantPlay: instantPlay,
              preserveRange: preserveRange,
              allowContinuous: false,
            );
            return;
          }
          _showDebouncedPlaybackError(
            "Audio timestamps not ready. Please check your connection or switch to Ayah-by-Ayah mode in Settings.",
          );
          return;
        }
        _isContinuousSession = true;
        _continuousUsesPerAyahClips = true;
        _continuousSources = [clipItem];
        audioSource = clipItem.source;
      } else {
        _isContinuousSession = false;
        _continuousUsesPerAyahClips = false;
        _legacyHasPreambleTrack = false;
        _continuousSources = const [];
        audioSource = await getAudioSourceFromAyahKey(
          context,
          ayahKey,
          surahInfoModel,
          effectiveReciter,
        );
      }
      if (requestId != _playbackRequestId || !context.mounted) return;

      _activeReciter = effectiveReciter;
      _playlistAyahKeys = [ayahKey];
      _uniqueAyahKeys = [ayahKey];
      _currentAyahKey = ayahKey;
      _currentPlaybackSpeed = playbackSpeed;
      _lastStreamIndex = 0;
      _isManualSeek = false;

      audioUICubit.expand(true);
      audioUICubit.showUI(true);
      audioUICubit.isPlayList(false);
      audioUICubit.changeIsInsideQuran(isInsideQuran);

      ayahKeyCubit.changeData(
        AyahKeyManagement(
          start: ayahKey,
          end: ayahKey,
          current: ayahKey,
          ayahList: [ayahKey],
        ),
      );
      context.read<PlayerPositionCubit>().changeWordOffsetAndPreamble(
        wordSegmentOffsetMs: _currentWordOffsetMs(0),
      );

      await player.stop();
      await player.setAudioSource(audioSource, initialIndex: 0);
      await player.setLoopMode(
        audioLoopCubit.state.loopMode == LoopMode.one
            ? LoopMode.one
            : LoopMode.off,
      );
      await player.setSpeed(playbackSpeed);
      QuranAudioHandler.instance?.refreshNotificationState();
      if (strategy.infoMessage != null) {
        _showInfoNotice(strategy.infoMessage!);
      }
      if (instantPlay && requestId == _playbackRequestId) {
        await QuranAudioHandler.instance?.activateAudioSession();
        await player.play();
      }
    } catch (e, s) {
      log(
        "playSingleAyah failed: $e",
        stackTrace: s,
        name: "AudioPlayerManager",
      );
      playerStateCubit.changeState(
        isPlaying: false,
        processingState: ProcessingState.idle,
      );
      if (requestId == _playbackRequestId && !_isBenignPlayerError(e)) {
        if (useContinuous && allowContinuous) {
          final hasInternet = await AudioStorageHelper.hasInternetConnection();
          final legacy = await AudioStorageHelper.findCachedLegacyAyahReciter(
            ayahKey: ayahKey,
            preferredReciter: effectiveReciter,
            savedAyahReciter: ReciterCubit.getSavedAyahByAyahReciter(),
          );
          if (legacy != null) {
            await playSingleAyah(
              ayahKey: ayahKey,
              reciterInfoModel: legacy,
              isInsideQuran: isInsideQuran,
              instantPlay: instantPlay,
              preserveRange: preserveRange,
              allowContinuous: false,
            );
            return;
          }
          if (hasInternet && effectiveReciter.normalizedLink.isNotEmpty) {
            await playSingleAyah(
              ayahKey: ayahKey,
              reciterInfoModel: effectiveReciter,
              isInsideQuran: isInsideQuran,
              instantPlay: instantPlay,
              preserveRange: preserveRange,
              allowContinuous: false,
            );
            return;
          }
        }
        if (!(await AudioStorageHelper.hasInternetConnection()) &&
            context.mounted) {
          await showOfflineNoCacheDialog(
            context,
            ayahKey: ayahKey,
            reciter: effectiveReciter,
          );
          return;
        }
        _showDebouncedPlaybackError("Unable to play audio. Please try again.");
      }
    }
  }

  static Future<bool> shouldContinuePlaying(
    BuildContext context,
    ReciterInfoModel reciterInfoModel,
    String startAyahKey,
  ) async {
    if (kIsWeb) return true;
    final bool useAudioStream = context
        .read<QuranViewCubit>()
        .state
        .useAudioStream;
    if (useAudioStream) return true;

    final String surahStr = startAyahKey.split(":").first;
    final rawMeta = metaDataSurah[surahStr];
    if (rawMeta == null) return true;

    final SurahInfoModel surahInfoModel = SurahInfoModel.fromMap(
      Map<String, dynamic>.from(rawMeta),
    );
    final int count = await getFilesCount(reciterInfoModel, surahInfoModel);
    if (AudioStorageHelper.isSurahComplete(
      surah: surahInfoModel,
      downloadedFiles: count,
      reciter: reciterInfoModel,
    )) {
      return true;
    }
    if (_useContinuousPlayback(reciterInfoModel) &&
        await AudioStorageHelper.hasAnyOfflineLegacySurahDownload(
          surah: surahInfoModel,
          preferredReciter: reciterInfoModel,
          savedAyahReciter: ReciterCubit.getSavedAyahByAyahReciter(),
        )) {
      return true;
    }

    if (!context.mounted) return false;
    bool streamThisSession = false;
    final isContinuous = _useContinuousPlayback(reciterInfoModel);
    final int remainingUnits = isContinuous
        ? 1
        : (surahInfoModel.versesCount - count).clamp(
            1,
            surahInfoModel.versesCount,
          );
    final int totalUnits = isContinuous ? 1 : surahInfoModel.versesCount;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext);
        return AlertDialog(
          insetPadding: const EdgeInsets.all(14),
          title: Text(
            isContinuous
                ? "Surah ${getSurahName(dialogContext, surahInfoModel.id)} is not downloaded yet."
                : l10n.audioDownloadAlert(remainingUnits, totalUnits),
          ),
          actions: [
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              icon: const Icon(Icons.close),
              label: Text(l10n.cancel),
            ),
            TextButton.icon(
              onPressed: () {
                streamThisSession = true;
                Navigator.pop(dialogContext);
              },
              icon: const Icon(FluentIcons.cellular_data_1_20_regular),
              label: const Text("Stream Now"),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.green),
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AudioDownloadScreen(
                      initDownloadSurah: surahInfoModel,
                      reciterInfoModel: reciterInfoModel,
                    ),
                  ),
                );
              },
              icon: const Icon(FluentIcons.arrow_download_24_regular),
              label: Text(l10n.download),
            ),
          ],
        );
      },
    );
    return streamThisSession;
  }

  @visibleForTesting
  static bool shouldPrependLegacyBismillah({
    required List<String> uniqueAyahList,
    required int initialUniqueIndex,
    required bool includePreamble,
    required bool isRangeActive,
    required int perAyahRepeat,
  }) {
    if (!includePreamble || isRangeActive || perAyahRepeat > 1) return false;
    if (initialUniqueIndex != 0 || uniqueAyahList.length <= 1) return false;
    final firstParts = uniqueAyahList.first.split(":");
    final firstSurah = int.tryParse(firstParts.first) ?? 1;
    final firstAyah = int.tryParse(firstParts.last) ?? 1;
    if (firstAyah != 1) return false;
    if (firstSurah == 1 || firstSurah == 9) return false;
    final rawMeta = metaDataSurah["$firstSurah"];
    if (rawMeta != null) {
      final info = SurahInfoModel.fromMap(Map<String, dynamic>.from(rawMeta));
      if (info.noBismillah) return false;
    }
    return true;
  }

  static Future<void> playMultipleAyahAsPlaylist({
    required String startAyahKey,
    required String endAyahKey,
    required bool isInsideQuran,
    required ReciterInfoModel reciterInfoModel,
    int initialIndex = 0,
    bool instantPlay = true,
    bool preserveRange = false,
    Duration? explicitInitialPosition,
    bool allowContinuous = true,
    bool? includePreambleOverride,
  }) async {
    final requestId = ++_playbackRequestId;
    await _requestNotificationPermissionIfNeeded();
    if (requestId != _playbackRequestId) return;
    if (allowContinuous) {
      _lastRetryAction = () => playMultipleAyahAsPlaylist(
        startAyahKey: startAyahKey,
        endAyahKey: endAyahKey,
        isInsideQuran: isInsideQuran,
        reciterInfoModel: reciterInfoModel,
        initialIndex: initialIndex,
        instantPlay: instantPlay,
        preserveRange: preserveRange,
        explicitInitialPosition: explicitInitialPosition,
      );
    }
    QuranAudioHandler.instance?.setFallbackPlayHandler(() {
      final ctx = navigatorKey.currentContext;
      int resumeIndex = initialIndex;
      if (ctx != null && ctx.mounted) {
        final ayahState = ctx.read<AyahKeyCubit>().state;
        final idx = ayahState.ayahList.indexOf(ayahState.current);
        if (idx >= 0) resumeIndex = idx;
      }
      return playMultipleAyahAsPlaylist(
        startAyahKey: startAyahKey,
        endAyahKey: endAyahKey,
        isInsideQuran: isInsideQuran,
        reciterInfoModel: reciterInfoModel,
        initialIndex: resumeIndex,
        instantPlay: true,
        preserveRange: preserveRange,
      );
    });

    final BuildContext? context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    if (!await shouldContinuePlaying(context, reciterInfoModel, startAyahKey)) {
      return;
    }
    if (requestId != _playbackRequestId || !context.mounted) return;

    final rawList = getListOfAyahKey(
      startAyahKey: startAyahKey,
      endAyahKey: endAyahKey,
    )..removeWhere((element) => element is! String);
    final List<String> uniqueAyahList = List<String>.from(rawList);
    if (uniqueAyahList.isEmpty) return;

    final int safeUniqueIndex = initialIndex.clamp(
      0,
      uniqueAyahList.length - 1,
    );
    final String targetAyahKey = uniqueAyahList[safeUniqueIndex];

    final audioLoopCubit = context.read<AudioLoopCubit>();
    if (!preserveRange) {
      await audioLoopCubit.clearRangeIfActive();
    }

    final playerStateCubit = context.read<PlayerStateCubit>();
    playerStateCubit.changeState(processingState: ProcessingState.loading);

    final bool wantsContinuous =
        allowContinuous && _useContinuousPlayback(reciterInfoModel);
    final strategy = await resolvePlaybackStrategy(
      context,
      requestedReciter: reciterInfoModel,
      targetAyahKey: targetAyahKey,
      wantsContinuous: wantsContinuous,
      requestId: requestId,
    );
    if (requestId != _playbackRequestId || !context.mounted) return;
    if (strategy.shouldAbort) {
      playerStateCubit.changeState(
        isPlaying: false,
        processingState: ProcessingState.idle,
      );
      return;
    }

    final bool useContinuous = strategy.useContinuous;
    final ReciterInfoModel effectiveReciter = strategy.reciter;
    if (!useContinuous && isInsideQuran && effectiveReciter.hasWordSegments) {
      final reciterCubit = context.read<ReciterCubit>();
      final segUrl = effectiveReciter.segmentsUrl;
      if (segUrl != null &&
          await SegmentedResourcesManager.isAlreadyDownloaded(segUrl)) {
        await reciterCubit.ensureSegmentsForPlayback(
          effectiveReciter,
          continuous: false,
        );
      } else if (await AudioStorageHelper.hasInternetConnection()) {
        unawaited(
          reciterCubit.ensureSegmentsForPlayback(
            effectiveReciter,
            continuous: false,
          ),
        );
      }
    }

    await _coordinator.acquire(_ownerId, onRelease: _releaseFromCoordinator);
    if (requestId != _playbackRequestId || !context.mounted) return;

    isWordPlaying = false;
    context.read<WordPlayingStateCubit>().changeState(null);
    startListeningAudioPlayerState();

    final loopState = audioLoopCubit.state;
    final player = audioPlayer;
    final audioUICubit = context.read<AudioUiCubit>();
    final ayahKeyCubit = context.read<AyahKeyCubit>();
    final viewState = context.read<QuranViewCubit>().state;
    final double playbackSpeed = viewState.playbackSpeed;

    try {
      playerStateCubit.changeState(processingState: ProcessingState.loading);

      if (useContinuous) {
        final bool effectiveIncludePreamble =
            includePreambleOverride ?? viewState.includeSurahPreamble;
        final plan = await ContinuousPlaybackEngine.buildPlaylistPlan(
          context,
          uniqueAyahList: uniqueAyahList,
          initialUniqueIndex: safeUniqueIndex,
          reciter: effectiveReciter,
          loopState: loopState,
          includeSurahPreamble: effectiveIncludePreamble,
          explicitInitialPosition: explicitInitialPosition,
        );
        if (requestId != _playbackRequestId || !context.mounted) return;

        if (plan == null || plan.items.isEmpty) {
          playerStateCubit.changeState(
            isPlaying: false,
            processingState: ProcessingState.idle,
          );
          if (effectiveReciter.normalizedLink.isNotEmpty) {
            await playMultipleAyahAsPlaylist(
              startAyahKey: startAyahKey,
              endAyahKey: endAyahKey,
              isInsideQuran: isInsideQuran,
              reciterInfoModel: effectiveReciter,
              initialIndex: initialIndex,
              instantPlay: instantPlay,
              preserveRange: preserveRange,
              allowContinuous: false,
              includePreambleOverride: includePreambleOverride,
            );
            return;
          }
          _showDebouncedPlaybackError(
            "Recitation timestamps unavailable. Check internet or switch to Ayah-by-Ayah mode in Settings.",
          );
          return;
        }

        _isContinuousSession = true;
        _continuousUsesPerAyahClips = plan.usesPerAyahClips;
        _legacyHasPreambleTrack = false;
        _continuousSources = plan.items;
        _activeReciter = effectiveReciter;

        final int perAyahRepeat =
            (loopState.isRangeActive && loopState.repeatEachAyah > 1)
            ? loopState.repeatEachAyah
            : 1;
        _playlistAyahKeys = plan.usesPerAyahClips
            ? [
                for (final key in uniqueAyahList)
                  for (int r = 0; r < perAyahRepeat; r++) key,
              ]
            : uniqueAyahList;
        _uniqueAyahKeys = uniqueAyahList;
        _currentAyahKey = uniqueAyahList[safeUniqueIndex];
        _currentPlaybackSpeed = playbackSpeed;
        _lastStreamIndex = plan.initialIndex;
        _isManualSeek = false;

        audioUICubit.showUI(true);
        audioUICubit.expand(true);
        audioUICubit.isPlayList(true);
        audioUICubit.changeIsInsideQuran(isInsideQuran);

        final initItem = plan.items[plan.initialIndex];
        final initPosMs =
            plan.initialPosition.inMilliseconds + initItem.clipStartMs;
        final initResolved = !plan.usesPerAyahClips
            ? SegmentedResourcesManager.resolvePositionInSurah(
                initItem.surahNumber,
                initPosMs,
              )
            : (ayahKey: null, preambleLabel: null, inPreamble: false);
        context.read<PlayerPositionCubit>().changeWordOffsetAndPreamble(
          wordSegmentOffsetMs: _currentWordOffsetMs(plan.initialIndex),
          isPreambleActive: initResolved.inPreamble,
          preambleLabel: initResolved.preambleLabel,
        );
        ayahKeyCubit.changeData(
          AyahKeyManagement(
            start: uniqueAyahList.first,
            end: uniqueAyahList.last,
            current: uniqueAyahList[safeUniqueIndex],
            ayahList: uniqueAyahList,
          ),
        );
        audioLoopCubit.updateCurrentAyahRepeat(1);

        await player.stop();
        await player.setAudioSources(
          plan.items.map((e) => e.source).toList(),
          initialIndex: plan.initialIndex,
          initialPosition: plan.initialPosition,
          shuffleOrder: DefaultShuffleOrder(),
        );

        final bool isSingleItem = plan.items.length == 1;
        final LoopMode effectiveLoopMode =
            (loopState.isRangeActive && isSingleItem)
            ? LoopMode.off
            : loopState.loopMode;
        await player.setLoopMode(effectiveLoopMode);
        await player.setSpeed(playbackSpeed);
        QuranAudioHandler.instance?.refreshNotificationState();
        if (strategy.infoMessage != null) {
          _showInfoNotice(strategy.infoMessage!);
        }

        if (instantPlay && requestId == _playbackRequestId) {
          await QuranAudioHandler.instance?.activateAudioSession();
          await player.play();
        }
        return;
      }

      // Ayah-by-Ayah legacy pipeline
      _isContinuousSession = false;
      _continuousUsesPerAyahClips = false;
      _continuousSources = const [];
      _activeReciter = effectiveReciter;

      final int perAyahRepeat =
          (loopState.isRangeActive && loopState.repeatEachAyah > 1)
          ? loopState.repeatEachAyah
          : 1;
      final bool effectiveIncludePreamble =
          includePreambleOverride ?? viewState.includeSurahPreamble;
      bool includeBismillahTrack = shouldPrependLegacyBismillah(
        uniqueAyahList: uniqueAyahList,
        initialUniqueIndex: safeUniqueIndex,
        includePreamble: effectiveIncludePreamble,
        isRangeActive: loopState.isRangeActive,
        perAyahRepeat: perAyahRepeat,
      );
      if (includeBismillahTrack &&
          !(await AudioStorageHelper.hasInternetConnection())) {
        final cachedBismillah =
            await AudioStorageHelper.getCachedLegacyAyahPath(
              ayahKey: "1:1",
              reciter: effectiveReciter,
            );
        if (cachedBismillah == null) {
          includeBismillahTrack = false;
        }
      }
      if (requestId != _playbackRequestId || !context.mounted) return;

      _legacyHasPreambleTrack = includeBismillahTrack;

      final List<String> baseExpandedKeys = perAyahRepeat <= 1
          ? uniqueAyahList
          : [
              for (final key in uniqueAyahList)
                for (int r = 0; r < perAyahRepeat; r++) key,
            ];
      final List<String> expandedKeys = includeBismillahTrack
          ? [uniqueAyahList.first, ...baseExpandedKeys]
          : baseExpandedKeys;
      final int playlistInitialIndex = safeUniqueIndex * perAyahRepeat;

      final List<AudioSource> ayahSources;
      if (perAyahRepeat <= 1) {
        ayahSources = await Future.wait(
          uniqueAyahList.map((ayahKey) {
            final surahNum = int.tryParse(ayahKey.split(":").first) ?? 1;
            final surahInfoModel = SurahInfoModel.fromMap(
              metaDataSurah["$surahNum"]!,
            );
            return getAudioSourceFromAyahKey(
              context,
              ayahKey,
              surahInfoModel,
              effectiveReciter,
            );
          }),
        );
      } else {
        final List<List<AudioSource>> perAyahGroups = await Future.wait(
          uniqueAyahList.map((ayahKey) async {
            final surahNum = int.tryParse(ayahKey.split(":").first) ?? 1;
            final surahInfoModel = SurahInfoModel.fromMap(
              metaDataSurah["$surahNum"]!,
            );
            final String? localPath =
                await AudioStorageHelper.getCachedLegacyAyahPath(
                  ayahKey: ayahKey,
                  reciter: effectiveReciter,
                );
            return [
              for (int r = 0; r < perAyahRepeat; r++)
                _buildAudioSource(
                  context,
                  ayahKey,
                  surahInfoModel,
                  effectiveReciter,
                  localFilePath: localPath,
                  sourceIdSuffix: "r$r",
                ),
            ];
          }),
        );
        ayahSources = [for (final group in perAyahGroups) ...group];
      }

      List<AudioSource> playlistSources = ayahSources;
      if (includeBismillahTrack) {
        final firstSurahNum =
            int.tryParse(uniqueAyahList.first.split(":").first) ?? 2;
        final fatihaMeta = SurahInfoModel.fromMap(
          Map<String, dynamic>.from(metaDataSurah["1"]!),
        );
        final String? localBismillah =
            await AudioStorageHelper.getCachedLegacyAyahPath(
              ayahKey: "1:1",
              reciter: effectiveReciter,
            );
        final bismillahSource = _buildAudioSource(
          context,
          "1:1",
          fatihaMeta,
          effectiveReciter,
          localFilePath: localBismillah,
          sourceIdSuffix: "preamble:$firstSurahNum",
          titleOverride: "${getSurahName(context, firstSurahNum)} • Bismillah",
          extrasOverride: {
            "ayahKey": uniqueAyahList.first,
            "surahId": firstSurahNum,
            "ayahNumber": 0,
            "reciterName": effectiveReciter.name,
            "preamble": true,
          },
        );
        playlistSources = [bismillahSource, ...ayahSources];
      }
      if (requestId != _playbackRequestId || !context.mounted) return;

      _playlistAyahKeys = expandedKeys;
      _uniqueAyahKeys = uniqueAyahList;
      _currentAyahKey = uniqueAyahList[safeUniqueIndex];
      _currentPlaybackSpeed = playbackSpeed;
      _lastStreamIndex = playlistInitialIndex;
      _isManualSeek = false;

      audioUICubit.showUI(true);
      audioUICubit.expand(true);
      audioUICubit.isPlayList(true);
      audioUICubit.changeIsInsideQuran(isInsideQuran);

      context.read<PlayerPositionCubit>().changeWordOffsetAndPreamble(
        wordSegmentOffsetMs: 0,
        isPreambleActive: includeBismillahTrack,
        preambleLabel: includeBismillahTrack ? "Bismillah" : null,
      );
      ayahKeyCubit.changeData(
        AyahKeyManagement(
          start: uniqueAyahList.first,
          end: uniqueAyahList.last,
          current: uniqueAyahList[safeUniqueIndex],
          ayahList: uniqueAyahList,
        ),
      );
      audioLoopCubit.updateCurrentAyahRepeat(1);

      await player.stop();
      await player.setAudioSources(
        playlistSources,
        initialIndex: playlistInitialIndex,
        initialPosition:
            (!includeBismillahTrack && explicitInitialPosition != null)
            ? explicitInitialPosition
            : Duration.zero,
        shuffleOrder: DefaultShuffleOrder(),
      );

      final bool isSinglePlaylistItem = expandedKeys.length == 1;
      final LoopMode effectiveLoopMode =
          (loopState.isRangeActive && isSinglePlaylistItem)
          ? LoopMode.off
          : loopState.loopMode;
      await player.setLoopMode(effectiveLoopMode);
      await player.setSpeed(playbackSpeed);
      QuranAudioHandler.instance?.refreshNotificationState();
      if (strategy.infoMessage != null) {
        _showInfoNotice(strategy.infoMessage!);
      }

      if (instantPlay && requestId == _playbackRequestId) {
        await QuranAudioHandler.instance?.activateAudioSession();
        await player.play();
      }
    } catch (e, s) {
      log(
        "playMultipleAyahAsPlaylist failed: $e",
        stackTrace: s,
        name: "AudioPlayerManager",
      );
      playerStateCubit.changeState(
        isPlaying: false,
        processingState: ProcessingState.idle,
      );
      if (requestId == _playbackRequestId && !_isBenignPlayerError(e)) {
        if (useContinuous && allowContinuous) {
          final hasInternet = await AudioStorageHelper.hasInternetConnection();
          final legacy = await AudioStorageHelper.findCachedLegacyAyahReciter(
            ayahKey: targetAyahKey,
            preferredReciter: effectiveReciter,
            savedAyahReciter: ReciterCubit.getSavedAyahByAyahReciter(),
          );
          if (legacy != null) {
            await playMultipleAyahAsPlaylist(
              startAyahKey: startAyahKey,
              endAyahKey: endAyahKey,
              isInsideQuran: isInsideQuran,
              reciterInfoModel: legacy,
              initialIndex: initialIndex,
              instantPlay: instantPlay,
              preserveRange: preserveRange,
              allowContinuous: false,
              includePreambleOverride: includePreambleOverride,
            );
            return;
          }
          if (hasInternet && effectiveReciter.normalizedLink.isNotEmpty) {
            await playMultipleAyahAsPlaylist(
              startAyahKey: startAyahKey,
              endAyahKey: endAyahKey,
              isInsideQuran: isInsideQuran,
              reciterInfoModel: effectiveReciter,
              initialIndex: initialIndex,
              instantPlay: instantPlay,
              preserveRange: preserveRange,
              allowContinuous: false,
              includePreambleOverride: includePreambleOverride,
            );
            return;
          }
        }
        if (!(await AudioStorageHelper.hasInternetConnection()) &&
            context.mounted) {
          await showOfflineNoCacheDialog(
            context,
            ayahKey: targetAyahKey,
            reciter: effectiveReciter,
          );
          return;
        }
        _showDebouncedPlaybackError("Unable to load recitation playlist.");
      }
    }
  }

  static Future<void> playWordWithWordId(
    int surahNumber,
    int wordId,
    int page,
  ) async {
    final String? wordKey = QuranScriptFunction.getAyahKeyFromWordId(
      surah: surahNumber,
      wordId: wordId,
      page: page,
    );
    if (wordKey == null) return;
    log(wordKey, name: "Playing WBW:");
    await playWord(wordKey);
  }

  static Future<void> playWord(String wordKey) async {
    final BuildContext? context = navigatorKey.currentContext;
    final wordPlayingCubit = (context != null && context.mounted)
        ? context.read<WordPlayingStateCubit>()
        : null;

    if (isWordPlaying && wordPlayingCubit?.state == wordKey) {
      await stopWordPlayback();
      return;
    }
    if (isWordPlaying) {
      await stopWordPlayback();
    }

    final requestId = ++_playbackRequestId;
    _requestNotificationPermissionIfNeeded();
    isWordPlaying = true;
    wordPlayingCubit?.changeState(wordKey);

    try {
      await stopListeningAudioPlayerState(hideUi: true);
      if (requestId != _playbackRequestId) return;
      await _coordinator.acquire(_ownerId, onRelease: _releaseFromCoordinator);
      if (requestId != _playbackRequestId) return;

      isWordPlaying = true;
      wordPlayingCubit?.changeState(wordKey);

      final wordUrl = Uri.parse(
        "https://audio.qurancdn.com/wbw/${wordKeyToAudioOfWordID(wordKey)}.mp3",
      );
      final AudioSource audioSource = AudioSessionCoordinator.uriSource(
        wordUrl,
        id: "word:$wordKey",
        title: "Word $wordKey",
        album: "Word-by-Word Pronunciation",
        artist: "Al Quran",
        useCache: AudioSessionCoordinator.supportsLockCaching,
      );

      final player = audioPlayer;
      final completer = Completer<void>();

      _wordPlayerSub?.cancel();
      _wordPlayerSub = player.playerStateStream.listen(
        (event) {
          if (event.processingState == ProcessingState.completed) {
            if (!completer.isCompleted) completer.complete();
          }
        },
        onError: (Object err) {
          if (!completer.isCompleted) completer.completeError(err);
        },
      );

      try {
        await player.setAudioSource(audioSource);
      } catch (cacheError) {
        if (requestId != _playbackRequestId || _isBenignPlayerError(cacheError)) {
          rethrow;
        }
        log(
          "Cached word audio failed ($wordKey), retrying direct HTTPS: $cacheError",
          name: "AudioPlayerManager",
        );
        final directSource = AudioSessionCoordinator.uriSource(
          wordUrl,
          id: "word:$wordKey",
          title: "Word $wordKey",
          album: "Word-by-Word Pronunciation",
          artist: "Al Quran",
          useCache: false,
        );
        await player.setAudioSource(directSource);
      }
      if (requestId != _playbackRequestId) return;
      await player.play();

      await completer.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () {},
      );
    } catch (e) {
      log(
        "Word audio playback error ($wordKey): $e",
        name: "AudioPlayerManager",
      );
      if (!_isBenignPlayerError(e)) {
        try {
          Fluttertoast.showToast(msg: "Unable to play word pronunciation.");
        } catch (_) {}
      }
    } finally {
      _wordPlayerSub?.cancel();
      _wordPlayerSub = null;
      if (requestId == _playbackRequestId) {
        isWordPlaying = false;
        wordPlayingCubit?.changeState(null);
        final p = _audioPlayer;
        _audioPlayer = null;
        if (p != null) {
          try {
            await p.stop();
          } catch (_) {}
          try {
            await p.dispose();
          } catch (_) {}
        }
        _coordinator.unregisterIfOwner(_ownerId);
      }
    }
  }

  static Future<void> stopWordPlayback() async {
    _playbackRequestId++;
    isWordPlaying = false;
    _wordPlayerSub?.cancel();
    _wordPlayerSub = null;
    final ctx = navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      ctx.read<WordPlayingStateCubit>().changeState(null);
    }
    final p = _audioPlayer;
    _audioPlayer = null;
    if (p != null) {
      try {
        await p.stop();
      } catch (_) {}
      try {
        await p.dispose();
      } catch (_) {}
    }
    _coordinator.unregisterIfOwner(_ownerId);
  }

  static String wordKeyToAudioOfWordID(String wordKey) {
    final List<String> splitString = wordKey.split(":");
    final String surahNumber = splitString[0];
    final String ayahNumber = splitString[1];
    final String wordNumber = splitString[2];
    return "${surahNumber.padLeft(3, "0")}_${ayahNumber.padLeft(3, "0")}_${wordNumber.padLeft(3, "0")}";
  }

  static Future<AudioSource> getAudioSourceFromAyahKey(
    BuildContext context,
    String ayahKey,
    SurahInfoModel surahInfoModel,
    ReciterInfoModel reciter, {
    String? sourceIdSuffix,
  }) async {
    final String? audioFilePath =
        await AudioStorageHelper.getCachedLegacyAyahPath(
          ayahKey: ayahKey,
          reciter: reciter,
        );

    return _buildAudioSource(
      context,
      ayahKey,
      surahInfoModel,
      reciter,
      localFilePath: audioFilePath,
      sourceIdSuffix: sourceIdSuffix,
    );
  }

  static AudioSource _buildAudioSource(
    BuildContext context,
    String ayahKey,
    SurahInfoModel surahInfoModel,
    ReciterInfoModel reciter, {
    String? localFilePath,
    String? sourceIdSuffix,
    String? titleOverride,
    Map<String, dynamic>? extrasOverride,
  }) {
    final parts = ayahKey.split(":");
    final int ayahNumber = int.tryParse(parts.last) ?? 1;
    final String surahTitle = getSurahName(context, surahInfoModel.id);
    final String mediaTitle = titleOverride ?? "$surahTitle • Ayah $ayahNumber";
    final String album =
        (reciter.style != null && reciter.style!.trim().isNotEmpty)
        ? "${reciter.name} (${reciter.style})"
        : reciter.name;
    final Uri? artUri = (reciter.img != null && reciter.img!.isNotEmpty)
        ? Uri.tryParse(reciter.img!)
        : null;
    final Map<String, dynamic> extras =
        extrasOverride ??
        {
          "ayahKey": ayahKey,
          "surahId": surahInfoModel.id,
          "ayahNumber": ayahNumber,
          "reciterName": reciter.name,
        };
    final String sourceId = sourceIdSuffix != null
        ? "$ayahKey#$sourceIdSuffix"
        : ayahKey;

    if (localFilePath != null) {
      return AudioSessionCoordinator.fileSource(
        localFilePath,
        id: sourceId,
        title: mediaTitle,
        album: album,
        artist: reciter.name,
        displaySubtitle: reciter.name,
        artUri: artUri,
        extras: extras,
      );
    }

    return AudioSessionCoordinator.uriSource(
      Uri.parse(getUrlOfAudioFromAyahKey(ayahKey, reciter)),
      id: sourceId,
      title: mediaTitle,
      album: album,
      artist: reciter.name,
      displaySubtitle: reciter.name,
      artUri: artUri,
      extras: extras,
      useCache: AudioSessionCoordinator.supportsLockCaching,
    );
  }

  static String getUrlOfAudioFromAyahKey(
    String ayahKey,
    ReciterInfoModel reciter,
  ) {
    return "${reciter.normalizedLink}/${ayahKeyToAudioAyahID(ayahKey)}.mp3";
  }

  static String ayahKeyToAudioAyahID(String ayahKey) {
    final List<String> sections = ayahKey.split(":");
    return "${sections[0].padLeft(3, '0')}${sections[1].padLeft(3, '0')}";
  }

  static int? durationToTickMs(Duration? duration) {
    if (duration == null) return null;
    return duration.inMilliseconds ~/ 50;
  }

  static int? durationToDecSec(Duration? duration) =>
      duration == null ? null : duration.inMilliseconds ~/ 100;
}
