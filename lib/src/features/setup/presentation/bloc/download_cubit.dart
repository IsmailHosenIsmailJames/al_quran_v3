import "dart:async";

import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:al_quran_v3/src/features/setup/domain/entities/download_progress.dart";
import "package:al_quran_v3/src/features/setup/domain/entities/setup_config.dart";
import "package:al_quran_v3/src/features/setup/domain/repositories/i_resource_repository.dart";
import "package:al_quran_v3/src/features/setup/domain/repositories/i_setup_repository.dart";
import "package:al_quran_v3/src/features/setup/domain/usecases/download_setup_resources_usecase.dart";
import "package:al_quran_v3/src/features/setup/presentation/bloc/download_state.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class DownloadCubit extends Cubit<DownloadState> {
  final DownloadSetupResourcesUseCase downloadSetupResourcesUseCase;
  final BackgroundDownloadService? _backgroundDownloadService;
  final IResourceRepository _resourceRepository;
  final ISetupRepository _setupRepository;

  StreamSubscription<DownloadProgress>? _subscription;
  StreamSubscription<SetupDownloadSnapshot>? _bgSub;

  String? _activeJobFilePath;
  SetupConfig? _lastConfig;
  String? _lastSegmentsUrl;
  bool _isImporting = false;

  DownloadCubit({
    required this.downloadSetupResourcesUseCase,
    BackgroundDownloadService? backgroundDownloadService,
    IResourceRepository? resourceRepository,
    ISetupRepository? setupRepository,
  }) : _backgroundDownloadService = backgroundDownloadService,
       _resourceRepository =
           resourceRepository ?? downloadSetupResourcesUseCase.resourceRepository,
       _setupRepository =
           setupRepository ?? downloadSetupResourcesUseCase.setupRepository,
       super(DownloadState.initial()) {
    _bgSub = _backgroundDownloadService?.setupEvents.listen(_onNativeEvent);
  }

  Future<void> startDownload({
    required SetupConfig config,
    required String segmentsUrl,
  }) async {
    if (state.status == DownloadStatus.downloading || _isImporting) {
      return;
    }

    _lastConfig = config;
    _lastSegmentsUrl = segmentsUrl;

    emit(
      DownloadState(
        status: DownloadStatus.downloading,
        progress: DownloadProgress.inProgress(
          stepName: "Starting setup downloads...",
        ),
      ),
    );

    final bg = _backgroundDownloadService;
    if (bg != null && bg.isNativeAndroidSupported) {
      try {
        await bg.ensureNotificationPermission();
        await _setupRepository.saveSetupInProgress(true);
        final jobFilePath = await _resourceRepository.prepareSetupStagingJob(
          config: config,
          segmentsUrl: segmentsUrl,
        );
        _activeJobFilePath = jobFilePath;
        await bg.startSetupDownload(jobFilePath: jobFilePath);
      } catch (e) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: DownloadStatus.failure,
            errorMessage: e.toString(),
          ),
        );
      }
      return;
    }

    await bg?.ensureNotificationPermission();
    await _subscription?.cancel();
    _subscription = downloadSetupResourcesUseCase
        .execute(config: config, segmentsUrl: segmentsUrl)
        .listen(
          (progress) async {
            if (isClosed) return;
            if (progress.status == DownloadStepStatus.completed) {
              if (bg != null && bg.isIosLocalNotificationSupported) {
                await bg.cancelIosNotification(
                  BackgroundDownloadService.setupNotifId,
                );
                await bg.showIosResultNotification(
                  id: BackgroundDownloadService.setupNotifId + 100,
                  title: "Al-Quran Setup Complete",
                  body: "All initial resources are ready.",
                );
              }
              if (isClosed) return;
              emit(
                state.copyWith(
                  status: DownloadStatus.success,
                  progress: progress,
                  errorMessage: null,
                ),
              );
            } else if (progress.status == DownloadStepStatus.failed) {
              if (bg != null && bg.isIosLocalNotificationSupported) {
                await bg.cancelIosNotification(
                  BackgroundDownloadService.setupNotifId,
                );
                await bg.showIosResultNotification(
                  id: BackgroundDownloadService.setupNotifId + 100,
                  title: "Al-Quran Setup Failed",
                  body:
                      progress.errorMessage ??
                      "An error occurred during download.",
                );
              }
              if (isClosed) return;
              emit(
                state.copyWith(
                  status: DownloadStatus.failure,
                  progress: progress,
                  errorMessage:
                      progress.errorMessage ??
                      "An error occurred during download.",
                ),
              );
            } else {
              if (bg != null && bg.isIosLocalNotificationSupported) {
                bg.showIosProgressNotification(
                  id: BackgroundDownloadService.setupNotifId,
                  title: "Setting up Al-Quran",
                  body: progress.stepName,
                  progress: progress.percentage ?? 0.0,
                );
              }
              emit(
                state.copyWith(
                  status: DownloadStatus.downloading,
                  progress: progress,
                  errorMessage: null,
                ),
              );
            }
          },
          onError: (Object error) {
            if (isClosed) return;
            emit(
              state.copyWith(
                status: DownloadStatus.failure,
                errorMessage: error.toString(),
              ),
            );
          },
        );
  }

  Future<void> _onNativeEvent(SetupDownloadSnapshot snapshot) async {
    if (isClosed) return;

    switch (snapshot.status) {
      case "downloading":
        if (snapshot.jobFilePath != null) {
          _activeJobFilePath = snapshot.jobFilePath;
        }
        emit(
          state.copyWith(
            status: DownloadStatus.downloading,
            progress: DownloadProgress.inProgress(
              stepName: snapshot.stepName.isNotEmpty
                  ? snapshot.stepName
                  : "Downloading setup resources...",
              percentage: snapshot.progress,
              currentStepIndex: snapshot.currentStepIndex,
              totalSteps: snapshot.totalSteps,
            ),
            errorMessage: null,
          ),
        );
        break;
      case "downloaded":
        final path =
            snapshot.jobFilePath ??
            _activeJobFilePath ??
            await _resourceRepository.getPendingSetupJobPath();
        if (path != null) {
          await _importStagedResources(path);
        }
        break;
      case "cancelled":
        if (_isImporting) return;
        await _setupRepository.saveSetupInProgress(false);
        await _resourceRepository.clearSetupStaging();
        _activeJobFilePath = null;
        if (!isClosed) {
          emit(DownloadState.initial());
        }
        break;
      case "failed":
        if (_isImporting) return;
        emit(
          state.copyWith(
            status: DownloadStatus.failure,
            progress: DownloadProgress.failed(
              stepName: snapshot.stepName.isNotEmpty
                  ? snapshot.stepName
                  : "Setup Download",
              errorMessage:
                  snapshot.error ?? "Failed to download setup resources.",
              currentStepIndex: snapshot.currentStepIndex,
            ),
            errorMessage:
                snapshot.error ?? "Failed to download setup resources.",
          ),
        );
        break;
    }
  }

  Future<void> _importStagedResources(
    String jobFilePath, {
    bool showCompletionNotification = true,
  }) async {
    if (_isImporting || isClosed) return;
    _isImporting = true;

    try {
      await for (final progress
          in _resourceRepository.importStagedSetupResources(
            jobFilePath: jobFilePath,
            onStageUpdate: (pVal, stepName, stepIndex) async {
              await _backgroundDownloadService?.updateSetupNotification(
                progress: pVal,
                stepName: stepName,
                stepIndex: stepIndex,
              );
            },
          )) {
        if (isClosed) break;

        if (progress.status == DownloadStepStatus.completed) {
          await _setupRepository.saveSetupInProgress(false);
          await _setupRepository.saveSetupComplete(true);
          await _backgroundDownloadService?.finishSetupNotification(
            success: true,
            message: "All initial resources are ready.",
            showNotification: showCompletionNotification,
          );
          _activeJobFilePath = null;
          if (!isClosed) {
            emit(
              state.copyWith(
                status: DownloadStatus.success,
                progress: progress,
                errorMessage: null,
              ),
            );
          }
        } else if (progress.status == DownloadStepStatus.failed) {
          await _backgroundDownloadService?.finishSetupNotification(
            success: false,
            message:
                progress.errorMessage ?? "Failed to install setup resources.",
          );
          if (!isClosed) {
            emit(
              state.copyWith(
                status: DownloadStatus.failure,
                progress: progress,
                errorMessage:
                    progress.errorMessage ??
                    "An error occurred during setup installation.",
              ),
            );
          }
        } else {
          emit(
            state.copyWith(
              status: DownloadStatus.downloading,
              progress: progress,
              errorMessage: null,
            ),
          );
        }
      }
    } catch (e) {
      await _backgroundDownloadService?.finishSetupNotification(
        success: false,
        message: e.toString(),
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            status: DownloadStatus.failure,
            errorMessage: e.toString(),
          ),
        );
      }
    } finally {
      _isImporting = false;
    }
  }

  Future<void> checkAndResumePendingSetup() async {
    if (_isImporting || isClosed) return;

    final bg = _backgroundDownloadService;
    if (bg != null && bg.isNativeAndroidSupported) {
      final snapshot = (await bg.getSnapshot()).setup;
      if (isClosed) return;

      if (snapshot.status == "downloading" || snapshot.status == "importing") {
        _activeJobFilePath ??= snapshot.jobFilePath;
        emit(
          state.copyWith(
            status: DownloadStatus.downloading,
            progress: DownloadProgress.inProgress(
              stepName: snapshot.stepName.isNotEmpty
                  ? snapshot.stepName
                  : "Downloading setup resources...",
              percentage: snapshot.progress,
              currentStepIndex: snapshot.currentStepIndex,
              totalSteps: snapshot.totalSteps,
            ),
            errorMessage: null,
          ),
        );
        return;
      }

      if (snapshot.status == "downloaded") {
        final jobPath =
            snapshot.jobFilePath ??
            _activeJobFilePath ??
            await _resourceRepository.getPendingSetupJobPath();
        if (jobPath != null) {
          await _importStagedResources(
            jobPath,
            showCompletionNotification: false,
          );
          return;
        }
      }

      if (snapshot.status == "failed") {
        _activeJobFilePath ??= snapshot.jobFilePath;
        emit(
          state.copyWith(
            status: DownloadStatus.failure,
            errorMessage:
                snapshot.error ?? "Failed to download setup resources.",
          ),
        );
        return;
      }

      if (snapshot.status == "cancelled") {
        await _setupRepository.saveSetupInProgress(false);
        await _resourceRepository.clearSetupStaging();
        _activeJobFilePath = null;
        if (!isClosed) emit(DownloadState.initial());
        return;
      }
    }

    if (await _resourceRepository.hasCompletedStagedDownloads()) {
      final jobPath = await _resourceRepository.getPendingSetupJobPath();
      if (jobPath != null) {
        await _importStagedResources(
          jobPath,
          showCompletionNotification: false,
        );
        return;
      }
    }

    final pendingPath = await _resourceRepository.getPendingSetupJobPath();
    if (await _setupRepository.isSetupInProgress() && pendingPath != null) {
      _activeJobFilePath = pendingPath;
      if (!isClosed && state.status == DownloadStatus.initial) {
        emit(
          state.copyWith(
            status: DownloadStatus.failure,
            errorMessage:
                "Setup download was interrupted. Tap Retry to resume.",
          ),
        );
      }
    }
  }

  Future<void> retryPendingOrConfig({
    SetupConfig? config,
    String? segmentsUrl,
  }) async {
    if (_isImporting || state.status == DownloadStatus.downloading) return;

    final bg = _backgroundDownloadService;
    if (bg != null && bg.isNativeAndroidSupported) {
      if (await _resourceRepository.hasCompletedStagedDownloads()) {
        final jobPath = await _resourceRepository.getPendingSetupJobPath();
        if (jobPath != null) {
          await _importStagedResources(jobPath);
          return;
        }
      }

      final pendingPath =
          _activeJobFilePath ?? await _resourceRepository.getPendingSetupJobPath();
      if (pendingPath != null) {
        emit(
          state.copyWith(
            status: DownloadStatus.downloading,
            progress: DownloadProgress.inProgress(
              stepName: "Resuming setup downloads...",
            ),
            errorMessage: null,
          ),
        );
        await bg.ensureNotificationPermission();
        await bg.startSetupDownload(jobFilePath: pendingPath);
        return;
      }
    }

    final targetConfig = config ?? _lastConfig;
    if (targetConfig != null) {
      await startDownload(
        config: targetConfig,
        segmentsUrl: segmentsUrl ?? _lastSegmentsUrl ?? "",
      );
    }
  }

  Future<void> cancelDownload() async {
    await _subscription?.cancel();
    _subscription = null;
    final bg = _backgroundDownloadService;
    if (bg != null && bg.isNativeAndroidSupported) {
      await bg.cancelSetupDownload();
    } else if (bg != null && bg.isIosLocalNotificationSupported) {
      await bg.cancelIosNotification(BackgroundDownloadService.setupNotifId);
    }
    await _setupRepository.saveSetupInProgress(false);
    await _resourceRepository.clearSetupStaging();
    _activeJobFilePath = null;
    if (!isClosed) {
      emit(DownloadState.initial());
    }
  }

  void reset() {
    _subscription?.cancel();
    emit(DownloadState.initial());
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _bgSub?.cancel();
    return super.close();
  }
}
