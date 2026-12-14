import "dart:async";
import "dart:developer";
import "dart:io";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/audio/audio_session_coordinator.dart";
import "package:al_quran_v3/src/core/audio/background_audio_helper.dart";
import "package:al_quran_v3/src/core/audio/quran_audio_handler.dart";
import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_surah.dart";
import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:al_quran_v3/src/core/services/platform_services.dart";
import "package:al_quran_v3/src/core/utils/navigator_key.dart";
import "package:al_quran_v3/src/features/audio/data/models/ayahkey_management_model.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/adaptive_audio_downloader.dart";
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
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/gen_ayahs_key.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/word_playing_state_cubit.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:dio/dio.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/foundation.dart";
import "package:hive_ce/hive.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:just_audio/just_audio.dart";
import "package:path/path.dart";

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

  static final Dio _downloadDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
      headers: const {
        "User-Agent": "AlQuranApp/4.5",
        "Connection": "keep-alive",
      },
    ),
  );
  static final Map<String, AdaptiveRateLimiter> _dartHostLimiters = {};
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

  static String reciterStorageKey(ReciterInfoModel reciter) =>
      "${reciter.name}|${reciter.style}";

  static String _surahDisplayName(int surahId) {
    return getSurahName(navigatorKey.currentContext, surahId);
  }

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
        final double current = (quranViewCubit != null && !quranViewCubit.isClosed)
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
      if (!playerPositionCubit.isClosed &&
          durationToTickMs(playerPositionCubit.state.currentDuration) !=
              durationToTickMs(event)) {
        playerPositionCubit.changeCurrentPosition(event);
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
    });

    processingStateStream = player.processingStateStream.listen((event) async {
      if (event == ProcessingState.completed) {
        // Sleep timer "end of ayah" / "end of surah" check
        if (getIt.isRegistered<AudioSleepTimerCubit>()) {
          final sleepCubit = getIt<AudioSleepTimerCubit>();
          if (!sleepCubit.isClosed &&
              (sleepCubit.state.mode == SleepTimerMode.endOfAyah ||
                  sleepCubit.state.mode == SleepTimerMode.endOfSurah)) {
            await player.pause();
            await player.seek(Duration.zero, index: 0);
            if (!playerPositionCubit.isClosed) {
              playerPositionCubit.changeCurrentPosition(Duration.zero);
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
          playerPositionCubit.changeCurrentPosition(Duration.zero);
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
      final activeKeys = _playlistAyahKeys.isNotEmpty
          ? _playlistAyahKeys
          : (ayahKeyCubit.isClosed ? const <String>[] : ayahKeyCubit.state.ayahList);
      if (event < 0 || event >= activeKeys.length) return;

      final previousIndex = _lastStreamIndex;
      final bool isManual = _isManualSeek;
      _isManualSeek = false;

      // Sleep timer boundary checks (End of Ayah / End of Surah)
      if (!isManual &&
          previousIndex != null &&
          previousIndex != event &&
          previousIndex < activeKeys.length &&
          getIt.isRegistered<AudioSleepTimerCubit>()) {
        final sleepCubit = getIt<AudioSleepTimerCubit>();
        final prevAyahKey = activeKeys[previousIndex];
        final nextAyahKey = activeKeys[event];
        final prevSurah = prevAyahKey.split(":").first;
        final nextSurah = nextAyahKey.split(":").first;

        final bool reachedEndOfAyah =
            !sleepCubit.isClosed && sleepCubit.state.mode == SleepTimerMode.endOfAyah;
        final bool reachedEndOfSurah =
            !sleepCubit.isClosed &&
            sleepCubit.state.mode == SleepTimerMode.endOfSurah &&
            prevSurah != nextSurah;

        if (reachedEndOfAyah || reachedEndOfSurah) {
          _currentAyahKey = nextAyahKey;
          if (!ayahKeyCubit.isClosed && ayahKeyCubit.state.current != nextAyahKey) {
            ayahKeyCubit.changeCurrentAyahKey(nextAyahKey);
          }
          _lastStreamIndex = event;
          await player.pause();
          await player.seek(Duration.zero);
          if (!playerPositionCubit.isClosed) {
            playerPositionCubit.changeCurrentPosition(Duration.zero);
          }
          await sleepCubit.triggerExpiration();
          return;
        }
      }

      // Update active AyahKey & Hifz per-ayah repeat count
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

      // Check for natural wrap-around loop cycle (from higher index back to 0)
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
            playerPositionCubit.changeCurrentPosition(Duration.zero);
          }
          _lastStreamIndex = 0;
          return;
        }
      }

      // Optional Hifz pause between ayahs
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
          playerPositionCubit.changeCurrentPosition(Duration.zero);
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

  static Future<void> stopListeningAudioPlayerState({
    bool hideUi = true,
  }) async {
    final wasListening = isListening;
    isListening = false;
    isWordPlaying = false;
    _lastStreamIndex = null;
    _isManualSeek = false;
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
      playerPositionCubit.changeCurrentPosition(Duration.zero);
      playerPositionCubit.changeBufferPosition(Duration.zero);
      playerPositionCubit.changeTotalDuration(Duration.zero);
      ctx.read<PlayerStateCubit>().changeState(
        isPlaying: false,
        processingState: ProcessingState.idle,
      );
      ctx.read<WordPlayingStateCubit>().changeState(null);
    }

    final existing = _audioPlayer;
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

  static Future<String?> _ensureApplicationDataPath() async {
    if (applicationDataPath != null && applicationDataPath!.isNotEmpty) {
      return applicationDataPath;
    }
    try {
      applicationDataPath = await getApplicationDataPath();
    } catch (_) {}
    return applicationDataPath;
  }

  static Future<bool> downloadSurah({
    required SurahInfoModel surahInfoModel,
    required ReciterInfoModel reciterInfoModel,
    required AudioDownloadCubit audioDownloadCubit,
  }) async {
    if (audioDownloadCubit.state.isDownloading ||
        audioDownloadCubit.state.isBulkDownloading ||
        _isBulkDownloading) {
      return false;
    }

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
      );
    }

    return _downloadSurahInDart(
      surahInfoModel: surahInfoModel,
      reciterInfoModel: reciterInfoModel,
      audioDownloadCubit: audioDownloadCubit,
      bg: bg,
      isBulkItem: false,
    );
  }

  static Future<bool> _downloadSurahViaNativeService({
    required BackgroundDownloadService bg,
    required SurahInfoModel surahInfoModel,
    required ReciterInfoModel reciterInfoModel,
    required AudioDownloadCubit audioDownloadCubit,
  }) async {
    await bg.ensureNotificationPermission();
    await _ensureApplicationDataPath();
    final String? surahDir = getExpectedSurahDirectoryLocation(
      surahInfoModel: surahInfoModel,
      reciterInfoModel: reciterInfoModel,
    );
    if (surahDir == null) {
      lastDownloadError = "Storage directory unavailable.";
      Fluttertoast.showToast(msg: lastDownloadError!);
      return false;
    }

    lastDownloadError = null;
    lastDownloadCancelled = false;
    final surahName = _surahDisplayName(surahInfoModel.id);
    final reciterKey = reciterStorageKey(reciterInfoModel);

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
        totalAyahs: surahInfoModel.versesCount,
        isBulk: false,
        bulkCompletedSurahs: 0,
        bulkTotalSurahs: 1,
      );

      await bg.startAudioDownload(
        reciterKey: reciterKey,
        reciterName: reciterInfoModel.name,
        isBulk: false,
        surahs: [
          AudioSurahDownloadTarget(
            id: surahInfoModel.id,
            name: surahName,
            versesCount: surahInfoModel.versesCount,
            surahDir: surahDir,
            baseUrl: reciterInfoModel.normalizedLink,
          ),
        ],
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

  static AdaptiveRateLimiter _rateLimiterForUrl(String baseUrl) {
    final host = Uri.tryParse(baseUrl)?.host.toLowerCase() ?? "";
    return _dartHostLimiters.putIfAbsent(
      host,
      () => AdaptiveRateLimiter(policy: AdaptiveHostPolicy.forBaseUrl(baseUrl)),
    );
  }

  static Future<bool> _downloadSurahInDart({
    required SurahInfoModel surahInfoModel,
    required ReciterInfoModel reciterInfoModel,
    required AudioDownloadCubit audioDownloadCubit,
    required BackgroundDownloadService? bg,
    required bool isBulkItem,
    AdaptiveRateLimiter? sharedLimiter,
  }) async {
    final surahName = _surahDisplayName(surahInfoModel.id);
    final reciterKey = reciterStorageKey(reciterInfoModel);
    if (!isBulkItem) {
      await bg?.ensureNotificationPermission();
    }

    audioDownloadCubit.beginDownload(
      reciterKey: reciterKey,
      reciterName: reciterInfoModel.name,
      surahNumber: surahInfoModel.id,
      surahName: surahName,
      totalAyahs: surahInfoModel.versesCount,
      isBulk: isBulkItem,
      bulkCompletedSurahs: isBulkItem
          ? audioDownloadCubit.state.bulkCompletedSurahs
          : 0,
      bulkTotalSurahs: isBulkItem
          ? audioDownloadCubit.state.bulkTotalSurahs
          : 1,
    );
    _downloadCancelToken = CancelToken();
    lastDownloadError = null;
    lastDownloadCancelled = false;

    bool isCancelled() =>
        _downloadCancelToken?.isCancelled == true ||
        (isBulkItem && _bulkDownloadCancelled);

    try {
      await _ensureApplicationDataPath();

      final pendingAyahs = <({int ayah, String expectedPath})>[];
      Directory? surahDir;

      for (int i = 1; i <= surahInfoModel.versesCount; i++) {
        if (isCancelled()) {
          lastDownloadCancelled = true;
          return false;
        }
        final String? expectedPath = getExpectedAudioFileLocation(
          surahInfoModel: surahInfoModel,
          ayahNumber: i,
          reciterInfoModel: reciterInfoModel,
        );
        if (expectedPath == null) {
          lastDownloadError = "Storage directory unavailable.";
          Fluttertoast.showToast(msg: lastDownloadError!);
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
              audioDownloadCubit.updateDownloadProgress(
                progress: progress,
                downloadedAyahs: completedItems,
              );
            }
            if (bg != null &&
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
            final String url = getUrlOfAudioFromAyahKey(
              "${surahInfoModel.id}:${item.ayah}",
              reciterInfoModel,
            );
            final String tempPath = "${item.expectedPath}.tmp";
            final targetFile = File(item.expectedPath);
            final tempFile = File(tempPath);

            try {
              await _downloadDio.download(
                url,
                tempPath,
                cancelToken: _downloadCancelToken,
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
              if (statusCode == 429 ||
                  statusCode == 503 ||
                  statusCode == 403) {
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
        audioDownloadCubit.updateDownloadProgress(
          progress: 1.0,
          downloadedAyahs: surahInfoModel.versesCount,
        );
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
      log("Error downloading surah ${surahInfoModel.id}: $e", name: "AudioDownload");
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

  static Future<({int completed, int failed, bool cancelled})>
  downloadAllSurahs({
    required List<SurahInfoModel> surahs,
    required ReciterInfoModel reciterInfoModel,
    required AudioDownloadCubit audioDownloadCubit,
    void Function(int surahId, int downloadedCount, int bytes)? onSurahFinished,
  }) async {
    if (_isBulkDownloading ||
        audioDownloadCubit.state.isDownloading ||
        audioDownloadCubit.state.isBulkDownloading) {
      return (completed: 0, failed: 0, cancelled: false);
    }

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
        onSurahFinished: onSurahFinished,
      );
    }

    _isBulkDownloading = true;
    _bulkDownloadCancelled = false;
    bulkCompletedSurahs = 0;
    bulkTotalSurahs = surahs.length;

    int completed = 0;
    int failed = 0;
    bool cancelled = false;
    final reciterKey = reciterStorageKey(reciterInfoModel);
    final sharedLimiter = _rateLimiterForUrl(reciterInfoModel.normalizedLink);
    await bg?.ensureNotificationPermission();

    try {
      for (final surah in surahs) {
        if (_bulkDownloadCancelled) {
          cancelled = true;
          break;
        }

        final stats = await getSurahStorageStats(reciterInfoModel, surah);
        if (surah.versesCount > 0 &&
            stats.downloadedFiles >= surah.versesCount) {
          completed++;
          bulkCompletedSurahs++;
          onSurahFinished?.call(
            surah.id,
            stats.downloadedFiles,
            stats.totalBytes,
          );
          continue;
        }

        audioDownloadCubit.beginDownload(
          reciterKey: reciterKey,
          reciterName: reciterInfoModel.name,
          surahNumber: surah.id,
          surahName: _surahDisplayName(surah.id),
          totalAyahs: surah.versesCount,
          isBulk: true,
          bulkCompletedSurahs: bulkCompletedSurahs,
          bulkTotalSurahs: bulkTotalSurahs,
        );

        final ok = await _downloadSurahInDart(
          surahInfoModel: surah,
          reciterInfoModel: reciterInfoModel,
          audioDownloadCubit: audioDownloadCubit,
          bg: bg,
          isBulkItem: true,
          sharedLimiter: sharedLimiter,
        );
        final afterStats = await getSurahStorageStats(reciterInfoModel, surah);
        onSurahFinished?.call(
          surah.id,
          afterStats.downloadedFiles,
          afterStats.totalBytes,
        );

        if (_bulkDownloadCancelled || lastDownloadCancelled) {
          cancelled = true;
          break;
        }
        if (ok) {
          completed++;
          bulkCompletedSurahs++;
          audioDownloadCubit.markSurahFinished(
            surahId: surah.id,
            bulkCompletedSurahs: bulkCompletedSurahs,
          );
        } else {
          failed++;
          break;
        }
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
    void Function(int surahId, int downloadedCount, int bytes)? onSurahFinished,
  }) async {
    await bg.ensureNotificationPermission();
    await _ensureApplicationDataPath();

    final surahById = <int, SurahInfoModel>{for (final s in surahs) s.id: s};
    final targets = <AudioSurahDownloadTarget>[];
    int alreadyCompleted = 0;

    for (final surah in surahs) {
      final stats = await getSurahStorageStats(reciterInfoModel, surah);
      if (surah.versesCount > 0 && stats.downloadedFiles >= surah.versesCount) {
        alreadyCompleted++;
        onSurahFinished?.call(
          surah.id,
          stats.downloadedFiles,
          stats.totalBytes,
        );
        continue;
      }
      final surahDir = getExpectedSurahDirectoryLocation(
        surahInfoModel: surah,
        reciterInfoModel: reciterInfoModel,
      );
      if (surahDir == null) {
        lastDownloadError = "Storage directory unavailable.";
        return (completed: alreadyCompleted, failed: 1, cancelled: false);
      }
      targets.add(
        AudioSurahDownloadTarget(
          id: surah.id,
          name: _surahDisplayName(surah.id),
          versesCount: surah.versesCount,
          surahDir: surahDir,
          baseUrl: reciterInfoModel.normalizedLink,
        ),
      );
    }

    if (targets.isEmpty) {
      return (completed: alreadyCompleted, failed: 0, cancelled: false);
    }

    lastDownloadError = null;
    lastDownloadCancelled = false;
    final reciterKey = reciterStorageKey(reciterInfoModel);
    int lastSeenTick = audioDownloadCubit.state.completionTick;

    final completer = Completer<AudioDownloadState>();
    late final StreamSubscription<AudioDownloadState> sub;
    sub = audioDownloadCubit.stream.listen((s) async {
      if (s.completionTick != lastSeenTick && s.lastCompletedSurahId > 0) {
        lastSeenTick = s.completionTick;
        final doneSurah = surahById[s.lastCompletedSurahId];
        if (doneSurah != null && onSurahFinished != null) {
          final stats = await getSurahStorageStats(reciterInfoModel, doneSurah);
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
        totalAyahs: targets.first.versesCount,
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

  static Future<({int downloadedFiles, int totalBytes})> getSurahStorageStats(
    ReciterInfoModel reciter,
    SurahInfoModel surah,
  ) async {
    await _ensureApplicationDataPath();
    final String? path = AudioPlayerManager.getExpectedSurahDirectoryLocation(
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

  static Future<int> getFilesCount(
    ReciterInfoModel reciter,
    SurahInfoModel surah,
  ) async {
    final stats = await getSurahStorageStats(reciter, surah);
    return stats.downloadedFiles;
  }

  static Future<void> deleteReciterDownloads(ReciterInfoModel reciter) async {
    await _ensureApplicationDataPath();
    final path = getExpectedReciterDirectoryLocation(reciterInfoModel: reciter);
    if (path == null) return;
    final dir = Directory(path);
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
    return join(dir, "${ayahNumber.toString().padLeft(3, "0")}.mp3");
  }

  static String? getExpectedReciterDirectoryLocation({
    required ReciterInfoModel reciterInfoModel,
  }) {
    if (applicationDataPath == null) return null;
    final styleFolder = (reciterInfoModel.style?.trim().isNotEmpty ?? false)
        ? reciterInfoModel.style!.trim()
        : "Standard";
    return join(
      applicationDataPath!,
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
    return join(reciterDir, surahInfoModel.id.toString().padLeft(3, "0"));
  }

  static Future<String?> getDownloadedPathOfSurah({
    required SurahInfoModel surahInfoModel,
    required int ayahNumber,
    required ReciterInfoModel reciterInfoModel,
  }) async {
    await _ensureApplicationDataPath();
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

  static Future<void> togglePlayPause() async {
    final player = _audioPlayer;
    if (player == null || player.audioSource == null) return;
    _pauseBetweenTimer?.cancel();
    _pauseBetweenTimer = null;
    if (player.playing) {
      await player.pause();
    } else {
      await QuranAudioHandler.instance?.activateAudioSession();
      await player.play();
    }
  }

  static Future<void> pausePlayback() async {
    _pauseBetweenTimer?.cancel();
    _pauseBetweenTimer = null;
    if (_audioPlayer != null) {
      try {
        await _audioPlayer!.pause();
      } catch (_) {}
    }
  }

  static Future<void> stopPlayback({bool hideUi = true}) async {
    _playbackRequestId++;
    await _coordinator.releaseOwner(_ownerId, invokeCallback: true);
    if (!hideUi) {
      // Ensure UI state stays visible only if explicitly requested
      final ctx = navigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        ctx.read<AudioUiCubit>().showUI(false);
      }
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

    final targetKey = uniqueList[currentUniqueIdx - 1];
    await seekToAyahKey(targetKey);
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

    final targetKey = uniqueList[currentUniqueIdx + 1];
    await seekToAyahKey(targetKey);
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

    if (!hadPerAyahRepeat || player.audioSource == null) return;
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
    final targetPlaylistIdx = _playlistAyahKeys.indexOf(ayahKey);
    if (targetPlaylistIdx == -1) return;
    cancelPauseBetweenTimer();
    _isManualSeek = true;
    await player.seek(Duration.zero, index: targetPlaylistIdx);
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

  static Future<void> playSingleAyah({
    required String ayahKey,
    required ReciterInfoModel reciterInfoModel,
    required bool isInsideQuran,
    bool instantPlay = true,
    bool preserveRange = false,
  }) async {
    final requestId = ++_playbackRequestId;
    await _requestNotificationPermissionIfNeeded();
    if (requestId != _playbackRequestId) return;
    _lastRetryAction = () => playSingleAyah(
      ayahKey: ayahKey,
      reciterInfoModel: reciterInfoModel,
      isInsideQuran: isInsideQuran,
      instantPlay: instantPlay,
      preserveRange: preserveRange,
    );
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

    if (isInsideQuran && reciterInfoModel.hasWordSegments) {
      unawaited(context.read<ReciterCubit>().ensureActiveSegmentsReady());
    }

    await _coordinator.acquire(_ownerId, onRelease: _releaseFromCoordinator);
    if (requestId != _playbackRequestId || !context.mounted) return;

    // Ensure fresh listener state on active player
    isWordPlaying = false;
    context.read<WordPlayingStateCubit>().changeState(null);
    startListeningAudioPlayerState();

    final player = audioPlayer;
    final audioUICubit = context.read<AudioUiCubit>();
    final ayahKeyCubit = context.read<AyahKeyCubit>();
    final playerStateCubit = context.read<PlayerStateCubit>();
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
      final audioSource = await getAudioSourceFromAyahKey(
        context,
        ayahKey,
        surahInfoModel,
        reciterInfoModel,
      );
      if (requestId != _playbackRequestId || !context.mounted) return;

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

      await player.stop();
      await player.setAudioSource(audioSource, initialIndex: 0);
      await player.setLoopMode(
        audioLoopCubit.state.loopMode == LoopMode.one
            ? LoopMode.one
            : LoopMode.off,
      );
      await player.setSpeed(playbackSpeed);
      QuranAudioHandler.instance?.refreshNotificationState();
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
      if (!_isBenignPlayerError(e)) {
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
    if (count >= surahInfoModel.versesCount) {
      return true;
    }

    if (!context.mounted) return false;
    bool streamThisSession = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext);
        return AlertDialog(
          insetPadding: const EdgeInsets.all(14),
          title: Text(
            l10n.audioDownloadAlert(
              surahInfoModel.versesCount - count,
              surahInfoModel.versesCount,
            ),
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

  static Future<void> playMultipleAyahAsPlaylist({
    required String startAyahKey,
    required String endAyahKey,
    required bool isInsideQuran,
    required ReciterInfoModel reciterInfoModel,
    int initialIndex = 0,
    bool instantPlay = true,
    bool preserveRange = false,
  }) async {
    final requestId = ++_playbackRequestId;
    await _requestNotificationPermissionIfNeeded();
    if (requestId != _playbackRequestId) return;
    _lastRetryAction = () => playMultipleAyahAsPlaylist(
      startAyahKey: startAyahKey,
      endAyahKey: endAyahKey,
      isInsideQuran: isInsideQuran,
      reciterInfoModel: reciterInfoModel,
      initialIndex: initialIndex,
      instantPlay: instantPlay,
      preserveRange: preserveRange,
    );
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

    final audioLoopCubit = context.read<AudioLoopCubit>();
    if (!preserveRange) {
      await audioLoopCubit.clearRangeIfActive();
    }

    if (isInsideQuran && reciterInfoModel.hasWordSegments) {
      unawaited(context.read<ReciterCubit>().ensureActiveSegmentsReady());
    }

    await _coordinator.acquire(_ownerId, onRelease: _releaseFromCoordinator);
    if (requestId != _playbackRequestId || !context.mounted) return;

    isWordPlaying = false;
    context.read<WordPlayingStateCubit>().changeState(null);
    startListeningAudioPlayerState();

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

    final loopState = audioLoopCubit.state;
    final int perAyahRepeat =
        (loopState.isRangeActive && loopState.repeatEachAyah > 1)
        ? loopState.repeatEachAyah
        : 1;

    final List<String> expandedKeys = perAyahRepeat <= 1
        ? uniqueAyahList
        : [
            for (final key in uniqueAyahList)
              for (int r = 0; r < perAyahRepeat; r++) key,
          ];
    final int playlistInitialIndex = safeUniqueIndex * perAyahRepeat;

    final player = audioPlayer;
    final audioUICubit = context.read<AudioUiCubit>();
    final ayahKeyCubit = context.read<AyahKeyCubit>();
    final playerStateCubit = context.read<PlayerStateCubit>();
    final double playbackSpeed = context
        .read<QuranViewCubit>()
        .state
        .playbackSpeed;

    try {
      playerStateCubit.changeState(processingState: ProcessingState.loading);

      // Resolve downloaded paths once per unique key, then instantiate distinct
      // AudioSource objects for every playlist entry so just_audio never
      // shares a single AudioSource instance or duplicate MediaItem ID.
      final List<AudioSource> playlistSources;
      if (perAyahRepeat <= 1) {
        playlistSources = await Future.wait(
          uniqueAyahList.map((ayahKey) {
            final surahNum = int.tryParse(ayahKey.split(":").first) ?? 1;
            final surahInfoModel = SurahInfoModel.fromMap(
              metaDataSurah["$surahNum"]!,
            );
            return getAudioSourceFromAyahKey(
              context,
              ayahKey,
              surahInfoModel,
              reciterInfoModel,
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
            final ayahNum = int.tryParse(ayahKey.split(":").last) ?? 1;
            final String? localPath = await getDownloadedPathOfSurah(
              surahInfoModel: surahInfoModel,
              ayahNumber: ayahNum,
              reciterInfoModel: reciterInfoModel,
            );
            return [
              for (int r = 0; r < perAyahRepeat; r++)
                _buildAudioSource(
                  context,
                  ayahKey,
                  surahInfoModel,
                  reciterInfoModel,
                  localFilePath: localPath,
                  sourceIdSuffix: "r$r",
                ),
            ];
          }),
        );
        playlistSources = [for (final group in perAyahGroups) ...group];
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
      if (!_isBenignPlayerError(e)) {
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

    // Tapping the active word toggles playback off cleanly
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
      // Stop any running Quran playlist first, then acquire exclusive lease for word playback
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

      // Wait for completion or safety timeout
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
        Fluttertoast.showToast(msg: "Unable to play word pronunciation.");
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
    final parts = ayahKey.split(":");
    final int ayahNumber = int.tryParse(parts.last) ?? 1;
    final String? audioFilePath = await getDownloadedPathOfSurah(
      surahInfoModel: surahInfoModel,
      ayahNumber: ayahNumber,
      reciterInfoModel: reciter,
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
  }) {
    final parts = ayahKey.split(":");
    final int ayahNumber = int.tryParse(parts.last) ?? 1;
    final String surahTitle = getSurahName(context, surahInfoModel.id);
    final String mediaTitle = "$surahTitle • Ayah $ayahNumber";
    final String album =
        (reciter.style != null && reciter.style!.trim().isNotEmpty)
        ? "${reciter.name} (${reciter.style})"
        : reciter.name;
    final Uri? artUri = (reciter.img != null && reciter.img!.isNotEmpty)
        ? Uri.tryParse(reciter.img!)
        : null;
    final Map<String, dynamic> extras = {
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
