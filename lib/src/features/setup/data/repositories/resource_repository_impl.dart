import "dart:async";
import "dart:convert";
import "dart:io";

import "package:al_quran_v3/src/core/api/apis_urls.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/available_surah_info_lang.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/language_resources.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/models/resources_model.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/tafsir_resources.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/translation_resources.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/location_resources_function.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_tafsir_function.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_translation_function.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/segmented_resources_manager.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/word_by_word_function.dart";
import "package:al_quran_v3/src/features/setup/data/datasources/setup_local_datasource.dart";
import "package:al_quran_v3/src/features/setup/data/models/resource_mapper.dart";
import "package:al_quran_v3/src/features/setup/domain/entities/download_progress.dart";
import "package:al_quran_v3/src/features/setup/domain/entities/resource_entity.dart";
import "package:al_quran_v3/src/features/setup/domain/entities/setup_config.dart";
import "package:al_quran_v3/src/features/setup/domain/repositories/i_resource_repository.dart";
import "package:dartx/dartx.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:injectable/injectable.dart";
import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";

@LazySingleton(as: IResourceRepository)
class ResourceRepositoryImpl implements IResourceRepository {
  static const String _stagingFolderName = "setup_staging";
  static const String _jobFileName = "pending_setup.json";
  static const String _completionMarkerName = "downloads_complete.json";

  final Map<String, List<ResourceEntity>> _cachedResources = {};

  @override
  Future<Map<String, List<ResourceEntity>>> getAllAvailableResources() async {
    if (_cachedResources.isNotEmpty) {
      return _cachedResources;
    }

    final rawList =
        (tafsirResources.values.toList() + translationResources.values.toList())
            .expand((e) => e)
            .map((e) => ResourcesModel.fromMap(e))
            .toList();

    final mappedEntities = <ResourceEntity>[];
    for (final model in rawList) {
      final isDownloaded = await _checkIfDownloaded(model);
      mappedEntities.add(
        ResourceMapper.toEntity(model, isDownloaded: isDownloaded),
      );
    }

    final grouped = mappedEntities.groupBy((element) => element.languageCode);
    _cachedResources.clear();
    _cachedResources.addAll(grouped);
    return _cachedResources;
  }

  Future<bool> _checkIfDownloaded(ResourcesModel model) async {
    if (model.type == ResourceType.tafsir) {
      return await QuranTafsirFunction.isAlreadyDownloaded(model);
    } else if (model.type == ResourceType.word_by_word) {
      return await WordByWordFunction.isBookDownloaded(model);
    } else {
      return await QuranTranslationFunction.isAlreadyDownloaded(model);
    }
  }

  @override
  Future<bool> isResourceDownloaded(ResourceEntity resource) async {
    final model = ResourceMapper.toModel(resource);
    return await _checkIfDownloaded(model);
  }

  ({String primary, String fallback}) _buildUrls(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.startsWith("http")) {
      return (primary: trimmed, fallback: "");
    }
    final normalized = trimmed.startsWith("/") ? trimmed.substring(1) : trimmed;
    return (
      primary: "${ApisUrls.baseVercel}$normalized",
      fallback: "${ApisUrls.baseRender}$normalized",
    );
  }

  Future<Directory> _getStagingDir() async {
    final docsDir = await getApplicationDocumentsDirectory();
    return Directory(p.join(docsDir.path, _stagingFolderName));
  }

  @override
  Future<String?> getPendingSetupJobPath() async {
    try {
      final dir = await _getStagingDir();
      final jobFile = File(p.join(dir.path, _jobFileName));
      if (await jobFile.exists()) {
        return jobFile.path;
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<bool> hasCompletedStagedDownloads() async {
    try {
      final dir = await _getStagingDir();
      final marker = File(p.join(dir.path, _completionMarkerName));
      final jobFile = File(p.join(dir.path, _jobFileName));
      return await marker.exists() && await jobFile.exists();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> clearSetupStaging() async {
    try {
      final dir = await _getStagingDir();
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (_) {}
  }

  @override
  Future<String> prepareSetupStagingJob({
    required SetupConfig config,
    required String segmentsUrl,
  }) async {
    if (config.selectedTranslation == null || config.selectedTafsir == null) {
      throw StateError("Please select required translation and tafsir options.");
    }

    final translationModel = ResourceMapper.toModel(
      config.selectedTranslation!,
    );
    final tafsirModel = ResourceMapper.toModel(config.selectedTafsir!);

    final allResourcesMap = await getAllAvailableResources();
    final langResources = allResourcesMap[config.appLanguageCode] ?? [];
    final wbwEntity = langResources.firstOrNullWhere((e) => e.isWordByWord);
    final wbwModel = wbwEntity != null
        ? ResourceMapper.toModel(wbwEntity)
        : null;

    final candidateSurahLang =
        languageToCodeMap[translationModel.language.toLowerCase()];
    final surahInfoLangCode =
        (candidateSurahLang != null &&
            availableSurahInfoInLang.contains(candidateSurahLang))
        ? candidateSurahLang
        : null;

    final stagingDir = await _getStagingDir();
    if (await stagingDir.exists()) {
      await stagingDir.delete(recursive: true);
    }
    await stagingDir.create(recursive: true);

    final steps = <Map<String, dynamic>>[];

    final translationDest = p.join(stagingDir.path, "translation.txt");
    final translationUrls = _buildUrls(translationModel.fullPath);
    steps.add({
      "stepIndex": 0,
      "id": "translation",
      "label": "Downloading Translation: ${translationModel.name}",
      "primaryUrl": translationUrls.primary,
      "fallbackUrl": translationUrls.fallback,
      "destPath": translationDest,
      "optional": false,
    });

    String? surahInfoDest;
    if (surahInfoLangCode != null) {
      surahInfoDest = p.join(stagingDir.path, "surah_info.txt");
      final infoUrls = _buildUrls(
        "quranic_universal_library/surah_info/$surahInfoLangCode.txt",
      );
      steps.add({
        "stepIndex": 0,
        "id": "surah_info",
        "label": "Downloading Surah Info (${translationModel.language})",
        "primaryUrl": infoUrls.primary,
        "fallbackUrl": infoUrls.fallback,
        "destPath": surahInfoDest,
        "optional": true,
      });
    }

    final tafsirDest = p.join(stagingDir.path, "tafsir.txt");
    final tafsirUrls = _buildUrls(tafsirModel.fullPath);
    steps.add({
      "stepIndex": 1,
      "id": "tafsir",
      "label": "Downloading Tafsir: ${tafsirModel.name}",
      "primaryUrl": tafsirUrls.primary,
      "fallbackUrl": tafsirUrls.fallback,
      "destPath": tafsirDest,
      "optional": false,
    });

    String? wbwDest;
    if (wbwModel != null) {
      wbwDest = p.join(stagingDir.path, "wbw.txt");
      final wbwUrls = _buildUrls(wbwModel.fullPath);
      steps.add({
        "stepIndex": 2,
        "id": "wbw",
        "label": "Downloading Word-by-Word data",
        "primaryUrl": wbwUrls.primary,
        "fallbackUrl": wbwUrls.fallback,
        "destPath": wbwDest,
        "optional": false,
      });
    }

    String? segmentsDest;
    final trimmedSegments = segmentsUrl.trim();
    if (trimmedSegments.isNotEmpty) {
      segmentsDest = p.join(stagingDir.path, "segments.txt");
      final segUrls = _buildUrls(trimmedSegments);
      steps.add({
        "stepIndex": 3,
        "id": "segments",
        "label": "Downloading Audio Segments",
        "primaryUrl": segUrls.primary,
        "fallbackUrl": segUrls.fallback,
        "destPath": segmentsDest,
        "optional": false,
      });
    }

    final locationDest = p.join(stagingDir.path, "location.txt");
    final locUrls = _buildUrls("locations/compressed/worldcities.json.txt");
    steps.add({
      "stepIndex": 4,
      "id": "location",
      "label": "Downloading Location Data",
      "primaryUrl": locUrls.primary,
      "fallbackUrl": locUrls.fallback,
      "destPath": locationDest,
      "optional": false,
    });

    final jobFile = File(p.join(stagingDir.path, _jobFileName));
    final completionMarkerPath = p.join(
      stagingDir.path,
      _completionMarkerName,
    );

    await jobFile.writeAsString(
      jsonEncode({
        "appLanguageCode": config.appLanguageCode,
        "translationBook": translationModel.toMap(),
        "translationDest": translationDest,
        "surahInfoLangCode": surahInfoLangCode,
        "surahInfoDest": surahInfoDest,
        "tafsirBook": tafsirModel.toMap(),
        "tafsirDest": tafsirDest,
        "wbwBook": wbwModel?.toMap(),
        "wbwDest": wbwDest,
        "segmentsUrl": trimmedSegments,
        "segmentsDest": segmentsDest,
        "locationDest": locationDest,
        "completionMarkerPath": completionMarkerPath,
        "steps": steps,
      }),
    );

    if (Hive.isBoxOpen("user")) {
      await Hive.box("user").put(SetupLocalDataSource.keySetupInProgress, true);
    }

    return jobFile.path;
  }

  @override
  Stream<DownloadProgress> importStagedSetupResources({
    required String jobFilePath,
    Future<void> Function(double progress, String stepName, int stepIndex)?
    onStageUpdate,
  }) async* {
    final jobFile = File(jobFilePath);
    if (!await jobFile.exists()) {
      yield DownloadProgress.failed(
        stepName: "Setup Import",
        errorMessage: "Pending setup file missing. Please retry.",
      );
      return;
    }

    final Map<String, dynamic> job = Map<String, dynamic>.from(
      jsonDecode(await jobFile.readAsString()) as Map,
    );

    final String appLanguageCode =
        job["appLanguageCode"]?.toString() ?? "en";
    final translationBook = ResourcesModel.fromMap(
      Map<String, dynamic>.from(job["translationBook"] as Map),
    );
    final tafsirBook = ResourcesModel.fromMap(
      Map<String, dynamic>.from(job["tafsirBook"] as Map),
    );
    final wbwBookMap = job["wbwBook"] as Map?;
    final wbwBook = wbwBookMap != null
        ? ResourcesModel.fromMap(Map<String, dynamic>.from(wbwBookMap))
        : null;

    final String translationDest = job["translationDest"] as String;
    final String? surahInfoDest = job["surahInfoDest"] as String?;
    final String? surahInfoLangCode = job["surahInfoLangCode"] as String?;
    final String tafsirDest = job["tafsirDest"] as String;
    final String? wbwDest = job["wbwDest"] as String?;
    final String segmentsUrl = job["segmentsUrl"]?.toString() ?? "";
    final String? segmentsDest = job["segmentsDest"] as String?;
    final String locationDest = job["locationDest"] as String;

    Future<void> notifyStage(double pVal, String msg, int idx) async {
      await onStageUpdate?.call(pVal, msg, idx);
    }

    try {
      // Step 0: Translation (+ optional Surah Info)
      const transStepMsg = "Installing Translation...";
      await notifyStage(0.72, transStepMsg, 0);
      yield DownloadProgress.inProgress(
        stepName: transStepMsg,
        percentage: 0.72,
        currentStepIndex: 0,
      );

      final transFile = File(translationDest);
      if (!await transFile.exists()) {
        yield DownloadProgress.failed(
          stepName: "Translation Install",
          errorMessage: "Downloaded translation file is missing.",
          currentStepIndex: 0,
        );
        return;
      }

      String? surahInfoText;
      if (surahInfoDest != null) {
        final infoFile = File(surahInfoDest);
        if (await infoFile.exists()) {
          surahInfoText = await infoFile.readAsString();
        }
      }

      final okTrans = await QuranTranslationFunction.importResourcesFromText(
        translationBook: translationBook,
        compressedText: await transFile.readAsString(),
        surahInfoCompressedText: surahInfoText,
        surahInfoLangCode: surahInfoLangCode,
        isSetupProcess: true,
      );
      if (!okTrans) {
        yield DownloadProgress.failed(
          stepName: "Translation Install",
          errorMessage: "Failed to install selected translation.",
          currentStepIndex: 0,
        );
        return;
      }

      // Step 1: Tafsir
      const tafsirStepMsg = "Installing Tafsir commentary...";
      await notifyStage(0.78, tafsirStepMsg, 1);
      yield DownloadProgress.inProgress(
        stepName: tafsirStepMsg,
        percentage: 0.78,
        currentStepIndex: 1,
      );

      final tafsirFile = File(tafsirDest);
      if (!await tafsirFile.exists()) {
        yield DownloadProgress.failed(
          stepName: "Tafsir Install",
          errorMessage: "Downloaded tafsir file is missing.",
          currentStepIndex: 1,
        );
        return;
      }

      final okTafsir = await QuranTafsirFunction.importResourcesFromText(
        tafsirBook: tafsirBook,
        compressedText: await tafsirFile.readAsString(),
        isSetupProcess: true,
      );
      if (!okTafsir) {
        yield DownloadProgress.failed(
          stepName: "Tafsir Install",
          errorMessage: "Failed to install selected tafsir.",
          currentStepIndex: 1,
        );
        return;
      }

      // Step 2: Word-by-Word
      if (wbwBook != null && wbwDest != null) {
        const wbwMsg = "Installing Word-by-Word data...";
        await notifyStage(0.88, wbwMsg, 2);
        yield DownloadProgress.inProgress(
          stepName: wbwMsg,
          percentage: 0.88,
          currentStepIndex: 2,
        );
        final wbwFile = File(wbwDest);
        if (await wbwFile.exists()) {
          await WordByWordFunction.importResourceFromText(
            book: wbwBook,
            compressedText: await wbwFile.readAsString(),
            isSetupProcess: true,
          );
        }
      }

      // Step 3: Audio Segments
      if (segmentsUrl.isNotEmpty && segmentsDest != null) {
        const segMsg = "Installing Audio Segments...";
        await notifyStage(0.94, segMsg, 3);
        yield DownloadProgress.inProgress(
          stepName: segMsg,
          percentage: 0.94,
          currentStepIndex: 3,
        );
        final segFile = File(segmentsDest);
        if (await segFile.exists()) {
          await SegmentedResourcesManager.importResourcesFromText(
            url: segmentsUrl,
            compressedText: await segFile.readAsString(),
          );
        }
      }

      // Step 4: Location Data
      const locMsg = "Installing Location Data...";
      await notifyStage(0.98, locMsg, 4);
      yield DownloadProgress.inProgress(
        stepName: locMsg,
        percentage: 0.98,
        currentStepIndex: 4,
      );
      final locFile = File(locationDest);
      if (!await locFile.exists()) {
        yield DownloadProgress.failed(
          stepName: "Location Install",
          errorMessage: "Downloaded location file is missing.",
          currentStepIndex: 4,
        );
        return;
      }
      final okLoc = await LocationResourcesFunction.saveLocationResourceFromText(
        await locFile.readAsString(),
      );
      if (!okLoc) {
        yield DownloadProgress.failed(
          stepName: "Location Install",
          errorMessage: "Failed to save location data.",
          currentStepIndex: 4,
        );
        return;
      }

      if (Hive.isBoxOpen("user")) {
        final userBox = Hive.box("user");
        await userBox.put("app_language", appLanguageCode);
        await userBox.put("is_setup_complete", true);
        await userBox.put(SetupLocalDataSource.keySetupInProgress, false);
      }
      await clearSetupStaging();

      yield DownloadProgress.completed(stepName: "Download Complete");
    } catch (e) {
      yield DownloadProgress.failed(
        stepName: "Setup Import",
        errorMessage: e.toString(),
      );
    }
  }

  @override
  Stream<DownloadProgress> downloadSetupResources({
    required SetupConfig config,
    required String segmentsUrl,
  }) async* {
    if (config.selectedTranslation == null || config.selectedTafsir == null) {
      yield DownloadProgress.failed(
        stepName: "Validation",
        errorMessage: "Please select required translation and tafsir options.",
      );
      return;
    }

    final translationModel = ResourceMapper.toModel(
      config.selectedTranslation!,
    );
    final tafsirModel = ResourceMapper.toModel(config.selectedTafsir!);

    final controller = StreamController<DownloadProgress>();

    void emitProgress(double? subPercentage, String stepName, int stepIndex) {
      final double baseProgress = stepIndex / 5.0;
      double overall = baseProgress + ((subPercentage ?? 0.0) * 0.20);
      if (overall > 1.0) overall = 1.0;

      controller.add(
        DownloadProgress.inProgress(
          stepName: stepName,
          percentage: overall,
          currentStepIndex: stepIndex,
          totalSteps: 5,
        ),
      );
    }

    // Run batch download asynchronously while yielding from stream controller
    Future<void> runBatch() async {
      try {
        if (Hive.isBoxOpen("user")) {
          await Hive.box(
            "user",
          ).put(SetupLocalDataSource.keySetupInProgress, true);
        }

        // Step 0: Translation
        emitProgress(
          0.0,
          "Downloading Translation: ${translationModel.name}",
          0,
        );
        final bool success1 = await QuranTranslationFunction.downloadResources(
          translationBook: translationModel,
          isSetupProcess: true,
          onProgress: (perc, name) => emitProgress(perc, name, 0),
        );
        if (!success1) {
          controller.add(
            DownloadProgress.failed(
              stepName: "Translation Download",
              errorMessage: "Failed to download selected translation.",
              currentStepIndex: 0,
            ),
          );
          await controller.close();
          return;
        }

        // Step 1: Tafsir
        emitProgress(0.0, "Downloading Tafsir: ${tafsirModel.name}", 1);
        final bool success2 = await QuranTafsirFunction.downloadResources(
          tafsirBook: tafsirModel,
          isSetupProcess: true,
          onProgress: (perc, name) => emitProgress(perc, name, 1),
        );
        if (!success2) {
          controller.add(
            DownloadProgress.failed(
              stepName: "Tafsir Download",
              errorMessage: "Failed to download selected tafsir.",
              currentStepIndex: 1,
            ),
          );
          await controller.close();
          return;
        }

        // Step 2: Word by Word (if available for language)
        final allResourcesMap = await getAllAvailableResources();
        final langResources = allResourcesMap[config.appLanguageCode] ?? [];
        final wbwEntity = langResources.firstOrNullWhere((e) => e.isWordByWord);

        bool success3 = true;
        if (wbwEntity != null) {
          emitProgress(0.0, "Downloading Word-by-Word data", 2);
          final wbwModel = ResourceMapper.toModel(wbwEntity);
          success3 = await WordByWordFunction.downloadResource(
            book: wbwModel,
            isSetupProcess: true,
            onProgress: (perc, name) => emitProgress(perc, name, 2),
          );
        } else {
          emitProgress(1.0, "Word-by-Word data (Not applicable)", 2);
        }

        // Step 3: Audio Segments
        bool success4 = true;
        if (segmentsUrl.trim().isNotEmpty) {
          emitProgress(0.0, "Downloading Audio Segments", 3);
          success4 = await SegmentedResourcesManager.downloadResources(
            null,
            segmentsUrl,
            onProgress: (perc, name) => emitProgress(perc, name, 3),
          );
        } else {
          emitProgress(1.0, "Audio Segments (Not applicable)", 3);
        }

        // Step 4: Location Data
        emitProgress(0.0, "Downloading Location Data", 4);
        final bool success5 =
            await LocationResourcesFunction.downloadLocationResources(
              isSetupProcess: true,
            );
        emitProgress(1.0, "Location Data Downloaded", 4);

        if (success1 && success2 && success3 && success4 && success5) {
          if (Hive.isBoxOpen("user")) {
            final userBox = Hive.box("user");
            await userBox.put("app_language", config.appLanguageCode);
            await userBox.put("is_setup_complete", true);
            await userBox.put(SetupLocalDataSource.keySetupInProgress, false);
          }
          controller.add(
            DownloadProgress.completed(stepName: "Download Complete"),
          );
        } else {
          controller.add(
            DownloadProgress.failed(
              stepName: "Resource Setup",
              errorMessage: "Unable to download all required resources.",
            ),
          );
        }
      } catch (e) {
        controller.add(
          DownloadProgress.failed(
            stepName: "Unexpected Error",
            errorMessage: e.toString(),
          ),
        );
      } finally {
        await controller.close();
      }
    }

    runBatch();

    yield* controller.stream;
  }
}
