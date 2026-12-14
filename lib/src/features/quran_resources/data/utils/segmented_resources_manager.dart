import "dart:convert";
import "dart:developer";

import "package:al_quran_v3/src/core/api/apis_urls.dart";
import "package:al_quran_v3/src/core/utils/encode_decode.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/data/utils/get_segments_supported_reciters.dart";
import "package:dio/dio.dart" as dio;
import "package:flutter/foundation.dart";
import "package:flutter/widgets.dart";
import "package:hive_ce_flutter/hive_flutter.dart";

class SurahAyahTiming {
  final String ayahKey;
  final int surahNumber;
  final int ayahNumber;
  final int startMs;
  final int endMs;
  final int durationMs;
  final List<List<int>> segments;

  const SurahAyahTiming({
    required this.ayahKey,
    required this.surahNumber,
    required this.ayahNumber,
    required this.startMs,
    required this.endMs,
    required this.durationMs,
    required this.segments,
  });
}

class SurahPreambleMeta {
  final int surahNumber;
  final int totalDurationMs;
  final bool hasIstiadha;
  final int? istiadhaStartMs;
  final int? istiadhaEndMs;
  final bool hasBasmala;
  final int? basmalaStartMs;
  final int? basmalaEndMs;

  const SurahPreambleMeta({
    required this.surahNumber,
    required this.totalDurationMs,
    this.hasIstiadha = false,
    this.istiadhaStartMs,
    this.istiadhaEndMs,
    this.hasBasmala = false,
    this.basmalaStartMs,
    this.basmalaEndMs,
  });

  factory SurahPreambleMeta.fromMap(Map<dynamic, dynamic> map) {
    final preamble = map["preamble"] is Map ? map["preamble"] as Map : const {};
    final ist = preamble["istiadha"] is Map ? preamble["istiadha"] as Map : null;
    final bas = preamble["basmala"] is Map ? preamble["basmala"] as Map : null;
    return SurahPreambleMeta(
      surahNumber: (map["surah_number"] as num?)?.toInt() ?? 1,
      totalDurationMs: (map["total_duration_ms"] as num?)?.toInt() ?? 0,
      hasIstiadha: preamble["has_istiadha"] == true,
      istiadhaStartMs: (ist?["start_ms"] as num?)?.toInt(),
      istiadhaEndMs: (ist?["end_ms"] as num?)?.toInt(),
      hasBasmala: preamble["has_basmala"] == true,
      basmalaStartMs: (bas?["start_ms"] as num?)?.toInt(),
      basmalaEndMs: (bas?["end_ms"] as num?)?.toInt(),
    );
  }
}

class SegmentedResourcesManager {
  static const String _selectedBox = "selected_segmented_recitation_box";
  static const String _allBoxKey = "segmented_recitation_boxes";
  static const String _metaKey = "meta_data";
  static const String _surahsMetaKey = "__surahs_meta__";
  static Box? _segmentsBox;
  static final dio.Dio _dio = dio.Dio(
    dio.BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 45),
    ),
  );

  static Map segmentsCache = {};
  static final Map<int, List<SurahAyahTiming>> _surahTimingsCache = {};
  static Map<int, SurahPreambleMeta>? _surahsMetaCache;

  static void _clearInMemoryCaches() {
    segmentsCache.clear();
    _surahTimingsCache.clear();
    _surahsMetaCache = null;
  }

  static Future<void> init() async {
    if (!Hive.isBoxOpen("user")) {
      await Hive.openBox("user");
    }
    String? selectedBox = getSelectedDataBoxName();
    if (selectedBox != null && await Hive.boxExists(selectedBox)) {
      await changeSelectedBox(selectedBox);
    }
  }

  static bool isBoxLoadedForUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    if (_segmentsBox == null || !_segmentsBox!.isOpen) return false;
    return _segmentsBox!.name == praseStringToBoxName(url);
  }

  static List? getAyahSegments(String ayahKey) {
    if (_segmentsBox == null || !_segmentsBox!.isOpen) return null;
    final data = segmentsCache[ayahKey];
    if (data != null) {
      if (data == -1) return null;
      if (data is List) return data;
    }
    dynamic audioTimeStamp =
        data ?? _segmentsBox?.get(ayahKey, defaultValue: null);

    if (!segmentsCache.containsKey(ayahKey)) {
      segmentsCache[ayahKey] = audioTimeStamp ?? -1;
    }

    List<List>? segments;
    if (audioTimeStamp != null &&
        audioTimeStamp is Map &&
        audioTimeStamp["segments"] is List) {
      segments = List<List>.from(
        (audioTimeStamp["segments"] as List).map((e) => e is List ? e : []),
      );
    }
    return segments;
  }

  static SurahAyahTiming? getSurahAyahTiming(String ayahKey) {
    if (_segmentsBox == null || !_segmentsBox!.isOpen) return null;
    final raw = _segmentsBox?.get(ayahKey, defaultValue: null);
    if (raw is! Map) return null;
    final start = (raw["start_ms"] as num?)?.toInt();
    final end = (raw["end_ms"] as num?)?.toInt();
    if (start == null || end == null) return null;

    final parts = ayahKey.split(":");
    final sNum =
        (raw["surah_number"] as num?)?.toInt() ??
        (int.tryParse(parts.first) ?? 1);
    final aNum =
        (raw["ayah_number"] as num?)?.toInt() ??
        (int.tryParse(parts.last) ?? 1);
    final duration = (raw["duration"] as num?)?.toInt() ?? (end - start);
    final rawSegs = raw["segments"];
    final List<List<int>> segs = [];
    if (rawSegs is List) {
      for (final item in rawSegs) {
        if (item is List && item.length >= 3) {
          final w = (item[0] as num?)?.toInt();
          final s = (item[1] as num?)?.toInt();
          final e = (item[2] as num?)?.toInt();
          if (w != null && s != null && e != null) {
            segs.add([w, s, e]);
          }
        }
      }
    }
    return SurahAyahTiming(
      ayahKey: ayahKey,
      surahNumber: sNum,
      ayahNumber: aNum,
      startMs: start,
      endMs: end,
      durationMs: duration,
      segments: segs,
    );
  }

  static List<SurahAyahTiming> getSurahAyahTimings(int surahNumber) {
    final cached = _surahTimingsCache[surahNumber];
    if (cached != null) return cached;
    if (_segmentsBox == null || !_segmentsBox!.isOpen) return const [];

    final List<SurahAyahTiming> list = [];
    int ayah = 1;
    while (true) {
      final key = "$surahNumber:$ayah";
      final timing = getSurahAyahTiming(key);
      if (timing == null) break;
      list.add(timing);
      ayah++;
    }
    if (list.isNotEmpty) {
      _surahTimingsCache[surahNumber] = list;
    }
    return list;
  }

  /// Resolves [positionMs] within [surahNumber] using binary search over
  /// surah-level ayah intervals. Returns active ayah key and optional preamble
  /// label if playback is before Ayah 1 begins.
  static ({String? ayahKey, String? preambleLabel, bool inPreamble})
  resolvePositionInSurah(int surahNumber, int positionMs) {
    final timings = getSurahAyahTimings(surahNumber);
    if (timings.isEmpty) {
      return (ayahKey: null, preambleLabel: null, inPreamble: false);
    }

    if (positionMs < timings.first.startMs) {
      final meta = getSurahMeta(surahNumber);
      String? label;
      if (meta != null) {
        if (meta.hasIstiadha &&
            meta.istiadhaStartMs != null &&
            meta.istiadhaEndMs != null &&
            positionMs >= meta.istiadhaStartMs! &&
            positionMs <= meta.istiadhaEndMs!) {
          label = "Isti'adha";
        } else if (meta.hasBasmala &&
            meta.basmalaStartMs != null &&
            meta.basmalaEndMs != null &&
            positionMs >= meta.basmalaStartMs! &&
            positionMs <= meta.basmalaEndMs!) {
          label = "Bismillah";
        }
      }
      return (
        ayahKey: timings.first.ayahKey,
        preambleLabel: label,
        inPreamble: true,
      );
    }

    int lo = 0;
    int hi = timings.length - 1;
    int bestIdx = 0;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final t = timings[mid];
      if (positionMs < t.startMs) {
        hi = mid - 1;
      } else if (positionMs >= t.endMs) {
        bestIdx = mid;
        lo = mid + 1;
      } else {
        return (ayahKey: t.ayahKey, preambleLabel: null, inPreamble: false);
      }
    }
    return (
      ayahKey: timings[bestIdx].ayahKey,
      preambleLabel: null,
      inPreamble: false,
    );
  }

  static int? getWordStartMs(String wordKey) {
    final parts = wordKey.split(":");
    if (parts.length != 3) return null;
    final ayahKey = "${parts[0]}:${parts[1]}";
    final wordNum = int.tryParse(parts[2]);
    if (wordNum == null) return null;
    final timing = getSurahAyahTiming(ayahKey);
    if (timing == null) return null;
    for (final seg in timing.segments) {
      if (seg.length >= 3 && seg[0] == wordNum) {
        return seg[1];
      }
    }
    return null;
  }

  static SurahPreambleMeta? getSurahMeta(int surahNumber) {
    if (_surahsMetaCache != null) {
      return _surahsMetaCache![surahNumber];
    }
    if (_segmentsBox == null || !_segmentsBox!.isOpen) return null;
    final raw = _segmentsBox?.get(_surahsMetaKey, defaultValue: null);
    if (raw is! List) return null;

    final parsed = <int, SurahPreambleMeta>{};
    for (final item in raw) {
      if (item is Map) {
        final meta = SurahPreambleMeta.fromMap(item);
        parsed[meta.surahNumber] = meta;
      }
    }
    _surahsMetaCache = parsed;
    return parsed[surahNumber];
  }

  static ReciterInfoModel? getOpenSegmentsReciter() {
    if (_segmentsBox == null || !_segmentsBox!.isOpen) {
      String? selectedBox = getSelectedDataBoxName();
      if (selectedBox != null && Hive.isBoxOpen(selectedBox)) {
        _segmentsBox = Hive.box(selectedBox);
      }
    }
    if (_segmentsBox == null || !_segmentsBox!.isOpen) {
      return null;
    }

    final rawMeta = _segmentsBox?.get(_metaKey, defaultValue: null);
    if (rawMeta != null) {
      try {
        if (rawMeta is Map) {
          return ReciterInfoModel.fromJson(Map<String, dynamic>.from(rawMeta));
        } else if (rawMeta is String) {
          final decoded = jsonDecode(rawMeta);
          if (decoded is Map) {
            return ReciterInfoModel.fromJson(
              Map<String, dynamic>.from(decoded),
            );
          }
        }
      } catch (e) {
        log(
          "Error parsing open segments reciter metadata: $e",
          name: "SegmentedResourcesManager",
        );
      }
    }

    // Fallback: match from getSegmentsSupportedReciters based on box name
    String? currentBoxName = _segmentsBox?.name ?? getSelectedDataBoxName();
    if (currentBoxName != null) {
      try {
        final supported = getSegmentsSupportedReciters();
        return supported.cast<ReciterInfoModel?>().firstWhere(
          (reciter) =>
              reciter != null &&
              ((reciter.segmentsUrl != null &&
                      praseStringToBoxName(reciter.segmentsUrl!) ==
                          currentBoxName) ||
                  (reciter.surahSegmentsUrl != null &&
                      praseStringToBoxName(reciter.surahSegmentsUrl!) ==
                          currentBoxName)),
          orElse: () => null,
        );
      } catch (_) {}
    }

    return null;
  }

  static Future<void> closeAllBoxes() async {
    List<String> boxesNames = getDownloadedBoxesNames();
    for (String boxName in boxesNames) {
      if (Hive.isBoxOpen(boxName)) {
        await Hive.box(boxName).close();
      }
    }
    _segmentsBox = null;
    _clearInMemoryCaches();
  }

  /// Clears active in-memory & selected segment box (used when switching to a
  /// reciter without word segmentation so stale timings never bleed over).
  static Future<void> clearActiveBox() async {
    _clearInMemoryCaches();
    if (_segmentsBox != null && _segmentsBox!.isOpen) {
      try {
        await _segmentsBox!.close();
      } catch (_) {}
    }
    _segmentsBox = null;
    if (Hive.isBoxOpen("user")) {
      await Hive.box("user").delete(_selectedBox);
    }
  }

  static String? getSelectedDataBoxName() {
    if (!Hive.isBoxOpen("user")) return null;
    return Hive.box("user").get(_selectedBox, defaultValue: null);
  }

  static Future<void> saveSelectedBox(String boxName) async {
    if (!Hive.isBoxOpen("user")) {
      await Hive.openBox("user");
    }
    await Hive.box("user").put(_selectedBox, boxName);
  }

  static List<String> getDownloadedBoxesNames() {
    if (!Hive.isBoxOpen("user")) return [];
    return List<String>.from(
      Hive.box("user").get(_allBoxKey, defaultValue: []),
    );
  }

  static Future<void> changeSelectedBox(String toOpenBox) async {
    // Close other opened boxes
    List<String> boxesNames = getDownloadedBoxesNames();
    for (String boxName in boxesNames) {
      if (boxName != toOpenBox && Hive.isBoxOpen(boxName)) {
        await Hive.box(boxName).close();
      }
    }
    // Save selected box to user DB
    await saveSelectedBox(toOpenBox);
    // Open selected box
    if (Hive.isBoxOpen(toOpenBox)) {
      _segmentsBox = Hive.box(toOpenBox);
    } else {
      _segmentsBox = await Hive.openBox(toOpenBox);
    }
    _clearInMemoryCaches();
  }

  static Future<bool> downloadResources(
    BuildContext? context,
    String url, {
    ReciterInfoModel? reciterMeta,
    void Function(double? percentage, String processName)? onProgress,
  }) async {
    if (url.trim().isEmpty) return false;

    final String rawUrl = url.trim();
    final String boxName = praseStringToBoxName(rawUrl);

    if (await isAlreadyDownloaded(rawUrl)) {
      await changeSelectedBox(boxName);
      await ensureSurahsMetaLoaded(reciterMeta);
      return true;
    }

    final String fullUrl = rawUrl.startsWith("http")
        ? rawUrl
        : "${ApisUrls.base}$rawUrl";

    try {
      final response = await _dio.get(fullUrl);
      if (response.statusCode == 200 && response.data != null) {
        final saved = await _saveSegmentsPayload(
          rawUrl: rawUrl,
          boxName: boxName,
          compressedText: response.data.toString(),
          reciterMeta: reciterMeta,
          onProgress: onProgress,
        );
        if (saved) {
          await ensureSurahsMetaLoaded(reciterMeta);
        }
        return saved;
      }
      return false;
    } catch (e, s) {
      log(
        "Failed to download/decode audio segments ($fullUrl): $e",
        stackTrace: s,
        name: "SegmentedResourcesManager",
      );
      return false;
    }
  }

  static Future<void> ensureSurahsMetaLoaded(
    ReciterInfoModel? reciterMeta,
  ) async {
    final metaUrl = reciterMeta?.surahsMetaUrl?.trim();
    if (metaUrl == null || metaUrl.isEmpty) return;
    if (_segmentsBox == null || !_segmentsBox!.isOpen) return;
    if (_segmentsBox!.containsKey(_surahsMetaKey)) return;

    try {
      final response = await _dio.get(
        metaUrl,
        options: dio.Options(
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 8),
        ),
      );
      if (response.statusCode == 200 && response.data != null) {
        final dynamic decoded = response.data is String
            ? jsonDecode(response.data as String)
            : response.data;
        if (decoded is List) {
          await _segmentsBox!.put(_surahsMetaKey, decoded);
          _surahsMetaCache = null;
        }
      }
    } catch (e) {
      log(
        "Failed to download surahs_meta.json ($metaUrl): $e",
        name: "SegmentedResourcesManager",
      );
    }
  }

  static Future<bool> importResourcesFromText({
    required String url,
    required String compressedText,
    ReciterInfoModel? reciterMeta,
    void Function(double? percentage, String processName)? onProgress,
  }) async {
    if (url.trim().isEmpty) return false;
    final String rawUrl = url.trim();
    final String boxName = praseStringToBoxName(rawUrl);

    if (await isAlreadyDownloaded(rawUrl)) {
      await changeSelectedBox(boxName);
      await ensureSurahsMetaLoaded(reciterMeta);
      return true;
    }

    final saved = await _saveSegmentsPayload(
      rawUrl: rawUrl,
      boxName: boxName,
      compressedText: compressedText,
      reciterMeta: reciterMeta,
      onProgress: onProgress,
    );
    if (saved) {
      await ensureSurahsMetaLoaded(reciterMeta);
    }
    return saved;
  }

  static Future<bool> _saveSegmentsPayload({
    required String rawUrl,
    required String boxName,
    required String compressedText,
    ReciterInfoModel? reciterMeta,
    void Function(double? percentage, String processName)? onProgress,
  }) async {
    try {
      const processMsg = "Processing Audio Segments";
      onProgress?.call(null, processMsg);

      final Map segmentsInfo = await compute(
        (message) => jsonDecode(decodeBZip2String(message)),
        compressedText,
      );

      _segmentsBox = await Hive.openBox(boxName);
      final Map<dynamic, dynamic> batch = {};
      for (final ayahKey in segmentsInfo.keys) {
        batch[ayahKey] = segmentsInfo[ayahKey];
      }
      await _segmentsBox!.putAll(batch);

      // Save reciter metadata
      final ReciterInfoModel? resolvedMeta =
          reciterMeta ??
          getSegmentsSupportedReciters(mode: AudioPlaybackMode.continuous)
              .followedBy(
                getSegmentsSupportedReciters(
                  mode: AudioPlaybackMode.ayahByAyah,
                ),
              )
              .cast<ReciterInfoModel?>()
              .firstWhere(
                (r) =>
                    r != null &&
                    ((r.segmentsUrl != null &&
                            (r.segmentsUrl == rawUrl ||
                                rawUrl.endsWith(r.segmentsUrl!) ||
                                praseStringToBoxName(r.segmentsUrl!) ==
                                    boxName)) ||
                        (r.surahSegmentsUrl != null &&
                            (r.surahSegmentsUrl == rawUrl ||
                                rawUrl.endsWith(r.surahSegmentsUrl!) ||
                                praseStringToBoxName(r.surahSegmentsUrl!) ==
                                    boxName))),
                orElse: () => null,
              );
      if (resolvedMeta != null) {
        await _segmentsBox?.put(_metaKey, resolvedMeta.toJson());
      }

      // Track downloaded box
      final List<String> downloaded = getDownloadedBoxesNames();
      if (!downloaded.contains(boxName)) {
        downloaded.add(boxName);
        await Hive.box("user").put(_allBoxKey, downloaded);
      }

      await changeSelectedBox(boxName);
      return true;
    } catch (e, s) {
      log(
        "Failed to process audio segments ($rawUrl): $e",
        stackTrace: s,
        name: "SegmentedResourcesManager",
      );
      return false;
    }
  }

  static Future<bool> isAlreadyDownloaded(String url) async {
    if (url.trim().isEmpty) return false;
    return await Hive.boxExists(praseStringToBoxName(url));
  }

  static String praseStringToBoxName(String url) {
    final Uri uri = Uri.parse(url);
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length >= 2 && segments.last == "surah_segments.json.txt") {
      final slug = segments[segments.length - 2]
          .replaceAll(RegExp(r"[^a-zA-Z0-9]"), "_");
      return "surah_seg_$slug";
    }
    final last = segments.isNotEmpty ? segments.last : url;
    String boxName = last.replaceAll(RegExp(r"[^a-zA-Z0-9]"), "_");
    return boxName.isNotEmpty ? boxName : "default_box_name";
  }
}
