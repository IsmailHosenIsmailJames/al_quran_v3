import "dart:async";
import "dart:io";

import "package:al_quran_v3/src/core/resources/quran_resources/models/resources_model.dart";
import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:al_quran_v3/src/features/setup/data/datasources/setup_local_datasource.dart";
import "package:al_quran_v3/src/features/setup/domain/entities/download_progress.dart";
import "package:al_quran_v3/src/features/setup/domain/entities/resource_entity.dart";
import "package:al_quran_v3/src/features/setup/domain/entities/setup_config.dart";
import "package:al_quran_v3/src/features/setup/domain/repositories/i_resource_repository.dart";
import "package:al_quran_v3/src/features/setup/domain/repositories/i_setup_repository.dart";
import "package:al_quran_v3/src/features/setup/domain/usecases/download_setup_resources_usecase.dart";
import "package:al_quran_v3/src/features/setup/presentation/bloc/download_cubit.dart";
import "package:al_quran_v3/src/features/setup/presentation/bloc/download_state.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hive_ce_flutter/hive_flutter.dart";

class _FakeSetupBgService extends BackgroundDownloadService {
  final StreamController<SetupDownloadSnapshot> controller =
      StreamController<SetupDownloadSnapshot>.broadcast();

  SetupDownloadSnapshot snapshotToReturn = const SetupDownloadSnapshot();
  int startCalls = 0;
  int cancelCalls = 0;
  int finishCalls = 0;
  bool? lastFinishSuccess;
  String? lastStartedJobPath;

  @override
  bool get isNativeAndroidSupported => true;

  @override
  bool get isIosLocalNotificationSupported => false;

  @override
  Stream<SetupDownloadSnapshot> get setupEvents => controller.stream;

  @override
  Future<void> ensureNotificationPermission() async {}

  @override
  Future<DownloadSnapshot> getSnapshot() async =>
      DownloadSnapshot(setup: snapshotToReturn);

  @override
  Future<void> startSetupDownload({required String jobFilePath}) async {
    startCalls++;
    lastStartedJobPath = jobFilePath;
  }

  @override
  Future<void> cancelSetupDownload() async {
    cancelCalls++;
  }

  @override
  Future<void> updateSetupNotification({
    required double progress,
    required String stepName,
    required int stepIndex,
  }) async {}

  bool? lastShowNotification;

  @override
  Future<void> finishSetupNotification({
    required bool success,
    required String message,
    bool showNotification = true,
  }) async {
    finishCalls++;
    lastFinishSuccess = success;
    lastShowNotification = showNotification;
  }

  @override
  void dispose() {
    controller.close();
  }
}

class _FakeSetupRepository implements ISetupRepository {
  bool inProgress = false;
  bool complete = false;
  String lang = "en";

  @override
  Future<SetupConfig> getSetupConfig() async =>
      SetupConfig(appLanguageCode: lang, isSetupComplete: complete);

  @override
  Future<bool> isSetupComplete() async => !inProgress && complete;

  @override
  Future<bool> isSetupInProgress() async => inProgress;

  @override
  Future<void> saveAppLanguage(String languageCode) async {
    lang = languageCode;
  }

  @override
  Future<void> saveSetupComplete(bool isComplete) async {
    complete = isComplete;
  }

  @override
  Future<void> saveSetupInProgress(bool val) async {
    inProgress = val;
  }
}

class _FakeResourceRepository implements IResourceRepository {
  int prepareCalls = 0;
  int importCalls = 0;
  int clearCalls = 0;
  String? pendingJobPath;
  bool completedStaged = false;

  @override
  Future<void> clearSetupStaging() async {
    clearCalls++;
    pendingJobPath = null;
    completedStaged = false;
  }

  @override
  Stream<DownloadProgress> downloadSetupResources({
    required SetupConfig config,
    required String segmentsUrl,
  }) async* {
    yield DownloadProgress.completed(stepName: "Done");
  }

  @override
  Future<Map<String, List<ResourceEntity>>> getAllAvailableResources() async =>
      {};

  @override
  Future<String?> getPendingSetupJobPath() async => pendingJobPath;

  @override
  Future<bool> hasCompletedStagedDownloads() async => completedStaged;

  @override
  Stream<DownloadProgress> importStagedSetupResources({
    required String jobFilePath,
    Future<void> Function(double progress, String stepName, int stepIndex)?
    onStageUpdate,
  }) async* {
    importCalls++;
    await onStageUpdate?.call(0.85, "Installing Tafsir...", 1);
    yield DownloadProgress.inProgress(
      stepName: "Installing Tafsir...",
      percentage: 0.85,
      currentStepIndex: 1,
    );
    yield DownloadProgress.completed(stepName: "Download Complete");
  }

  @override
  Future<bool> isResourceDownloaded(ResourceEntity resource) async => false;

  @override
  Future<String> prepareSetupStagingJob({
    required SetupConfig config,
    required String segmentsUrl,
  }) async {
    prepareCalls++;
    pendingJobPath = "/tmp/setup_staging/pending_setup.json";
    return pendingJobPath!;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDir;

  setUpAll(() async {
    hiveDir = await Directory.systemTemp.createTemp("setup_bg_hive_");
    Hive.init(hiveDir.path);
    await Hive.openBox("user");
  });

  tearDownAll(() async {
    await Hive.close();
    if (await hiveDir.exists()) {
      await hiveDir.delete(recursive: true);
    }
  });

  setUp(() async {
    await Hive.box("user").clear();
  });

  group("SetupLocalDataSource setup_in_progress guard", () {
    test(
      "isSetupComplete returns false while setup_in_progress is true even if legacy/complete flags exist",
      () async {
        final ds = SetupLocalDataSource();
        await ds.saveAppLanguage("en");
        await ds.saveSetupComplete(true);
        await ds.saveSetupInProgress(true);

        expect(ds.isSetupInProgress(), isTrue);
        expect(ds.isSetupComplete(), isFalse);

        await ds.saveSetupInProgress(false);
        expect(ds.isSetupComplete(), isTrue);
      },
    );
  });

  group("DownloadCubit background setup orchestration", () {
    const sampleConfig = SetupConfig(
      appLanguageCode: "en",
      selectedTranslation: ResourceEntity(
        id: "tr_en",
        languageCode: "en",
        language: "English",
        languageNative: "English",
        name: "Saheeh International",
        englishName: "Saheeh International",
        fileName: "en_sahih.json.txt",
        fullPath: "translations/en_sahih.json.txt",
        type: ResourceType.simple,
      ),
      selectedTafsir: ResourceEntity(
        id: "tf_en",
        languageCode: "en",
        language: "English",
        languageNative: "English",
        name: "Tafsir Ibn Kathir",
        englishName: "Tafsir Ibn Kathir",
        fileName: "en_kathir.json.txt",
        fullPath: "tafsir/en_kathir.json.txt",
        type: ResourceType.tafsir,
      ),
    );

    test(
      "enforces single-flight download and imports staged files on native downloaded event",
      () async {
        final fakeBg = _FakeSetupBgService();
        final fakeSetupRepo = _FakeSetupRepository();
        final fakeResourceRepo = _FakeResourceRepository();
        final useCase = DownloadSetupResourcesUseCase(
          resourceRepository: fakeResourceRepo,
          setupRepository: fakeSetupRepo,
        );
        final cubit = DownloadCubit(
          downloadSetupResourcesUseCase: useCase,
          backgroundDownloadService: fakeBg,
          resourceRepository: fakeResourceRepo,
          setupRepository: fakeSetupRepo,
        );

        await cubit.startDownload(config: sampleConfig, segmentsUrl: "seg.txt");
        await cubit.startDownload(config: sampleConfig, segmentsUrl: "seg.txt");

        expect(fakeResourceRepo.prepareCalls, equals(1));
        expect(fakeBg.startCalls, equals(1));
        expect(fakeSetupRepo.inProgress, isTrue);
        expect(cubit.state.status, equals(DownloadStatus.downloading));

        fakeBg.controller.add(
          const SetupDownloadSnapshot(
            status: "downloading",
            progress: 0.42,
            currentStepIndex: 2,
            stepName: "Downloading Word-by-Word data",
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.progress.percentage, closeTo(0.42, 0.001));
        expect(cubit.state.progress.currentStepIndex, equals(2));

        fakeBg.controller.add(
          const SetupDownloadSnapshot(
            status: "downloaded",
            progress: 0.70,
            jobFilePath: "/tmp/setup_staging/pending_setup.json",
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(fakeResourceRepo.importCalls, equals(1));
        expect(fakeBg.finishCalls, equals(1));
        expect(fakeBg.lastFinishSuccess, isTrue);
        expect(fakeSetupRepo.inProgress, isFalse);
        expect(fakeSetupRepo.complete, isTrue);
        expect(cubit.state.status, equals(DownloadStatus.success));

        await cubit.close();
        fakeBg.dispose();
      },
    );

    test(
      "checkAndResumePendingSetup imports offline staged files if downloaded while app was closed",
      () async {
        final fakeBg = _FakeSetupBgService();
        final fakeSetupRepo = _FakeSetupRepository()..inProgress = true;
        final fakeResourceRepo = _FakeResourceRepository()
          ..pendingJobPath = "/tmp/setup_staging/pending_setup.json"
          ..completedStaged = true;

        final cubit = DownloadCubit(
          downloadSetupResourcesUseCase: DownloadSetupResourcesUseCase(
            resourceRepository: fakeResourceRepo,
            setupRepository: fakeSetupRepo,
          ),
          backgroundDownloadService: fakeBg,
          resourceRepository: fakeResourceRepo,
          setupRepository: fakeSetupRepo,
        );

        await cubit.checkAndResumePendingSetup();
        expect(fakeResourceRepo.importCalls, equals(1));
        expect(cubit.state.status, equals(DownloadStatus.success));
        expect(fakeSetupRepo.inProgress, isFalse);
        expect(fakeSetupRepo.complete, isTrue);

        await cubit.close();
        fakeBg.dispose();
      },
    );

    test("cancelDownload cancels native job and resets staging", () async {
      final fakeBg = _FakeSetupBgService();
      final fakeSetupRepo = _FakeSetupRepository();
      final fakeResourceRepo = _FakeResourceRepository();

      final cubit = DownloadCubit(
        downloadSetupResourcesUseCase: DownloadSetupResourcesUseCase(
          resourceRepository: fakeResourceRepo,
          setupRepository: fakeSetupRepo,
        ),
        backgroundDownloadService: fakeBg,
        resourceRepository: fakeResourceRepo,
        setupRepository: fakeSetupRepo,
      );

      await cubit.startDownload(config: sampleConfig, segmentsUrl: "");
      await cubit.cancelDownload();

      expect(fakeBg.cancelCalls, equals(1));
      expect(fakeResourceRepo.clearCalls, equals(1));
      expect(fakeSetupRepo.inProgress, isFalse);
      expect(cubit.state.status, equals(DownloadStatus.initial));

      await cubit.close();
      fakeBg.dispose();
    });
  });
}
