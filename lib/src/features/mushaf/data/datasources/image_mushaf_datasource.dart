import "dart:async";
import "dart:io";
import "dart:isolate";

import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:archive/archive_io.dart";
import "package:dio/dio.dart";
import "package:flutter/foundation.dart";
import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";
import "package:shared_preferences/shared_preferences.dart";

class ImageMushafDownloadCancelledException implements Exception {
  final String mushafId;
  const ImageMushafDownloadCancelledException([this.mushafId = "mushaf"]);

  @override
  String toString() => "Mushaf download cancelled ($mushafId)";
}

/// Reusable local/remote offline archive data source for any [ImageMushafConfig].
class ImageMushafDataSource {
  final ImageMushafConfig config;

  ImageMushafDataSource({required this.config});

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

  static String buildPageFilePath({
    required String basePath,
    required int page,
    required int totalPages,
    String pagesSubdir = "pages",
    String extension = "webp",
  }) {
    final safe = page.clamp(1, totalPages);
    return p.join(
      basePath,
      pagesSubdir,
      "${safe.toString().padLeft(3, '0')}.$extension",
    );
  }

  String pageFilePathFor(String basePath, int page) {
    return buildPageFilePath(
      basePath: basePath,
      page: page,
      totalPages: config.totalPages,
      pagesSubdir: config.pagesSubdir,
      extension: config.pageFileExtension,
    );
  }

  Future<String> getBasePath() async {
    if (kIsWeb) return "";
    final rootDir = await getApplicationDocumentsDirectory();
    return p.join(rootDir.path, config.folderName);
  }

  Future<bool> isMushafDownloaded() async {
    if (kIsWeb) return false;
    final basePath = await getBasePath();
    final marker = File(p.join(basePath, config.readyMarkerFile));
    if (!await marker.exists()) return false;

    final firstPage = File(pageFilePathFor(basePath, 1));
    final lastPage = File(pageFilePathFor(basePath, config.totalPages));
    if (!await firstPage.exists() || !await lastPage.exists()) return false;

    return await firstPage.length() > 0 && await lastPage.length() > 0;
  }

  void cancelOfflineDownload() {
    _offlineCancelToken?.cancel("Download cancelled by user");
  }

  @visibleForTesting
  Future<void> extractPackageWithActiveFutureForTest({
    required String zipFilePath,
    required String baseDirPath,
    required void Function(double progress, String status) onProgress,
  }) async {
    final markerFile = config.readyMarkerFile;
    onProgress(0.80, "Extracting pages...");
    await Isolate.run(
      () => _extractImageMushafZipInIsolate(
        zipFilePath,
        baseDirPath,
        markerFile,
      ),
    );
    onProgress(1.0, "Done");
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
    final zipFilePath = p.join(rootDir.path, config.zipFileName);
    final markerFile = config.readyMarkerFile;

    final cancelToken = CancelToken();
    _offlineCancelToken = cancelToken;

    await Directory(baseDirPath).create(recursive: true);
    onProgress(0.0, "Downloading ${config.downloadTitle}...");

    try {
      await _downloadWithOptionalFallback(
        zipFilePath: zipFilePath,
        cancelToken: cancelToken,
        onProgress: onProgress,
      );

      if (cancelToken.isCancelled) {
        throw ImageMushafDownloadCancelledException(config.id);
      }

      onProgress(0.55, "Extracting pages...");
      await Isolate.run(
        () => _extractImageMushafZipInIsolate(
          zipFilePath,
          baseDirPath,
          markerFile,
        ),
      );
      onProgress(1.0, "Done");
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        throw ImageMushafDownloadCancelledException(config.id);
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

  Future<void> _downloadWithOptionalFallback({
    required String zipFilePath,
    required CancelToken cancelToken,
    required void Function(double progress, String status) onProgress,
  }) async {
    Future<void> attempt(String url) async {
      await _dio.download(
        url,
        zipFilePath,
        cancelToken: cancelToken,
        deleteOnError: true,
        onReceiveProgress: (count, total) {
          if (total > 0) {
            onProgress(
              (count / total) * 0.5,
              "Downloading ${config.downloadTitle}...",
            );
          }
        },
      );
    }

    try {
      await attempt(config.offlineZipUrl);
    } catch (e) {
      if (cancelToken.isCancelled) rethrow;
      final fallback = config.fallbackZipUrl;
      if (fallback != null && fallback.isNotEmpty) {
        await attempt(fallback);
      } else {
        rethrow;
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
    return (prefs.getInt(config.lastPagePrefsKey) ?? 1).clamp(
      1,
      config.totalPages,
    );
  }

  Future<void> saveLastReadPage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      config.lastPagePrefsKey,
      page.clamp(1, config.totalPages),
    );
  }
}

void _extractImageMushafZipInIsolate(
  String zipFilePath,
  String baseDirPath,
  String readyMarkerFile,
) {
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
      File(p.join(canonicalBase, readyMarkerFile)).writeAsStringSync("ok");
    } finally {
      archive.clearSync();
    }
  } finally {
    inputStream.closeSync();
  }
}
