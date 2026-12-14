import "dart:io";
import "dart:isolate";

import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_storage_helper.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:file_picker/file_picker.dart";
import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";
import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";
import "package:share_plus/share_plus.dart";

/// Descriptor for a single exported Surah audio file ready to share or save.
class PreparedSurahExport {
  final int surahId;
  final String surahTitle;
  final String reciterName;
  final String filePath;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final bool isContinuousM4a;

  const PreparedSurahExport({
    required this.surahId,
    required this.surahTitle,
    required this.reciterName,
    required this.filePath,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.isContinuousM4a,
  });

  String get formatExtension => isContinuousM4a ? "M4A" : "MP3";
  String get displayTitle => "$surahTitle • $reciterName";
}

/// Outcome of saving an exported Surah audio file to local storage.
class SurahSaveOutcome {
  final bool saved;
  final bool cancelled;
  final String? destinationLabel;
  final String? error;

  const SurahSaveOutcome({
    required this.saved,
    this.cancelled = false,
    this.destinationLabel,
    this.error,
  });
}

/// Prepares, shares (`share_plus`), and saves downloaded Surah audio files
/// (Continuous `.m4a` or merged ID3-clean Ayah-by-Ayah `.mp3`) without loading
/// multi-megabyte files entirely into RAM.
class AudioExportService {
  AudioExportService._();

  static const MethodChannel _downloadChannel = MethodChannel(
    "com.ismail_hosen_james.al_quran_v3/downloads",
  );

  /// Computes the byte range `[start, end)` containing raw MPEG audio frames
  /// by stripping an optional ID3v2 header (from [head10]) and trailing 128-byte
  /// ID3v1 `"TAG"` footer (from [tail128]).
  @visibleForTesting
  static ({int start, int end}) computeMp3AudioRange({
    required Uint8List head10,
    required Uint8List tail128,
    required int totalLength,
  }) {
    if (totalLength <= 0) return (start: 0, end: 0);

    int start = 0;
    if (head10.length >= 10 &&
        head10[0] == 0x49 && // 'I'
        head10[1] == 0x44 && // 'D'
        head10[2] == 0x33) {
      // '3'
      final int syncsafeSize =
          ((head10[6] & 0x7f) << 21) |
          ((head10[7] & 0x7f) << 14) |
          ((head10[8] & 0x7f) << 7) |
          (head10[9] & 0x7f);
      final bool hasFooter = (head10[5] & 0x10) != 0;
      start = 10 + syncsafeSize + (hasFooter ? 10 : 0);
      if (start > totalLength) start = totalLength;
    }

    int end = totalLength;
    if (end - start >= 128 &&
        tail128.length == 128 &&
        tail128[0] == 0x54 && // 'T'
        tail128[1] == 0x41 && // 'A'
        tail128[2] == 0x47) {
      // 'G'
      end -= 128;
    }
    if (end < start) end = start;
    return (start: start, end: end);
  }

  /// Merges raw MPEG frames from [inputPaths] into [outputPath] cleanly via
  /// streamed reads/writes (safe inside a background [Isolate]).
  @visibleForTesting
  static Future<int> mergeMp3FilesCleanly({
    required List<String> inputPaths,
    required String outputPath,
  }) async {
    final tempOutPath = "$outputPath.tmp";
    final tempFile = File(tempOutPath);
    if (!await tempFile.parent.exists()) {
      await tempFile.parent.create(recursive: true);
    }

    final IOSink sink = tempFile.openWrite();
    int totalWritten = 0;
    try {
      const int chunkSize = 64 * 1024;
      for (final path in inputPaths) {
        final inFile = File(path);
        if (!await inFile.exists()) continue;
        final int length = await inFile.length();
        if (length <= 0) continue;

        final RandomAccessFile raf = await inFile.open(mode: FileMode.read);
        try {
          final Uint8List head10 = length >= 10
              ? await raf.read(10)
              : Uint8List(0);
          Uint8List tail128 = Uint8List(0);
          if (length >= 128) {
            await raf.setPosition(length - 128);
            tail128 = await raf.read(128);
          }

          final range = computeMp3AudioRange(
            head10: head10,
            tail128: tail128,
            totalLength: length,
          );
          if (range.end <= range.start) continue;

          await raf.setPosition(range.start);
          int remaining = range.end - range.start;
          while (remaining > 0) {
            final int toRead = remaining > chunkSize ? chunkSize : remaining;
            final Uint8List chunk = await raf.read(toRead);
            if (chunk.isEmpty) break;
            sink.add(chunk);
            totalWritten += chunk.length;
            remaining -= chunk.length;
          }
        } finally {
          await raf.close();
        }
      }
      await sink.flush();
      await sink.close();
    } catch (_) {
      try {
        await sink.close();
      } catch (_) {}
      try {
        if (await tempFile.exists()) await tempFile.delete();
      } catch (_) {}
      rethrow;
    }

    final outFile = File(outputPath);
    if (await outFile.exists()) {
      await outFile.delete();
    }
    await tempFile.rename(outputPath);
    return totalWritten;
  }

  static String _sanitizeSegment(String input) {
    final cleaned = input
        .replaceAll(RegExp(r'[\\/:*?"<>|]+'), "")
        .replaceAll(RegExp(r"\s+"), "_")
        .replaceAll(RegExp(r"_+"), "_")
        .replaceAll(RegExp(r"^_+|_+$"), "");
    return cleaned.isEmpty ? "Quran_Audio" : cleaned;
  }

  /// Prepares a single shareable/saveable audio file for [surah] & [reciter].
  static Future<PreparedSurahExport?> prepareSurahAudio({
    required SurahInfoModel surah,
    required ReciterInfoModel reciter,
    AudioPlaybackMode? preferredMode,
  }) async {
    if (kIsWeb) return null;
    await AudioStorageHelper.ensureApplicationDataPath();

    final surahTitle = getSurahName(null, surah.id);
    final safeBase =
        "${surah.id.toString().padLeft(3, '0')}_${_sanitizeSegment(surahTitle)}_${_sanitizeSegment(reciter.name)}";

    final String? m4aPath =
        await AudioStorageHelper.getDownloadedContinuousSurahPath(
          surahNumber: surah.id,
          reciter: reciter,
        );

    final List<String> mp3Paths = [];
    for (int ayah = 1; ayah <= surah.versesCount; ayah++) {
      final path = await AudioStorageHelper.getDownloadedPathOfAyah(
        surahInfoModel: surah,
        ayahNumber: ayah,
        reciterInfoModel: reciter,
      );
      if (path != null) {
        mp3Paths.add(path);
      }
    }

    final bool preferM4a = preferredMode != AudioPlaybackMode.ayahByAyah;
    if (m4aPath != null && (preferM4a || mp3Paths.isEmpty)) {
      final sizeBytes = await File(m4aPath).length();
      return PreparedSurahExport(
        surahId: surah.id,
        surahTitle: surahTitle,
        reciterName: reciter.name,
        filePath: m4aPath,
        fileName: "$safeBase.m4a",
        mimeType: "audio/mp4",
        sizeBytes: sizeBytes,
        isContinuousM4a: true,
      );
    }

    if (mp3Paths.isEmpty) return null;

    final tempDir = await getTemporaryDirectory();
    final exportDir = Directory(p.join(tempDir.path, "exported_audio"));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    final exportFileName = "$safeBase.mp3";
    final exportPath = p.join(exportDir.path, exportFileName);
    final exportFile = File(exportPath);

    final int expectedMergedMinBytes = mp3Paths.length == 1
        ? await File(mp3Paths.first).length()
        : 0;
    if (mp3Paths.length == 1) {
      await File(mp3Paths.first).copy(exportPath);
      return PreparedSurahExport(
        surahId: surah.id,
        surahTitle: surahTitle,
        reciterName: reciter.name,
        filePath: exportPath,
        fileName: exportFileName,
        mimeType: "audio/mpeg",
        sizeBytes: expectedMergedMinBytes,
        isContinuousM4a: false,
      );
    }

    // Reuse cached merged export if newest input file hasn't changed.
    bool canReuseCached = false;
    if (await exportFile.exists() && (await exportFile.length()) > 0) {
      final exportModified = await exportFile.lastModified();
      DateTime newestInput = DateTime.fromMillisecondsSinceEpoch(0);
      for (final path in mp3Paths) {
        final modified = await File(path).lastModified();
        if (modified.isAfter(newestInput)) newestInput = modified;
      }
      if (!newestInput.isAfter(exportModified)) {
        canReuseCached = true;
      }
    }

    final int finalBytes = canReuseCached
        ? await exportFile.length()
        : await Isolate.run(
            () => mergeMp3FilesCleanly(
              inputPaths: mp3Paths,
              outputPath: exportPath,
            ),
          );

    if (finalBytes <= 0) return null;

    return PreparedSurahExport(
      surahId: surah.id,
      surahTitle: surahTitle,
      reciterName: reciter.name,
      filePath: exportPath,
      fileName: exportFileName,
      mimeType: "audio/mpeg",
      sizeBytes: finalBytes,
      isContinuousM4a: false,
    );
  }

  /// Opens the native share sheet (`share_plus`) so users can share to
  /// WhatsApp, Telegram, Drive, or other apps.
  static Future<ShareResultStatus> shareSurahAudio({
    required BuildContext context,
    required PreparedSurahExport prepared,
  }) async {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final Rect? originRect = (box != null && box.hasSize)
        ? box.localToGlobal(Offset.zero) & box.size
        : null;

    final xFile = XFile(
      prepared.filePath,
      mimeType: prepared.mimeType,
      name: prepared.fileName,
    );

    final res = await SharePlus.instance.share(
      ShareParams(
        files: [xFile],
        subject: "${prepared.surahTitle} — ${prepared.reciterName}",
        text: "${prepared.surahTitle} recited by ${prepared.reciterName}",
        sharePositionOrigin: originRect,
      ),
    );
    return res.status;
  }

  /// Saves directly into the device Downloads folder (`Downloads/Al-Quran/`).
  static Future<SurahSaveOutcome> saveToDownloadsFolder(
    PreparedSurahExport prepared,
  ) async {
    try {
      if (Platform.isAndroid) {
        final String? savedPath = await _downloadChannel.invokeMethod<String>(
          "saveAudioToDownloads",
          {
            "sourcePath": prepared.filePath,
            "fileName": prepared.fileName,
            "mimeType": prepared.mimeType,
          },
        );
        return SurahSaveOutcome(
          saved: savedPath != null && savedPath.isNotEmpty,
          destinationLabel: savedPath,
        );
      }

      if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
        final downloadsDir = await getDownloadsDirectory();
        if (downloadsDir == null) {
          return const SurahSaveOutcome(
            saved: false,
            error: "Downloads directory is unavailable.",
          );
        }
        final targetDir = Directory(p.join(downloadsDir.path, "Al-Quran"));
        if (!await targetDir.exists()) {
          await targetDir.create(recursive: true);
        }
        final destPath = p.join(targetDir.path, prepared.fileName);
        await File(prepared.filePath).copy(destPath);
        return SurahSaveOutcome(saved: true, destinationLabel: destPath);
      }

      return const SurahSaveOutcome(
        saved: false,
        error: "Use Share or Save to Files on this device.",
      );
    } on PlatformException catch (e) {
      return SurahSaveOutcome(
        saved: false,
        error: e.message ?? "Unable to save audio file.",
      );
    } catch (e) {
      return SurahSaveOutcome(saved: false, error: "$e");
    }
  }

  /// Opens a system folder/file-save picker (`ACTION_CREATE_DOCUMENT` on
  /// Android via streaming, or `FilePicker.getDirectoryPath` on desktop).
  static Future<SurahSaveOutcome> saveToCustomLocation(
    BuildContext context,
    PreparedSurahExport prepared,
  ) async {
    try {
      if (Platform.isAndroid) {
        final String? savedName = await _downloadChannel.invokeMethod<String>(
          "saveAudioWithPicker",
          {
            "sourcePath": prepared.filePath,
            "fileName": prepared.fileName,
            "mimeType": prepared.mimeType,
          },
        );
        if (savedName == null) {
          return const SurahSaveOutcome(saved: false, cancelled: true);
        }
        return SurahSaveOutcome(saved: true, destinationLabel: savedName);
      }

      if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
        final Uri? selectedUri = await FilePicker.pickDirectory(
          dialogTitle: "Select Folder to Save ${prepared.surahTitle}",
        );
        if (selectedUri == null) {
          return const SurahSaveOutcome(saved: false, cancelled: true);
        }
        final selectedDir = selectedUri.toFilePath();
        final destPath = p.join(selectedDir, prepared.fileName);
        await File(prepared.filePath).copy(destPath);
        return SurahSaveOutcome(saved: true, destinationLabel: destPath);
      }

      if (!context.mounted) {
        return const SurahSaveOutcome(saved: false, cancelled: true);
      }
      final status = await shareSurahAudio(
        context: context,
        prepared: prepared,
      );
      return SurahSaveOutcome(
        saved: status == ShareResultStatus.success,
        cancelled: status == ShareResultStatus.dismissed,
        destinationLabel: "Files",
      );
    } on PlatformException catch (e) {
      return SurahSaveOutcome(
        saved: false,
        error: e.message ?? "Unable to save audio file.",
      );
    } catch (e) {
      return SurahSaveOutcome(saved: false, error: "$e");
    }
  }
}
