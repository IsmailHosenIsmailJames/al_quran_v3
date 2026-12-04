import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:al_quran_v3/src/core/api/apis_urls.dart';
import 'package:al_quran_v3/src/core/services/platform_services.dart';
import 'package:al_quran_v3/src/core/utils/encode_decode.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;

Map<String, dynamic>? _decodeLocationJson(String compressedText) {
  final String jsonString = decodeBZip2String(compressedText);
  final decoded = jsonDecode(jsonString);
  if (decoded is Map<String, dynamic>) return decoded;
  if (decoded is Map) return Map<String, dynamic>.from(decoded);
  return null;
}

class LocationResourcesFunction {
  static const String _fileName = 'worldcities.json.txt';
  static Map<String, dynamic>? _cachedLocationData;

  @visibleForTesting
  static void setCachedLocationDataForTest(Map<String, dynamic>? data) {
    _cachedLocationData = data == null ? null : Map<String, dynamic>.from(data);
  }

  static void clearCache() {
    _cachedLocationData = null;
  }

  static Future<bool> downloadLocationResources({
    BuildContext? context,
    bool isSetupProcess = false,
  }) async {
    try {
      final response = await http
          .get(Uri.parse("${ApisUrls.base}locations/compressed/$_fileName"))
          .timeout(const Duration(seconds: 25));

      if (response.statusCode == 200) {
        return await saveLocationResourceFromText(response.body);
      }
      return false;
    } catch (e) {
      debugPrint("Error downloading location resources: $e");
      return false;
    }
  }

  static Future<bool> saveLocationResourceFromText(String compressedText) async {
    try {
      final String? appDataPath = await getApplicationDataPath();
      if (appDataPath == null) return false;

      final file = File(path.join(appDataPath, _fileName));
      if (!await file.parent.exists()) {
        await file.parent.create(recursive: true);
      }

      await file.writeAsString(compressedText);
      _cachedLocationData = null;
      return true;
    } catch (e) {
      debugPrint("Error saving location resources: $e");
      return false;
    }
  }

  /// Returns cached in-memory location data if already parsed, or reads & decodes
  /// from disk in a background isolate so the UI thread stays jank-free.
  static Future<Map<String, dynamic>?> loadLocationResources() async {
    if (_cachedLocationData != null) {
      return _cachedLocationData;
    }
    try {
      final String? appDataPath = await getApplicationDataPath();
      if (appDataPath == null) return null;

      final file = File(path.join(appDataPath, _fileName));
      if (!await file.exists()) {
        return null;
      }

      final String compressedText = await file.readAsString();
      final decoded = await Isolate.run(
        () => _decodeLocationJson(compressedText),
      );
      if (decoded != null) {
        _cachedLocationData = decoded;
      }
      return decoded;
    } catch (e) {
      debugPrint("Error loading location resources: $e");
      return null;
    }
  }

  /// Loads only from memory or local disk cache without triggering network I/O.
  static Future<Map<String, dynamic>?> loadLocalOnlyIfCached() async {
    if (_cachedLocationData != null) return _cachedLocationData;
    return loadLocationResources();
  }
}
