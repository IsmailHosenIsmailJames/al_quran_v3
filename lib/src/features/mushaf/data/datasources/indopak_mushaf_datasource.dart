import "dart:async";
import "dart:io";
import "dart:isolate";

import "package:archive/archive_io.dart";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:injectable/injectable.dart";
import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";
import "package:shared_preferences/shared_preferences.dart";

class IndoPakDownloadCancelledException implements Exception {
  const IndoPakDownloadCancelledException();

  @override
  String toString() => "Indo-Pak Mushaf download cancelled";
}

@lazySingleton
class IndoPakMushafDataSource {
  static const int totalPages = 847;
  static const String baseRemoteUrl =
      "https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev/mushaf/indopak";
  static const String offlineZipUrl = "$baseRemoteUrl/indopak_13line.zip";
  static const String previewImageUrl = "$baseRemoteUrl/preview.webp";
  static const String folderName = "mushaf_indopak";
  static const String readyMarkerFile = ".indopak_ready";
  static const String _lastPageKey = "indopak_mushaf_last_page";

  static String pageFilePath(String basePath, int page) {
    final safe = page.clamp(1, totalPages);
    return p.join(basePath, "pages", "${safe.toString().padLeft(3, '0')}.webp");
  }

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(minutes: 5),
      sendTimeout: const Duration(seconds: 60),
    ),
  );

  CancelToken? _offlineCancelToken;
  Future<void>? _activeOfflineDownload;

  bool get isDownloadingOffline => _activeOfflineDownload != null;

  Future<String> getBasePath() async {
    if (kIsWeb) return "";
    final rootDir = await getApplicationDocumentsDirectory();
    return p.join(rootDir.path, folderName);
  }

  Future<bool> isMushafDownloaded() async {
    if (kIsWeb) return false;
    final basePath = await getBasePath();
    final marker = File(p.join(basePath, readyMarkerFile));
    if (!await marker.exists()) return false;

    final firstPage = File(pageFilePath(basePath, 1));
    final lastPage = File(pageFilePath(basePath, totalPages));
    if (!await firstPage.exists() || !await lastPage.exists()) return false;

    return await firstPage.length() > 0 && await lastPage.length() > 0;
  }

  void cancelOfflineDownload() {
    _offlineCancelToken?.cancel("Download cancelled by user");
  }

  Future<void> downloadFullOfflinePackage({
    required void Function(double progress, String status) onProgress,
  }) {
    final existing = _activeOfflineDownload;
    if (existing != null) return existing;

    final future = _runFullOfflineDownload(onProgress: onProgress);
    _activeOfflineDownload = future;
    return future.whenComplete(() {
      if (identical(_activeOfflineDownload, future)) {
        _activeOfflineDownload = null;
      }
    });
  }

  Future<void> _runFullOfflineDownload({
    required void Function(double progress, String status) onProgress,
  }) async {
    if (kIsWeb) return;
    final rootDir = await getApplicationDocumentsDirectory();
    final baseDirPath = await getBasePath();
    final zipFilePath = p.join(rootDir.path, "indopak_13line.zip");

    final cancelToken = CancelToken();
    _offlineCancelToken = cancelToken;

    await Directory(baseDirPath).create(recursive: true);
    onProgress(0.0, "Downloading Indo-Pak Mushaf...");

    try {
      await _dio.download(
        offlineZipUrl,
        zipFilePath,
        cancelToken: cancelToken,
        deleteOnError: true,
        onReceiveProgress: (count, total) {
          if (total > 0) {
            onProgress(
              (count / total) * 0.75,
              "Downloading Indo-Pak Mushaf...",
            );
          }
        },
      );

      if (cancelToken.isCancelled) {
        throw const IndoPakDownloadCancelledException();
      }

      onProgress(0.80, "Extracting pages...");
      await Isolate.run(
        () => _extractIndoPakZipInIsolate(zipFilePath, baseDirPath),
      );
      onProgress(1.0, "Done");
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        throw const IndoPakDownloadCancelledException();
      }
      rethrow;
    } finally {
      if (identical(_offlineCancelToken, cancelToken)) {
        _offlineCancelToken = null;
      }
      final zipFile = File(zipFilePath);
      if (await zipFile.exists()) {
        try {
          await zipFile.delete();
        } catch (_) {}
      }
    }
  }

  Future<void> deleteAllData() async {
    if (kIsWeb) return;
    final basePath = await getBasePath();
    final directory = Directory(basePath);
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  Future<int> getLastReadPage() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt(_lastPageKey) ?? 1).clamp(1, totalPages);
  }

  Future<void> saveLastReadPage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastPageKey, page.clamp(1, totalPages));
  }
}

void _extractIndoPakZipInIsolate(String zipFilePath, String baseDirPath) {
  final canonicalBase = p.normalize(p.absolute(baseDirPath));
  final inputStream = InputFileStream(zipFilePath);
  try {
    final archive = ZipDecoder().decodeStream(inputStream);
    try {
      for (final file in archive) {
        final filename = file.name.replaceAll("\\", "/");
        if (filename.trim().isEmpty) continue;

        final targetPath = p.normalize(p.join(canonicalBase, filename));
        if (targetPath != canonicalBase &&
            !p.isWithin(canonicalBase, targetPath)) {
          continue;
        }

        if (file.isFile) {
          Directory(p.dirname(targetPath)).createSync(recursive: true);
          final out = OutputFileStream(targetPath);
          try {
            file.writeContent(out);
          } finally {
            out.closeSync();
          }
        } else {
          Directory(targetPath).createSync(recursive: true);
        }
      }
      File(
        p.join(canonicalBase, IndoPakMushafDataSource.readyMarkerFile),
      ).writeAsStringSync("ok");
    } finally {
      archive.clearSync();
    }
  } finally {
    inputStream.closeSync();
  }
}
