import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:hive_ce_flutter/hive_flutter.dart";

class PlaybackResumeSnapshot {
  final AudioPlaybackMode mode;
  final String reciterKey;
  final String reciterName;
  final int surahNumber;
  final String ayahKey;
  final int positionMs;
  final DateTime updatedAt;

  const PlaybackResumeSnapshot({
    required this.mode,
    required this.reciterKey,
    required this.reciterName,
    required this.surahNumber,
    required this.ayahKey,
    required this.positionMs,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
    "mode": mode.name,
    "reciterKey": reciterKey,
    "reciterName": reciterName,
    "surahNumber": surahNumber,
    "ayahKey": ayahKey,
    "positionMs": positionMs,
    "updatedAt": updatedAt.millisecondsSinceEpoch,
  };

  static PlaybackResumeSnapshot? fromMap(dynamic raw) {
    if (raw is! Map) return null;
    final ayahKey = raw["ayahKey"]?.toString();
    if (ayahKey == null || !ayahKey.contains(":")) return null;
    return PlaybackResumeSnapshot(
      mode: AudioPlaybackMode.fromStorage(raw["mode"]),
      reciterKey: raw["reciterKey"]?.toString() ?? "",
      reciterName: raw["reciterName"]?.toString() ?? "",
      surahNumber: (raw["surahNumber"] as num?)?.toInt() ?? 1,
      ayahKey: ayahKey,
      positionMs: (raw["positionMs"] as num?)?.toInt() ?? 0,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        (raw["updatedAt"] as num?)?.toInt() ?? 0,
      ),
    );
  }
}

/// Persists exact-millisecond playback progress so users can resume long
/// continuous surahs (e.g. Al-Baqarah) seamlessly across app restarts.
class PlaybackResumeStore {
  PlaybackResumeStore._();

  static const String _hiveKey = "last_playback_resume_v1";
  static DateTime _lastWriteAt = DateTime.fromMillisecondsSinceEpoch(0);

  static PlaybackResumeSnapshot? load() {
    if (!Hive.isBoxOpen("user")) return null;
    return PlaybackResumeSnapshot.fromMap(Hive.box("user").get(_hiveKey));
  }

  static void saveThrottled({
    required AudioPlaybackMode mode,
    required String reciterKey,
    required String reciterName,
    required int surahNumber,
    required String ayahKey,
    required int positionMs,
    bool force = false,
  }) {
    if (!Hive.isBoxOpen("user")) return;
    final now = DateTime.now();
    if (!force && now.difference(_lastWriteAt).inMilliseconds < 2000) {
      return;
    }
    _lastWriteAt = now;
    Hive.box("user").put(
      _hiveKey,
      PlaybackResumeSnapshot(
        mode: mode,
        reciterKey: reciterKey,
        reciterName: reciterName,
        surahNumber: surahNumber,
        ayahKey: ayahKey,
        positionMs: positionMs,
        updatedAt: now,
      ).toMap(),
    );
  }

  static void clear() {
    if (!Hive.isBoxOpen("user")) return;
    Hive.box("user").delete(_hiveKey);
  }
}
