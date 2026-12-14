import "dart:async";
import "dart:io";

import "package:flutter/services.dart";
import "package:path/path.dart" as p;

/// Decodes downloaded KFGQPC `.woff2` fonts into cached `.ttf` files and loads
/// them into Flutter's [FontLoader] for native Mushaf rendering on Linux.
class MushafLinuxFontService {
  MushafLinuxFontService._();

  static const MethodChannel _channel = MethodChannel("al_quran/woff2");

  static final Set<String> _loadedFamilies = <String>{};
  static final Map<String, Future<String?>> _inFlight =
      <String, Future<String?>>{};

  static String bismillahFamily(String baseDirPath) =>
      "MushafBismillah_${baseDirPath.hashCode}";

  static String surahHeaderFamily(String baseDirPath) =>
      "MushafSurahHeader_${baseDirPath.hashCode}";

  static String pageFamily(String baseDirPath, int pageNumber) =>
      "MushafPage_${baseDirPath.hashCode}_$pageNumber";

  static Future<bool> ensureBaseFontsLoaded(String baseDirPath) async {
    final results = await Future.wait<String?>([
      _ensureFontLoaded(
        baseDirPath: baseDirPath,
        fontFileBase: "bismillah",
        familyName: bismillahFamily(baseDirPath),
      ),
      _ensureFontLoaded(
        baseDirPath: baseDirPath,
        fontFileBase: "NeoHeader_COLOR-Regular",
        familyName: surahHeaderFamily(baseDirPath),
      ),
    ]);
    return results.every((family) => family != null);
  }

  static Future<String?> ensurePageFontLoaded(
    String baseDirPath,
    int pageNumber,
  ) {
    final safePage = pageNumber.clamp(1, 604);
    return _ensureFontLoaded(
      baseDirPath: baseDirPath,
      fontFileBase: "p$safePage",
      familyName: pageFamily(baseDirPath, safePage),
    );
  }

  static void prefetchNeighborPages(String baseDirPath, int pageNumber) {
    if (pageNumber + 1 <= 604) {
      unawaited(ensurePageFontLoaded(baseDirPath, pageNumber + 1));
    }
    if (pageNumber - 1 >= 1) {
      unawaited(ensurePageFontLoaded(baseDirPath, pageNumber - 1));
    }
  }

  static Future<String?> _ensureFontLoaded({
    required String baseDirPath,
    required String fontFileBase,
    required String familyName,
  }) {
    if (_loadedFamilies.contains(familyName)) {
      return Future<String?>.value(familyName);
    }

    final existing = _inFlight[familyName];
    if (existing != null) {
      return existing;
    }

    final future = _loadOrDecodeFont(
      baseDirPath: baseDirPath,
      fontFileBase: fontFileBase,
      familyName: familyName,
    );
    _inFlight[familyName] = future;
    return future.whenComplete(() {
      if (identical(_inFlight[familyName], future)) {
        _inFlight.remove(familyName);
      }
    });
  }

  static Future<String?> _loadOrDecodeFont({
    required String baseDirPath,
    required String fontFileBase,
    required String familyName,
  }) async {
    try {
      final ttfFile = await _resolveOrConvertTtfFile(
        baseDirPath: baseDirPath,
        fontFileBase: fontFileBase,
      );
      if (ttfFile == null || !await ttfFile.exists()) {
        return null;
      }

      final bytes = await ttfFile.readAsBytes();
      if (bytes.isEmpty) return null;

      final loader = FontLoader(familyName)
        ..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
      await loader.load();
      _loadedFamilies.add(familyName);
      return familyName;
    } catch (_) {
      return null;
    }
  }

  static Future<File?> _resolveOrConvertTtfFile({
    required String baseDirPath,
    required String fontFileBase,
  }) async {
    final ttfDirPath = p.join(baseDirPath, "fonts_ttf");
    final cachedTtf = File(p.join(ttfDirPath, "$fontFileBase.ttf"));
    if (await cachedTtf.exists() && await cachedTtf.length() > 0) {
      return cachedTtf;
    }

    final directTtf = File(p.join(baseDirPath, "fonts", "$fontFileBase.ttf"));
    if (await directTtf.exists() && await directTtf.length() > 0) {
      return directTtf;
    }

    final woff2File = File(p.join(baseDirPath, "fonts", "$fontFileBase.woff2"));
    if (!await woff2File.exists()) {
      return null;
    }

    await Directory(ttfDirPath).create(recursive: true);

    final convertedViaNative = await _convertWithNativeChannel(
      woff2File.path,
      cachedTtf.path,
    );
    if (convertedViaNative &&
        await cachedTtf.exists() &&
        await cachedTtf.length() > 0) {
      return cachedTtf;
    }

    final convertedViaCli = await _convertWithCliFallback(
      woff2File,
      cachedTtf,
    );
    if (convertedViaCli &&
        await cachedTtf.exists() &&
        await cachedTtf.length() > 0) {
      return cachedTtf;
    }

    return null;
  }

  static Future<bool> _convertWithNativeChannel(
    String inputPath,
    String outputPath,
  ) async {
    try {
      final result = await _channel.invokeMethod<bool>("convertWoff2File", {
        "inputPath": inputPath,
        "outputPath": outputPath,
      });
      return result == true;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _convertWithCliFallback(
    File woff2File,
    File targetTtf,
  ) async {
    Directory? tempDir;
    try {
      tempDir = await Directory.systemTemp.createTemp("mushaf_woff2_");
      final tempWoff2 = File(
        p.join(tempDir.path, p.basename(woff2File.path)),
      );
      await woff2File.copy(tempWoff2.path);

      final result = await Process.run("woff2_decompress", [tempWoff2.path]);
      if (result.exitCode != 0) return false;

      final generatedTtf = File(
        p.join(
          tempDir.path,
          "${p.basenameWithoutExtension(woff2File.path)}.ttf",
        ),
      );
      if (!await generatedTtf.exists() || await generatedTtf.length() == 0) {
        return false;
      }

      await generatedTtf.copy(targetTtf.path);
      return true;
    } catch (_) {
      return false;
    } finally {
      if (tempDir != null && await tempDir.exists()) {
        try {
          await tempDir.delete(recursive: true);
        } catch (_) {}
      }
    }
  }
}
