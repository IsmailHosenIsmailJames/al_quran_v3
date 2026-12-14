import "dart:async";
import "dart:convert";
import "dart:developer";
import "dart:io";

import "package:awesome_notifications/awesome_notifications.dart";
import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:injectable/injectable.dart";
import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";
import "package:permission_handler/permission_handler.dart";

class MushafDownloadSnapshot {
  final String mushafId;
  final String status;
  final double progress;
  final String message;
  final String? error;

  const MushafDownloadSnapshot({
    this.mushafId = "uthmani",
    this.status = "idle",
    this.progress = 0.0,
    this.message = "",
    this.error,
  });

  bool get isActive => status == "downloading" || status == "extracting";
  bool get isExtracting => status == "extracting";

  factory MushafDownloadSnapshot.fromMap(Map<dynamic, dynamic>? raw) {
    if (raw == null) return const MushafDownloadSnapshot();
    return MushafDownloadSnapshot(
      mushafId: raw["mushafId"]?.toString() ?? "uthmani",
      status: raw["status"]?.toString() ?? "idle",
      progress: ((raw["progress"] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0),
      message: raw["message"]?.toString() ?? "",
      error: raw["error"]?.toString(),
    );
  }
}

class AudioDownloadSnapshot {
  final String status;
  final String reciterKey;
  final String reciterName;
  final int surahNumber;
  final String surahName;
  final double progress;
  final int downloadedAyahs;
  final int totalAyahs;
  final bool isBulk;
  final int bulkCompletedSurahs;
  final int bulkTotalSurahs;
  final int lastCompletedSurahId;
  final int completionTick;
  final Map<int, double> activeSurahProgress;
  final Map<int, int> activeSurahDoneAyahs;
  final String? error;

  const AudioDownloadSnapshot({
    this.status = "idle",
    this.reciterKey = "",
    this.reciterName = "",
    this.surahNumber = 0,
    this.surahName = "",
    this.progress = 0.0,
    this.downloadedAyahs = 0,
    this.totalAyahs = 0,
    this.isBulk = false,
    this.bulkCompletedSurahs = 0,
    this.bulkTotalSurahs = 0,
    this.lastCompletedSurahId = 0,
    this.completionTick = 0,
    this.activeSurahProgress = const {},
    this.activeSurahDoneAyahs = const {},
    this.error,
  });

  bool get isActive => status == "downloading";

  factory AudioDownloadSnapshot.fromMap(Map<dynamic, dynamic>? raw) {
    if (raw == null) return const AudioDownloadSnapshot();
    final Map<int, double> parsedActive = {};
    final rawActive = raw["activeSurahProgress"];
    if (rawActive is Map) {
      for (final entry in rawActive.entries) {
        final id = int.tryParse(entry.key.toString());
        final frac = (entry.value as num?)?.toDouble();
        if (id != null && frac != null) {
          parsedActive[id] = frac.clamp(0.0, 1.0);
        }
      }
    }
    final Map<int, int> parsedDoneAyahs = {};
    final rawDoneAyahs = raw["activeSurahDoneAyahs"];
    if (rawDoneAyahs is Map) {
      for (final entry in rawDoneAyahs.entries) {
        final id = int.tryParse(entry.key.toString());
        final count = (entry.value as num?)?.toInt();
        if (id != null && count != null) {
          parsedDoneAyahs[id] = count;
        }
      }
    }
    return AudioDownloadSnapshot(
      status: raw["status"]?.toString() ?? "idle",
      reciterKey: raw["reciterKey"]?.toString() ?? "",
      reciterName: raw["reciterName"]?.toString() ?? "",
      surahNumber: (raw["surahNumber"] as num?)?.toInt() ?? 0,
      surahName: raw["surahName"]?.toString() ?? "",
      progress: ((raw["progress"] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0),
      downloadedAyahs: (raw["downloadedAyahs"] as num?)?.toInt() ?? 0,
      totalAyahs: (raw["totalAyahs"] as num?)?.toInt() ?? 0,
      isBulk: raw["isBulk"] == true,
      bulkCompletedSurahs: (raw["bulkCompletedSurahs"] as num?)?.toInt() ?? 0,
      bulkTotalSurahs: (raw["bulkTotalSurahs"] as num?)?.toInt() ?? 0,
      lastCompletedSurahId:
          (raw["lastCompletedSurahId"] as num?)?.toInt() ?? 0,
      completionTick: (raw["completionTick"] as num?)?.toInt() ?? 0,
      activeSurahProgress: parsedActive,
      activeSurahDoneAyahs: parsedDoneAyahs,
      error: raw["error"]?.toString(),
    );
  }
}

class SetupDownloadSnapshot {
  final String status;
  final double progress;
  final int currentStepIndex;
  final int totalSteps;
  final String stepName;
  final String? jobFilePath;
  final String? error;

  const SetupDownloadSnapshot({
    this.status = "idle",
    this.progress = 0.0,
    this.currentStepIndex = 0,
    this.totalSteps = 5,
    this.stepName = "",
    this.jobFilePath,
    this.error,
  });

  bool get isActive =>
      status == "downloading" ||
      status == "downloaded" ||
      status == "importing";

  factory SetupDownloadSnapshot.fromMap(Map<dynamic, dynamic>? raw) {
    if (raw == null) return const SetupDownloadSnapshot();
    return SetupDownloadSnapshot(
      status: raw["status"]?.toString() ?? "idle",
      progress: ((raw["progress"] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0),
      currentStepIndex: (raw["currentStepIndex"] as num?)?.toInt() ?? 0,
      totalSteps: (raw["totalSteps"] as num?)?.toInt() ?? 5,
      stepName: raw["stepName"]?.toString() ?? "",
      jobFilePath: raw["jobFilePath"]?.toString(),
      error: raw["error"]?.toString(),
    );
  }
}

class DownloadSnapshot {
  final MushafDownloadSnapshot mushaf;
  final Map<String, MushafDownloadSnapshot> mushafs;
  final AudioDownloadSnapshot audio;
  final SetupDownloadSnapshot setup;

  const DownloadSnapshot({
    this.mushaf = const MushafDownloadSnapshot(),
    this.mushafs = const {},
    this.audio = const AudioDownloadSnapshot(),
    this.setup = const SetupDownloadSnapshot(),
  });

  MushafDownloadSnapshot mushafFor(String mushafId) {
    final direct = mushafs[mushafId];
    if (direct != null) return direct;
    if (mushafId == "uthmani") return mushaf;
    return MushafDownloadSnapshot(mushafId: mushafId);
  }
}

class AudioSurahDownloadTarget {
  final int id;
  final String name;
  final int versesCount;
  final String surahDir;
  final String baseUrl;
  final bool isContinuous;
  final String? continuousUrl;
  final String? continuousFilePath;

  const AudioSurahDownloadTarget({
    required this.id,
    required this.name,
    required this.versesCount,
    required this.surahDir,
    required this.baseUrl,
    this.isContinuous = false,
    this.continuousUrl,
    this.continuousFilePath,
  });

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "versesCount": versesCount,
    "surahDir": surahDir,
    "baseUrl": baseUrl,
    "isContinuous": isContinuous,
    if (continuousUrl != null) "continuousUrl": continuousUrl,
    if (continuousFilePath != null) "continuousFilePath": continuousFilePath,
  };
}

@lazySingleton
class BackgroundDownloadService {
  static const MethodChannel _channel = MethodChannel(
    "com.ismail_hosen_james.al_quran_v3/downloads",
  );
  static const EventChannel _eventChannel = EventChannel(
    "com.ismail_hosen_james.al_quran_v3/download_events",
  );

  static const String progressChannelKey = "quran_downloads_progress_v1";
  static const String statusChannelKey = "quran_downloads_status_v1";

  static const int mushafNotifId = 74001;
  static const int audioNotifId = 74002;
  static const int setupNotifId = 74003;

  final StreamController<MushafDownloadSnapshot> _mushafController =
      StreamController<MushafDownloadSnapshot>.broadcast();
  final StreamController<AudioDownloadSnapshot> _audioController =
      StreamController<AudioDownloadSnapshot>.broadcast();
  final StreamController<SetupDownloadSnapshot> _setupController =
      StreamController<SetupDownloadSnapshot>.broadcast();
  final StreamController<String> _navController =
      StreamController<String>.broadcast();

  StreamSubscription<dynamic>? _eventSubscription;
  final Map<int, DateTime> _lastLocalProgressAt = {};

  bool get isNativeAndroidSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool get isIosLocalNotificationSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Stream<MushafDownloadSnapshot> get mushafEvents {
    ensureListening();
    return _mushafController.stream;
  }

  Stream<MushafDownloadSnapshot> mushafEventsFor(String mushafId) =>
      mushafEvents.where((event) => event.mushafId == mushafId);

  Stream<AudioDownloadSnapshot> get audioEvents {
    ensureListening();
    return _audioController.stream;
  }

  Stream<SetupDownloadSnapshot> get setupEvents {
    ensureListening();
    return _setupController.stream;
  }

  Stream<String> get navigationEvents {
    ensureListening();
    return _navController.stream;
  }

  void ensureListening() {
    if (!isNativeAndroidSupported || _eventSubscription != null) return;
    try {
      _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
        _handleNativeEvent,
        onError: (Object error) {
          log("Native download stream error: $error", name: "BackgroundDL");
        },
      );
    } catch (e) {
      log("Unable to attach download event channel: $e", name: "BackgroundDL");
    }
  }

  void _handleNativeEvent(dynamic raw) {
    if (raw is! Map) return;
    final type = raw["type"]?.toString();
    switch (type) {
      case "mushaf":
        _mushafController.add(MushafDownloadSnapshot.fromMap(raw));
        break;
      case "audio":
        _audioController.add(AudioDownloadSnapshot.fromMap(raw));
        break;
      case "setup":
        _setupController.add(SetupDownloadSnapshot.fromMap(raw));
        break;
      case "navigate":
        final target = raw["target"]?.toString();
        if (target != null && target.isNotEmpty) {
          _navController.add(target);
        }
        break;
    }
  }

  Future<void> ensureNotificationPermission() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }
    try {
      final status = await Permission.notification.status;
      if (!status.isGranted) {
        await Permission.notification.request();
      }
    } catch (_) {}
  }

  Future<DownloadSnapshot> getSnapshot() async {
    if (!isNativeAndroidSupported) return const DownloadSnapshot();
    ensureListening();
    try {
      final res = await _channel.invokeMethod<dynamic>("getDownloadSnapshot");
      if (res is Map) {
        final mushafs = <String, MushafDownloadSnapshot>{};
        final rawMushafs = res["mushafs"];
        if (rawMushafs is Map) {
          for (final entry in rawMushafs.entries) {
            final key = entry.key.toString();
            if (entry.value is Map) {
              final mapCopy = Map<dynamic, dynamic>.from(entry.value as Map);
              mapCopy.putIfAbsent("mushafId", () => key);
              mushafs[key] = MushafDownloadSnapshot.fromMap(mapCopy);
            }
          }
        }
        return DownloadSnapshot(
          mushaf: MushafDownloadSnapshot.fromMap(res["mushaf"] as Map?),
          mushafs: mushafs,
          audio: AudioDownloadSnapshot.fromMap(res["audio"] as Map?),
          setup: SetupDownloadSnapshot.fromMap(res["setup"] as Map?),
        );
      }
    } catch (e) {
      log("getDownloadSnapshot failed: $e", name: "BackgroundDL");
    }
    return const DownloadSnapshot();
  }

  Future<String?> consumePendingNavigationTarget() async {
    if (!isNativeAndroidSupported) return null;
    try {
      return await _channel.invokeMethod<String>(
        "consumePendingNavigationTarget",
      );
    } catch (_) {
      return null;
    }
  }

  static int _mushafSlotOffset(String mushafId) {
    int hash = 0;
    for (final unit in mushafId.codeUnits) {
      hash = ((hash * 31) + unit) & 0x1FF;
    }
    return hash;
  }

  int iosProgressNotifIdFor(String mushafId) => mushafId == "uthmani"
      ? mushafNotifId
      : 74200 + _mushafSlotOffset(mushafId);

  int iosResultNotifIdFor(String mushafId) => mushafId == "uthmani"
      ? mushafNotifId + 100
      : 76200 + _mushafSlotOffset(mushafId);

  Future<void> startMushafDownload({
    String mushafId = "uthmani",
    String? title,
    String? resultTitle,
    String? resultBody,
    required String primaryUrl,
    required String fallbackUrl,
    required String zipFilePath,
    required String baseDirPath,
    required String readyMarkerFile,
  }) async {
    ensureListening();
    await _channel.invokeMethod<void>("startMushafDownload", {
      "mushafId": mushafId,
      "title": ?title,
      "resultTitle": ?resultTitle,
      "resultBody": ?resultBody,
      "primaryUrl": primaryUrl,
      "fallbackUrl": fallbackUrl,
      "zipFilePath": zipFilePath,
      "baseDirPath": baseDirPath,
      "readyMarkerFile": readyMarkerFile,
    });
  }

  Future<void> cancelMushafDownload({String mushafId = "uthmani"}) async {
    if (!isNativeAndroidSupported) return;
    try {
      await _channel.invokeMethod<void>("cancelMushafDownload", {
        "mushafId": mushafId,
      });
    } catch (_) {}
  }

  Future<void> startAudioDownload({
    required String reciterKey,
    required String reciterName,
    required bool isBulk,
    required List<AudioSurahDownloadTarget> surahs,
  }) async {
    ensureListening();
    final tempDir = await getTemporaryDirectory();
    final jobFile = File(
      p.join(
        tempDir.path,
        "audio_download_job_${DateTime.now().millisecondsSinceEpoch}.json",
      ),
    );
    await jobFile.writeAsString(
      jsonEncode({
        "reciterKey": reciterKey,
        "reciterName": reciterName,
        "isBulk": isBulk,
        "surahs": surahs.map((e) => e.toJson()).toList(),
      }),
    );

    await _channel.invokeMethod<void>("startAudioDownload", {
      "jobFilePath": jobFile.path,
    });
  }

  Future<void> cancelAudioDownload() async {
    if (!isNativeAndroidSupported) return;
    try {
      await _channel.invokeMethod<void>("cancelAudioDownload");
    } catch (_) {}
  }

  Future<void> startSetupDownload({required String jobFilePath}) async {
    ensureListening();
    await _channel.invokeMethod<void>("startSetupDownload", {
      "jobFilePath": jobFilePath,
    });
  }

  Future<void> cancelSetupDownload() async {
    if (!isNativeAndroidSupported) return;
    try {
      await _channel.invokeMethod<void>("cancelSetupDownload");
    } catch (_) {}
  }

  Future<void> updateSetupNotification({
    required double progress,
    required String stepName,
    required int stepIndex,
  }) async {
    if (!isNativeAndroidSupported) return;
    try {
      await _channel.invokeMethod<void>("updateSetupNotification", {
        "progress": progress,
        "stepName": stepName,
        "stepIndex": stepIndex,
      });
    } catch (_) {}
  }

  Future<void> finishSetupNotification({
    required bool success,
    required String message,
    bool showNotification = true,
  }) async {
    if (!isNativeAndroidSupported) return;
    try {
      await _channel.invokeMethod<void>("finishSetupNotification", {
        "success": success,
        "message": message,
        "showNotification": showNotification,
      });
    } catch (_) {}
  }

  Future<void> showIosProgressNotification({
    required int id,
    required String title,
    required String body,
    required double progress,
    bool force = false,
  }) async {
    if (!isIosLocalNotificationSupported) return;
    final now = DateTime.now();
    final prev = _lastLocalProgressAt[id];
    if (!force &&
        prev != null &&
        now.difference(prev) < const Duration(milliseconds: 800)) {
      return;
    }
    _lastLocalProgressAt[id] = now;
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: progressChannelKey,
          title: title,
          body: body,
          notificationLayout: NotificationLayout.ProgressBar,
          progress: (progress * 100).clamp(0.0, 100.0),
          locked: true,
          autoDismissible: false,
        ),
      );
    } catch (_) {}
  }

  Future<void> showIosResultNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!isIosLocalNotificationSupported) return;
    _lastLocalProgressAt.remove(id);
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: statusChannelKey,
          title: title,
          body: body,
          notificationLayout: NotificationLayout.Default,
          locked: false,
          autoDismissible: true,
        ),
      );
    } catch (_) {}
  }

  Future<void> cancelIosNotification(int id) async {
    if (!isIosLocalNotificationSupported) return;
    _lastLocalProgressAt.remove(id);
    try {
      await AwesomeNotifications().cancel(id);
    } catch (_) {}
  }

  @disposeMethod
  void dispose() {
    _eventSubscription?.cancel();
    _mushafController.close();
    _audioController.close();
    _setupController.close();
    _navController.close();
  }
}
