import "dart:io";
import "package:flutter/services.dart";
import "package:injectable/injectable.dart";
import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";
import "package:shared_preferences/shared_preferences.dart";

@lazySingleton
class MushafLocalDataSource {
  static const String _lastPageKey = "kfgqpc_mushaf_last_page";
  static const String folderName = "mushaf_demo_data";
  static const String readyMarkerFile = ".mushaf_ready";
  static const String bundledIndexAssetPath = "assets/mushaf/index.html";

  Future<String> getMushafBasePath() async {
    final rootDir = await getApplicationDocumentsDirectory();
    return p.join(rootDir.path, folderName);
  }

  Future<bool> isMushafDownloaded() async {
    final basePath = await getMushafBasePath();
    final directory = Directory(basePath);
    if (!await directory.exists()) return false;

    const requiredRelativePaths = <String>[
      "index.html",
      "script/quran_pages.json",
      "surah_name.json",
      "fonts/p1.woff2",
      "fonts/p604.woff2",
    ];
    for (final rel in requiredRelativePaths) {
      final file = File(p.join(basePath, rel));
      if (!await file.exists()) {
        return false;
      }
    }
    return true;
  }

  /// Ensures the downloaded Mushaf folder uses the latest bundled HTML viewer
  /// so existing users receive reader upgrades without re-downloading 50 MB of fonts.
  Future<void> syncBundledIndexHtml([String? overrideBasePath]) async {
    try {
      final basePath = overrideBasePath ?? await getMushafBasePath();
      final dir = Directory(basePath);
      if (!await dir.exists()) return;

      final bundledHtml = await rootBundle.loadString(bundledIndexAssetPath);
      final targetFile = File(p.join(basePath, "index.html"));
      if (await targetFile.exists()) {
        final existing = await targetFile.readAsString();
        if (existing == bundledHtml) return;
      }
      await targetFile.writeAsString(bundledHtml);
    } catch (_) {
      // Non-fatal: falls back to the index.html already extracted on disk.
    }
  }

  Future<void> deleteMushafData() async {
    final basePath = await getMushafBasePath();
    final directory = Directory(basePath);
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  Future<int> getLastReadPage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_lastPageKey) ?? 1;
  }

  Future<void> saveLastReadPage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastPageKey, page);
  }
}
