import "dart:io";

import "package:al_quran_v3/src/core/audio/background_audio_helper.dart";
import "package:al_quran_v3/src/core/audio/quran_audio_handler.dart";
import "package:audio_service/audio_service.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hive_ce_flutter/hive_flutter.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDir;

  setUpAll(() async {
    hiveDir = await Directory.systemTemp.createTemp("quran_audio_handler_test_");
    Hive.init(hiveDir.path);
    await Hive.openBox("user");
  });

  tearDownAll(() async {
    await Hive.close();
    if (await hiveDir.exists()) {
      await hiveDir.delete(recursive: true);
    }
  });

  group("BackgroundAudioHelper & DevicePowerInfo", () {
    test("identifies Vivo/iQOO and other strict OEMs accurately", () {
      const vivo = DevicePowerInfo(
        manufacturer: "vivo",
        brand: "vivo",
        model: "V2304",
        ignoringBatteryOptimizations: false,
      );
      expect(vivo.isVivoFamily, isTrue);
      expect(vivo.isStrictOem, isTrue);

      const iqoo = DevicePowerInfo(
        manufacturer: "iQOO",
        brand: "iQOO",
        model: "I2218",
        ignoringBatteryOptimizations: false,
      );
      expect(iqoo.isVivoFamily, isTrue);
      expect(iqoo.isStrictOem, isTrue);

      const xiaomi = DevicePowerInfo(
        manufacturer: "Xiaomi",
        brand: "Redmi",
        model: "23049PCD8G",
        ignoringBatteryOptimizations: false,
      );
      expect(xiaomi.isVivoFamily, isFalse);
      expect(xiaomi.isStrictOem, isTrue);

      const pixel = DevicePowerInfo(
        manufacturer: "Google",
        brand: "google",
        model: "Pixel 10",
        ignoringBatteryOptimizations: true,
      );
      expect(pixel.isVivoFamily, isFalse);
      expect(pixel.isStrictOem, isFalse);
    });

    test("persists and restores NotificationQuickControlMode", () async {
      expect(
        BackgroundAudioHelper.getQuickControlMode(),
        NotificationQuickControlMode.seek5s,
      );

      await BackgroundAudioHelper.setQuickControlMode(
        NotificationQuickControlMode.loopToggle,
      );
      expect(
        BackgroundAudioHelper.getQuickControlMode(),
        NotificationQuickControlMode.loopToggle,
      );

      await BackgroundAudioHelper.setQuickControlMode(
        NotificationQuickControlMode.speedCycle,
      );
      expect(
        BackgroundAudioHelper.getQuickControlMode(),
        NotificationQuickControlMode.speedCycle,
      );

      await BackgroundAudioHelper.setQuickControlMode(
        NotificationQuickControlMode.seek5s,
      );
    });
  });

  group("QuranAudioHandler controls and delegation", () {
    QuranAudioCallbacks buildCallbacks({
      required List<String> events,
      bool hasPrev = true,
      bool hasNext = true,
      String loop = "Loop: Off",
      double speed = 1.0,
      bool hifzPauseActive = false,
    }) {
      return QuranAudioCallbacks(
        onPlay: () async => events.add("play"),
        onPause: () async => events.add("pause"),
        onStop: () async => events.add("stop"),
        onSeek: (pos) async => events.add("seek:${pos.inSeconds}"),
        onSkipToPrevious: () async => events.add("prev"),
        onSkipToNext: () async => events.add("next"),
        onSkipToQueueItem: (i) async => events.add("queue:$i"),
        onRewind: () async => events.add("rewind"),
        onFastForward: () async => events.add("forward"),
        onToggleLoop: () async => events.add("toggle_loop"),
        onCycleSpeed: () async => events.add("cycle_speed"),
        canSkipPrevious: () => hasPrev,
        canSkipNext: () => hasNext,
        loopLabel: () => loop,
        currentSpeed: () => speed,
        isHifzPauseActive: () => hifzPauseActive,
      );
    }

    test("playlist mode renders Prev, Play/Pause, Next, Quick, Stop", () async {
      final handler = QuranAudioHandler();
      await BackgroundAudioHelper.setQuickControlMode(
        NotificationQuickControlMode.seek5s,
      );
      handler.setCallbacksForTest(buildCallbacks(events: []));

      final playingControls = handler.buildControlsForTest(isPlaying: true);
      expect(
        playingControls.map((c) => c.action).toList(),
        equals([
          MediaAction.skipToPrevious,
          MediaAction.pause,
          MediaAction.skipToNext,
          MediaAction.rewind,
          MediaAction.stop,
        ]),
      );

      await BackgroundAudioHelper.setQuickControlMode(
        NotificationQuickControlMode.loopToggle,
      );
      final loopControls = handler.buildControlsForTest(isPlaying: false);
      expect(loopControls[1].action, MediaAction.play);
      expect(loopControls[3].customAction?.name, "toggle_loop");
      expect(loopControls[4].action, MediaAction.stop);

      await BackgroundAudioHelper.setQuickControlMode(
        NotificationQuickControlMode.speedCycle,
      );
      final speedControls = handler.buildControlsForTest(isPlaying: true);
      expect(speedControls[3].customAction?.name, "cycle_speed");
      expect(speedControls[3].label, "Speed 1.0x");

      await BackgroundAudioHelper.setQuickControlMode(
        NotificationQuickControlMode.seek5s,
      );
    });

    test("playlist boundaries avoid duplicate seek actions and support fallback play", () async {
      final handler = QuranAudioHandler();
      await BackgroundAudioHelper.setQuickControlMode(
        NotificationQuickControlMode.seek5s,
      );

      handler.setCallbacksForTest(
        buildCallbacks(events: [], hasPrev: false, hasNext: true),
      );
      expect(
        handler.buildControlsForTest(isPlaying: true).map((c) => c.action),
        equals([
          MediaAction.pause,
          MediaAction.skipToNext,
          MediaAction.rewind,
          MediaAction.stop,
        ]),
      );

      handler.setCallbacksForTest(
        buildCallbacks(events: [], hasPrev: true, hasNext: false),
      );
      expect(
        handler.buildControlsForTest(isPlaying: true).map((c) => c.action),
        equals([
          MediaAction.skipToPrevious,
          MediaAction.pause,
          MediaAction.rewind,
          MediaAction.stop,
        ]),
      );

      bool resumed = false;
      handler.setCallbacksForTest(null);
      handler.setFallbackPlayHandler(() async {
        resumed = true;
      });
      await handler.play();
      expect(resumed, isTrue);
    });

    test("single-ayah mode shows Rewind 5s, Play/Pause, Stop, Forward 5s", () {
      final handler = QuranAudioHandler();
      handler.setCallbacksForTest(
        buildCallbacks(events: [], hasPrev: false, hasNext: false),
      );
      final controls = handler.buildControlsForTest(isPlaying: false);
      expect(
        controls.map((c) => c.action).toList(),
        equals([
          MediaAction.rewind,
          MediaAction.play,
          MediaAction.stop,
          MediaAction.fastForward,
        ]),
      );
    });

    test("delegates notification actions cleanly", () async {
      final events = <String>[];
      final handler = QuranAudioHandler();
      handler.setCallbacksForTest(buildCallbacks(events: events));

      await handler.play();
      await handler.pause();
      await handler.skipToPrevious();
      await handler.skipToNext();
      await handler.rewind();
      await handler.fastForward();
      await handler.seek(const Duration(seconds: 12));
      await handler.customAction("toggle_loop");
      await handler.customAction("cycle_speed");
      await handler.onNotificationDeleted();

      expect(
        events,
        equals([
          "play",
          "pause",
          "prev",
          "next",
          "rewind",
          "forward",
          "seek:12",
          "toggle_loop",
          "cycle_speed",
          "stop",
        ]),
      );
    });

    test("onTaskRemoved stops only when idle/paused and not in Hifz pause", () async {
      final events = <String>[];
      bool hifzPaused = false;
      final handler = QuranAudioHandler();
      handler.setCallbacksForTest(
        QuranAudioCallbacks(
          onPlay: () async => events.add("play"),
          onPause: () async => events.add("pause"),
          onStop: () async => events.add("stop"),
          onSeek: (_) async {},
          onSkipToPrevious: () async {},
          onSkipToNext: () async {},
          onSkipToQueueItem: (_) async {},
          onRewind: () async {},
          onFastForward: () async {},
          onToggleLoop: () async {},
          onCycleSpeed: () async {},
          canSkipPrevious: () => false,
          canSkipNext: () => false,
          loopLabel: () => "Loop",
          currentSpeed: () => 1.0,
          isHifzPauseActive: () => hifzPaused,
        ),
      );

      // Paused & not in Hifz gap -> should stop cleanly.
      handler.playbackState.add(
        handler.playbackState.value.copyWith(playing: false),
      );
      await handler.onTaskRemoved();
      expect(events, equals(["stop"]));

      // Paused due to Hifz gap -> should preserve session.
      events.clear();
      hifzPaused = true;
      await handler.onTaskRemoved();
      expect(events, isEmpty);

      // Actively playing -> should preserve session.
      hifzPaused = false;
      handler.playbackState.add(
        handler.playbackState.value.copyWith(playing: true),
      );
      await handler.onTaskRemoved();
      expect(events, isEmpty);
    });
  });
}
