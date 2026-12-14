import "dart:io";
import "dart:isolate";

import "package:al_quran_v3/src/features/mushaf/data/datasources/mushaf_local_datasource.dart";
import "package:archive/archive_io.dart";
import "package:dio/dio.dart";
import "package:injectable/injectable.dart";
import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";

class MushafDownloadCancelledException implements Exception {
  const MushafDownloadCancelledException();

  @override
  String toString() => "Mushaf download cancelled";
}

@lazySingleton
class MushafRemoteDataSource {
  static const String primaryDownloadUrl =
      "https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev/mushaf/KFGQPC_V4_layout.zip";
  static const String fallbackDownloadUrl =
      "https://github.com/IsmailHosenIsmailJames/al_quran_mushaf/releases/download/v1.0.0/KFGQPC_V4_layout.zip";

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 25),
      receiveTimeout: const Duration(minutes: 5),
      sendTimeout: const Duration(seconds: 60),
    ),
  );

  CancelToken? _cancelToken;
  Future<void>? _activeDownload;

  bool get isDownloading => _activeDownload != null;

  void cancelDownload() {
    _cancelToken?.cancel("Download cancelled by user");
  }

  Future<void> downloadAndExtractMushaf({
    required Function(double progress, String status) onProgress,
  }) {
    final existing = _activeDownload;
    if (existing != null) {
      return existing;
    }

    final future = _runDownloadAndExtract(onProgress: onProgress);
    _activeDownload = future;
    return future.whenComplete(() {
      if (identical(_activeDownload, future)) {
        _activeDownload = null;
      }
    });
  }

  Future<void> _runDownloadAndExtract({
    required Function(double progress, String status) onProgress,
  }) async {
    final rootDir = await getApplicationDocumentsDirectory();
    final baseDirPath = p.join(
      rootDir.path,
      MushafLocalDataSource.folderName,
    );
    final zipFilePath = p.join(rootDir.path, "KFGQPC_V4_layout.zip");

    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    await Directory(baseDirPath).create(recursive: true);
    onProgress(0.0, "Downloading Mushaf Data...");

    try {
      await _downloadWithFallback(
        zipFilePath: zipFilePath,
        cancelToken: cancelToken,
        onProgress: onProgress,
      );

      if (cancelToken.isCancelled) {
        throw const MushafDownloadCancelledException();
      }

      onProgress(0.55, "Extracting Data...");
      await _runMushafExtractionIsolate(zipFilePath, baseDirPath);
      onProgress(1.0, "Done");
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        throw const MushafDownloadCancelledException();
      }
      rethrow;
    } finally {
      if (identical(_cancelToken, cancelToken)) {
        _cancelToken = null;
      }
      final zipFile = File(zipFilePath);
      if (await zipFile.exists()) {
        try {
          await zipFile.delete();
        } catch (_) {}
      }
    }
  }

  Future<void> _downloadWithFallback({
    required String zipFilePath,
    required CancelToken cancelToken,
    required Function(double progress, String status) onProgress,
  }) async {
    try {
      await _dio.download(
        primaryDownloadUrl,
        zipFilePath,
        cancelToken: cancelToken,
        deleteOnError: true,
        onReceiveProgress: (count, total) {
          if (total > 0) {
            onProgress(
              (count / total) * 0.5,
              "Downloading Mushaf Data...",
            );
          }
        },
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) rethrow;
      if (cancelToken.isCancelled) {
        throw const MushafDownloadCancelledException();
      }
      await _dio.download(
        fallbackDownloadUrl,
        zipFilePath,
        cancelToken: cancelToken,
        deleteOnError: true,
        onReceiveProgress: (count, total) {
          if (total > 0) {
            onProgress(
              (count / total) * 0.5,
              "Downloading Mushaf Data...",
            );
          }
        },
      );
    }
  }
}

Future<void> _runMushafExtractionIsolate(
  String zipFilePath,
  String baseDirPath,
) {
  return Isolate.run(() => _extractZipInIsolate(zipFilePath, baseDirPath));
}

void _extractZipInIsolate(String zipFilePath, String baseDirPath) {
  final canonicalBase = p.normalize(p.absolute(baseDirPath));
  final inputStream = InputFileStream(zipFilePath);
  try {
    final archive = ZipDecoder().decodeStream(inputStream);
    try {
      for (final file in archive) {
        String filename = file.name.replaceAll("\\", "/");
        if (filename.startsWith("KFGQPC_V4_layout/")) {
          filename = filename.substring("KFGQPC_V4_layout/".length);
        }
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
        p.join(canonicalBase, MushafLocalDataSource.readyMarkerFile),
      ).writeAsStringSync("ok");
    } finally {
      archive.clearSync();
    }
  } finally {
    inputStream.closeSync();
  }
}
