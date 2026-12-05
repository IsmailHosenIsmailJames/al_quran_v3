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

  static String pageUrl(int page) {
    final safe = page.clamp(1, totalPages);
    return "$baseRemoteUrl/pages/${safe.toString().padLeft(3, '0')}.webp";
  }

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(minutes: 5),
      sendTimeout: const Duration(seconds: 60),
    ),
  );

  final Map<int, Future<File?>> _inFlightPages = {};
  CancelToken? _offlineCancelToken;
  Future<void>? _activeOfflineDownload;

  bool get isDownloadingOffline => _activeOfflineDownload != null;

  Future<String> getBasePath() async {
    if (kIsWeb) return "";
    final rootDir = await getApplicationDocumentsDirectory();
    return p.join(rootDir.path, folderName);
  }

  String _pageFilePath(String basePath, int page) {
    final safe = page.clamp(1, totalPages);
    return p.join(basePath, "pages", "${safe.toString().padLeft(3, '0')}.webp");
  }

  /// Returns the cached page file if it already exists on disk and is non-empty.
  Future<File?> getCachedPageFile(int page) async {
    if (kIsWeb) return null;
    final basePath = await getBasePath();
    final file = File(_pageFilePath(basePath, page));
    if (await file.exists()) {
      final len = await file.length();
      if (len > 0) return file;
    }
    return null;
  }

  /// Fetches [page] from local disk cache or downloads it from R2 and caches
  /// it atomically so partial files are never persisted.
  Future<File?> fetchAndCachePage(int page) {
    if (kIsWeb) return Future.value(null);
    final safe = page.clamp(1, totalPages);
    final existing = _inFlightPages[safe];
    if (existing != null) return existing;

    final future = _fetchAndCachePageInternal(safe);
    _inFlightPages[safe] = future;
    return future.whenComplete(() {
      if (identical(_inFlightPages[safe], future)) {
        _inFlightPages.remove(safe);
      }
    });
  }

  Future<File?> _fetchAndCachePageInternal(int page) async {
    final cached = await getCachedPageFile(page);
    if (cached != null) return cached;

    final basePath = await getBasePath();
    final targetPath = _pageFilePath(basePath, page);
    final partPath = "$targetPath.part";

    await Directory(p.dirname(targetPath)).create(recursive: true);

    try {
      await _dio.download(
        pageUrl(page),
        partPath,
        deleteOnError: true,
        options: Options(receiveTimeout: const Duration(seconds: 30)),
      );
      final partFile = File(partPath);
      if (await partFile.exists() && await partFile.length() > 0) {
        final targetFile = File(targetPath);
        if (await targetFile.exists()) {
          await targetFile.delete();
        }
        return await partFile.rename(targetPath);
      }
    } catch (_) {
      final partFile = File(partPath);
      if (await partFile.exists()) {
        try {
          await partFile.delete();
        } catch (_) {}
      }
      rethrow;
    }
    return null;
  }

  /// Silently prefetches adjacent pages so page turns feel instantaneous.
  void prefetchAdjacentPages(int page) {
    if (kIsWeb) return;
    final candidates = <int>[
      page + 1,
      page + 2,
      page - 1,
    ].where((pNum) => pNum >= 1 && pNum <= totalPages);

    for (final pNum in candidates) {
      unawaited(
        fetchAndCachePage(pNum).then<void>((_) {}, onError: (_) {}),
      );
    }
  }

  Future<({bool isFullyDownloaded, int cachedPages})> getCacheStats() async {
    if (kIsWeb) return (isFullyDownloaded: false, cachedPages: 0);
    final basePath = await getBasePath();
    final marker = File(p.join(basePath, readyMarkerFile));
    final pagesDir = Directory(p.join(basePath, "pages"));

    int count = 0;
    if (await pagesDir.exists()) {
      await for (final entity in pagesDir.list(followLinks: false)) {
        if (entity is File && entity.path.endsWith(".webp")) {
          count++;
        }
      }
    }
    final ready = await marker.exists() && count >= totalPages;
    return (isFullyDownloaded: ready, cachedPages: count);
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
