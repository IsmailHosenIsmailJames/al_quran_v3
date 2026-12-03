import "dart:async";
import "dart:developer";

import "package:al_quran_v3/src/core/audio/background_audio_helper.dart";
import "package:audio_service/audio_service.dart";
import "package:audio_session/audio_session.dart";
import "package:flutter/foundation.dart";
import "package:just_audio/just_audio.dart";

/// Delegate callbacks connecting notification/lockscreen actions to
/// [AudioPlayerManager] so app Cubits stay in sync.
class QuranAudioCallbacks {
  final Future<void> Function() onPlay;
  final Future<void> Function() onPause;
  final Future<void> Function() onStop;
  final Future<void> Function(Duration position) onSeek;
  final Future<void> Function() onSkipToPrevious;
  final Future<void> Function() onSkipToNext;
  final Future<void> Function(int queueIndex) onSkipToQueueItem;
  final Future<void> Function() onRewind;
  final Future<void> Function() onFastForward;
  final Future<void> Function() onToggleLoop;
  final Future<void> Function() onCycleSpeed;
  final bool Function() canSkipPrevious;
  final bool Function() canSkipNext;
  final String Function() loopLabel;
  final double Function() currentSpeed;
  final bool Function()? isHifzPauseActive;

  const QuranAudioCallbacks({
    required this.onPlay,
    required this.onPause,
    required this.onStop,
    required this.onSeek,
    required this.onSkipToPrevious,
    required this.onSkipToNext,
    required this.onSkipToQueueItem,
    required this.onRewind,
    required this.onFastForward,
    required this.onToggleLoop,
    required this.onCycleSpeed,
    required this.canSkipPrevious,
    required this.canSkipNext,
    required this.loopLabel,
    required this.currentSpeed,
    this.isHifzPauseActive,
  });
}

/// Custom [AudioHandler] replacing `just_audio_background`.
///
/// Key differences for Vivo / OEM reliability & richer controls:
/// - `androidStopForegroundOnPause: false` keeps the foreground service & WakeLock
///   alive across pauses and Hifz gaps so Vivo PEM does not freeze the process.
/// - `stopWithTask` is disabled in the manifest and `onTaskRemoved` preserves
///   active playback while cleaning up idle/paused sessions.
/// - Exposes rich notification buttons (Previous, Rewind 5s / Speed / Loop,
///   Play/Pause, Next / Forward 5s, Stop) directly synced with Cubit state.
class QuranAudioHandler extends BaseAudioHandler with SeekHandler {
  static QuranAudioHandler? _instance;
  static QuranAudioHandler? get instance => _instance;

  static bool get isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  AudioPlayer? _player;
  QuranAudioCallbacks? _callbacks;
  Future<void> Function()? _fallbackPlayHandler;
  AudioSession? _audioSession;

  StreamSubscription<PlaybackEvent>? _playbackEventSub;
  StreamSubscription<bool>? _playingSub;
  StreamSubscription<SequenceState?>? _sequenceStateSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<void>? _noisySub;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;

  bool _interruptedWhilePlaying = false;
  bool _isClearing = false;

  static Future<QuranAudioHandler?> init() async {
    if (!isSupportedPlatform) return null;
    if (_instance != null) return _instance;

    final handler = await AudioService.init<QuranAudioHandler>(
      builder: () => QuranAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId:
            "com.ismail_hosen_james.al_quran_v3.channel.audio",
        androidNotificationChannelName: "Quran Audio Playback",
        androidNotificationChannelDescription:
            "Background Quran recitation controls and notifications",
        androidNotificationIcon: "drawable/ic_stat_audio",
        androidShowNotificationBadge: false,
        androidResumeOnClick: true,
        androidNotificationClickStartsActivity: true,
        androidNotificationOngoing: false,
        androidStopForegroundOnPause: false,
        fastForwardInterval: Duration(seconds: 5),
        rewindInterval: Duration(seconds: 5),
        artDownscaleWidth: 256,
        artDownscaleHeight: 256,
      ),
    );
    _instance = handler;
    await handler._configureAudioSession();
    return handler;
  }

  Future<void> _configureAudioSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(
        const AudioSessionConfiguration.speech().copyWith(
          androidAudioAttributes: const AndroidAudioAttributes(
            contentType: AndroidAudioContentType.speech,
            usage: AndroidAudioUsage.media,
          ),
          androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        ),
      );
      _audioSession = session;

      await _noisySub?.cancel();
      _noisySub = session.becomingNoisyEventStream.listen((_) {
        pause();
      });

      await _interruptionSub?.cancel();
      _interruptionSub = session.interruptionEventStream.listen((event) {
        final player = _player;
        if (player == null) return;
        if (event.begin) {
          switch (event.type) {
            case AudioInterruptionType.duck:
              player.setVolume(0.35);
              break;
            case AudioInterruptionType.pause:
            case AudioInterruptionType.unknown:
              _interruptedWhilePlaying = player.playing;
              if (player.playing) {
                pause();
              }
              break;
          }
        } else {
          switch (event.type) {
            case AudioInterruptionType.duck:
              player.setVolume(1.0);
              break;
            case AudioInterruptionType.pause:
              if (_interruptedWhilePlaying) {
                _interruptedWhilePlaying = false;
                play();
              }
              break;
            case AudioInterruptionType.unknown:
              _interruptedWhilePlaying = false;
              break;
          }
        }
      });
    } catch (e) {
      log("AudioSession configuration skipped: $e", name: "QuranAudioHandler");
    }
  }

  Future<void> activateAudioSession() async {
    try {
      final session = _audioSession ?? await AudioSession.instance;
      _audioSession = session;
      await session.setActive(true);
    } catch (_) {}
  }

  void attachPlayer(
    AudioPlayer player, {
    required QuranAudioCallbacks callbacks,
  }) {
    _cancelPlayerSubscriptions();
    _player = player;
    _callbacks = callbacks;
    _interruptedWhilePlaying = false;

    _sequenceStateSub = player.sequenceStateStream.listen((seqState) {
      _syncSequence(seqState, player.duration);
    });

    _durationSub = player.durationStream.listen((duration) {
      final current = mediaItem.valueOrNull;
      if (current != null && duration != null && current.duration != duration) {
        mediaItem.add(current.copyWith(duration: duration));
      }
    });

    _playbackEventSub = player.playbackEventStream.listen((event) {
      _broadcastState(player: player, event: event);
    });

    _playingSub = player.playingStream.listen((_) {
      _broadcastState(player: player);
    });

    _syncSequence(player.sequenceState, player.duration);
    _broadcastState(player: player);
  }

  void setFallbackPlayHandler(Future<void> Function()? handler) {
    _fallbackPlayHandler = handler;
  }

  void refreshNotificationState() {
    final player = _player;
    if (player != null) {
      _broadcastState(player: player);
    }
  }

  @visibleForTesting
  void setCallbacksForTest(QuranAudioCallbacks? callbacks) {
    _callbacks = callbacks;
  }

  @visibleForTesting
  List<MediaControl> buildControlsForTest({required bool isPlaying}) =>
      _buildControls(isPlaying: isPlaying);

  Future<void> clearSession() async {
    if (_isClearing) return;
    _isClearing = true;
    try {
      _cancelPlayerSubscriptions();
      _player = null;
      _callbacks = null;
      _interruptedWhilePlaying = false;
      mediaItem.add(null);
      queue.add(const []);
      playbackState.add(
        PlaybackState(
          controls: const [],
          systemActions: const {},
          androidCompactActionIndices: const [],
          processingState: AudioProcessingState.idle,
          playing: false,
          updatePosition: Duration.zero,
          bufferedPosition: Duration.zero,
        ),
      );
      try {
        await _audioSession?.setActive(false);
      } catch (_) {}
    } finally {
      _isClearing = false;
    }
  }

  void _cancelPlayerSubscriptions() {
    _playbackEventSub?.cancel();
    _playbackEventSub = null;
    _playingSub?.cancel();
    _playingSub = null;
    _sequenceStateSub?.cancel();
    _sequenceStateSub = null;
    _durationSub?.cancel();
    _durationSub = null;
  }

  void _syncSequence(SequenceState? seqState, Duration? duration) {
    if (seqState == null) return;
    final items = seqState.effectiveSequence
        .map((source) => source.tag)
        .whereType<MediaItem>()
        .toList();
    if (items.isNotEmpty) {
      queue.add(items);
    }
    final currentTag = seqState.currentSource?.tag;
    if (currentTag is MediaItem) {
      mediaItem.add(
        duration != null ? currentTag.copyWith(duration: duration) : currentTag,
      );
    }
  }

  void _broadcastState({
    required AudioPlayer player,
    PlaybackEvent? event,
  }) {
    final processing = event?.processingState ?? player.processingState;
    final playing = player.playing &&
        processing != ProcessingState.idle &&
        processing != ProcessingState.completed;

    final controls = _buildControls(isPlaying: playing);
    final compactIndices = _buildCompactIndices(controls);

    playbackState.add(
      playbackState.value.copyWith(
        controls: controls,
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
          MediaAction.setSpeed,
          MediaAction.setRepeatMode,
        },
        androidCompactActionIndices: compactIndices,
        processingState: _mapProcessingState(processing),
        playing: playing,
        updatePosition: player.position,
        bufferedPosition: player.bufferedPosition,
        speed: player.speed,
        queueIndex: event?.currentIndex ?? player.currentIndex,
        repeatMode: _mapRepeatMode(player.loopMode),
      ),
    );
  }

  List<MediaControl> _buildControls({required bool isPlaying}) {
    final canPrev = _callbacks?.canSkipPrevious() ?? false;
    final canNext = _callbacks?.canSkipNext() ?? false;
    final quickMode = BackgroundAudioHelper.getQuickControlMode();

    final playPause = isPlaying
        ? const MediaControl(
            androidIcon: "drawable/ic_media_pause",
            label: "Pause",
            action: MediaAction.pause,
          )
        : const MediaControl(
            androidIcon: "drawable/ic_media_play",
            label: "Play",
            action: MediaAction.play,
          );

    const prevControl = MediaControl(
      androidIcon: "drawable/ic_media_previous",
      label: "Previous Ayah",
      action: MediaAction.skipToPrevious,
    );
    const nextControl = MediaControl(
      androidIcon: "drawable/ic_media_next",
      label: "Next Ayah",
      action: MediaAction.skipToNext,
    );
    const rewindControl = MediaControl(
      androidIcon: "drawable/ic_media_rewind_5",
      label: "Rewind 5s",
      action: MediaAction.rewind,
    );
    const forwardControl = MediaControl(
      androidIcon: "drawable/ic_media_forward_5",
      label: "Forward 5s",
      action: MediaAction.fastForward,
    );
    const stopControl = MediaControl(
      androidIcon: "drawable/ic_media_stop",
      label: "Stop",
      action: MediaAction.stop,
    );

    final speedVal = _callbacks?.currentSpeed() ?? 1.0;
    final speedLabel = speedVal == speedVal.roundToDouble()
        ? "${speedVal.toStringAsFixed(1)}x"
        : "${speedVal}x";
    final loopLabel = _callbacks?.loopLabel() ?? "Loop";

    final MediaControl customQuick = switch (quickMode) {
      NotificationQuickControlMode.seek5s => rewindControl,
      NotificationQuickControlMode.loopToggle => MediaControl.custom(
        androidIcon: "drawable/ic_media_repeat",
        label: loopLabel,
        name: "toggle_loop",
      ),
      NotificationQuickControlMode.speedCycle => MediaControl.custom(
        androidIcon: "drawable/ic_media_speed",
        label: "Speed $speedLabel",
        name: "cycle_speed",
      ),
    };

    if (!canPrev && !canNext) {
      // Single-ayah playback: keep Stop ahead of secondary custom action so
      // Stop stays visible alongside Play/Pause, Rewind 5s, and Forward 5s.
      return [
        rewindControl,
        playPause,
        stopControl,
        if (quickMode == NotificationQuickControlMode.seek5s)
          forwardControl
        else
          customQuick,
      ];
    }

    // Playlist playback (max 5 actions, 2 custom-action slots on API 33+).
    return [
      if (canPrev) prevControl,
      playPause,
      if (canNext) nextControl,
      customQuick,
      stopControl,
    ];
  }

  List<int> _buildCompactIndices(List<MediaControl> controls) {
    final indices = <int>[];
    for (int i = 0; i < controls.length; i++) {
      if (controls[i].action != MediaAction.stop && indices.length < 3) {
        indices.add(i);
      }
    }
    return indices;
  }

  AudioProcessingState _mapProcessingState(ProcessingState state) {
    return switch (state) {
      ProcessingState.idle => AudioProcessingState.idle,
      ProcessingState.loading => AudioProcessingState.loading,
      ProcessingState.buffering => AudioProcessingState.buffering,
      ProcessingState.ready => AudioProcessingState.ready,
      ProcessingState.completed => AudioProcessingState.completed,
    };
  }

  AudioServiceRepeatMode _mapRepeatMode(LoopMode mode) {
    return switch (mode) {
      LoopMode.off => AudioServiceRepeatMode.none,
      LoopMode.one => AudioServiceRepeatMode.one,
      LoopMode.all => AudioServiceRepeatMode.all,
    };
  }

  @override
  Future<void> play() async {
    await activateAudioSession();
    if (_callbacks != null) {
      await _callbacks!.onPlay();
    } else if (_player != null) {
      await _player!.play();
    } else if (_fallbackPlayHandler != null) {
      await _fallbackPlayHandler!();
    }
  }

  @override
  Future<void> pause() async {
    if (_callbacks != null) {
      await _callbacks!.onPause();
    } else {
      await _player?.pause();
    }
  }

  @override
  Future<void> seek(Duration position) async {
    if (_callbacks != null) {
      await _callbacks!.onSeek(position);
    } else {
      await _player?.seek(position);
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (_callbacks != null) {
      await _callbacks!.onSkipToPrevious();
    }
  }

  @override
  Future<void> skipToNext() async {
    if (_callbacks != null) {
      await _callbacks!.onSkipToNext();
    }
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (_callbacks != null) {
      await _callbacks!.onSkipToQueueItem(index);
    } else {
      await _player?.seek(Duration.zero, index: index);
    }
  }

  @override
  Future<void> rewind() async {
    if (_callbacks != null) {
      await _callbacks!.onRewind();
    }
  }

  @override
  Future<void> fastForward() async {
    if (_callbacks != null) {
      await _callbacks!.onFastForward();
    }
  }

  @override
  Future<void> setSpeed(double speed) async {
    await _player?.setSpeed(speed);
    refreshNotificationState();
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    if (_callbacks != null && repeatMode != AudioServiceRepeatMode.group) {
      await _callbacks!.onToggleLoop();
    }
  }

  @override
  Future<dynamic> customAction(String name, [Map<String, dynamic>? extras]) async {
    switch (name) {
      case "toggle_loop":
        await _callbacks?.onToggleLoop();
        refreshNotificationState();
        break;
      case "cycle_speed":
        await _callbacks?.onCycleSpeed();
        refreshNotificationState();
        break;
      case "rewind_5s":
        await rewind();
        break;
      case "forward_5s":
        await fastForward();
        break;
    }
    return null;
  }

  @override
  Future<void> stop() async {
    if (_isClearing) {
      await super.stop();
      return;
    }
    final onStop = _callbacks?.onStop;
    if (onStop != null) {
      await onStop();
    } else {
      await clearSession();
    }
    await super.stop();
  }

  @override
  Future<void> onNotificationDeleted() async {
    await stop();
  }

  @override
  Future<void> onTaskRemoved() async {
    // Keep foreground audio alive while actively playing or waiting on a Hifz
    // pause-between-ayahs timer; tear down idle or manually paused sessions.
    final hifzPaused = _callbacks?.isHifzPauseActive?.call() ?? false;
    if (!playbackState.value.playing && !hifzPaused) {
      await stop();
    }
  }
}
