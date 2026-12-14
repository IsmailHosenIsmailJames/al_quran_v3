import "dart:async";

import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/mushaf_local_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/mushaf_remote_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/usecases/mushaf_usecases.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_state.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";
import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";

@lazySingleton
class MushafCubit extends Cubit<MushafState> {
  final CheckMushafDownloadedUseCase checkDownloadedUseCase;
  final DownloadMushafUseCase downloadUseCase;
  final DeleteMushafUseCase deleteUseCase;
  final GetMushafLastPageUseCase getLastPageUseCase;
  final SaveMushafLastPageUseCase saveLastPageUseCase;
  final GetMushafBasePathUseCase getBasePathUseCase;
  final BackgroundDownloadService? backgroundDownloadService;

  int? _pendingInitialPage;
  int _checkRequestId = 0;
  StreamSubscription<MushafDownloadSnapshot>? _bgSub;

  MushafCubit({
    required this.checkDownloadedUseCase,
    required this.downloadUseCase,
    required this.deleteUseCase,
    required this.getLastPageUseCase,
    required this.saveLastPageUseCase,
    required this.getBasePathUseCase,
    this.backgroundDownloadService,
  }) : super(const MushafState()) {
    _bgSub = backgroundDownloadService
        ?.mushafEventsFor("uthmani")
        .listen(_onNativeEvent);
    checkStatus();
  }

  Future<void> prepareForOpen({
    int? initialPage,
    bool autoDownload = false,
  }) async {
    if (initialPage != null) {
      _pendingInitialPage = initialPage.clamp(1, MushafPageHelper.totalPages);
    }

    if (state.isDownloading || state.isExtracting) {
      return;
    }

    if (state.dataReady && !state.isChecking) {
      if (_pendingInitialPage != null) {
        final target = _pendingInitialPage!;
        _pendingInitialPage = null;
        await setPage(target);
      }
      return;
    }

    await checkStatus(initialPage: initialPage, autoDownload: autoDownload);
  }

  Future<void> syncFromBackground() async {
    final bg = backgroundDownloadService;
    if (bg == null || !bg.isNativeAndroidSupported) return;

    final snapshot = (await bg.getSnapshot()).mushaf;
    if (isClosed) return;

    if (snapshot.isActive) {
      await _onNativeEvent(snapshot);
    } else if (state.isDownloading || state.isExtracting) {
      if (snapshot.status == "completed" || await checkDownloadedUseCase()) {
        await _finalizeMushafReady();
      } else if (snapshot.status == "failed") {
        await _onNativeEvent(snapshot);
      } else {
        emit(
          state.copyWith(
            isChecking: false,
            isDownloading: false,
            isExtracting: false,
            downloadProgress: 0.0,
            downloadStatus: "",
            hasError: false,
            errorMessage: "",
          ),
        );
      }
    }
  }

  Future<void> _onNativeEvent(MushafDownloadSnapshot snapshot) async {
    if (isClosed) return;

    switch (snapshot.status) {
      case "downloading":
        emit(
          state.copyWith(
            isChecking: false,
            isDownloading: true,
            isExtracting: false,
            downloadProgress: snapshot.progress.clamp(0.0, 1.0),
            downloadStatus: snapshot.message.isNotEmpty
                ? snapshot.message
                : "Downloading Mushaf Data...",
            hasError: false,
            errorMessage: "",
          ),
        );
        break;
      case "extracting":
        emit(
          state.copyWith(
            isChecking: false,
            isDownloading: true,
            isExtracting: true,
            downloadProgress: snapshot.progress.clamp(0.0, 1.0),
            downloadStatus: snapshot.message.isNotEmpty
                ? snapshot.message
                : "Extracting Data...",
            hasError: false,
            errorMessage: "",
          ),
        );
        break;
      case "completed":
        await _finalizeMushafReady();
        break;
      case "cancelled":
        emit(
          state.copyWith(
            isChecking: false,
            isDownloading: false,
            isExtracting: false,
            downloadProgress: 0.0,
            downloadStatus: "",
            hasError: false,
            errorMessage: "",
          ),
        );
        break;
      case "failed":
        emit(
          state.copyWith(
            isChecking: false,
            isDownloading: false,
            isExtracting: false,
            hasError: true,
            errorMessage: snapshot.error ?? snapshot.message,
            downloadStatus:
                "Download failed. Please check your connection and try again.",
          ),
        );
        break;
    }
  }

  Future<void> _finalizeMushafReady() async {
    final basePath = await getBasePathUseCase();
    if (isClosed) return;
    final lastPage = _pendingInitialPage ?? await getLastPageUseCase();
    if (isClosed) return;
    _pendingInitialPage = null;
    final safePage = lastPage.clamp(1, MushafPageHelper.totalPages);

    emit(
      state.copyWith(
        isChecking: false,
        isDownloading: false,
        isExtracting: false,
        downloadProgress: 1.0,
        downloadStatus: "Done",
        dataReady: true,
        baseDirPath: basePath,
        currentPage: safePage,
        hasError: false,
        errorMessage: "",
      ),
    );
  }

  Future<void> checkStatus({
    int? initialPage,
    bool autoDownload = false,
  }) async {
    if (initialPage != null) {
      _pendingInitialPage = initialPage.clamp(1, MushafPageHelper.totalPages);
    }

    if (state.isDownloading || state.isExtracting) {
      return;
    }

    final int requestId = ++_checkRequestId;
    emit(state.copyWith(isChecking: true, hasError: false, errorMessage: ""));

    try {
      final bg = backgroundDownloadService;
      if (bg != null && bg.isNativeAndroidSupported) {
        final snapshot = (await bg.getSnapshot()).mushaf;
        if (isClosed || requestId != _checkRequestId) return;
        if (snapshot.isActive) {
          await _onNativeEvent(snapshot);
          return;
        }
      }

      final isDownloaded = await checkDownloadedUseCase();
      if (isClosed || requestId != _checkRequestId) return;

      final basePath = await getBasePathUseCase();
      if (isClosed || requestId != _checkRequestId) return;

      int lastPage = 1;
      if (isDownloaded) {
        if (_pendingInitialPage != null) {
          lastPage = _pendingInitialPage!;
          _pendingInitialPage = null;
        } else {
          lastPage = await getLastPageUseCase();
          if (isClosed || requestId != _checkRequestId) return;
          if (lastPage < 1 || lastPage > MushafPageHelper.totalPages) {
            lastPage = 1;
          }
        }
      }
      if (isClosed || requestId != _checkRequestId) return;
      emit(
        state.copyWith(
          isChecking: false,
          dataReady: isDownloaded,
          baseDirPath: basePath,
          currentPage: lastPage,
          hasError: false,
          errorMessage: "",
        ),
      );

      if (!isDownloaded &&
          autoDownload &&
          !isClosed &&
          !state.isDownloading &&
          !state.isExtracting) {
        unawaited(downloadMushaf());
      }
    } catch (e) {
      if (isClosed || requestId != _checkRequestId) return;
      emit(
        state.copyWith(
          isChecking: false,
          hasError: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> downloadMushaf() async {
    if (state.isDownloading || state.isExtracting) {
      return;
    }

    emit(
      state.copyWith(
        isChecking: false,
        isDownloading: true,
        isExtracting: false,
        downloadProgress: 0.0,
        downloadStatus: "Downloading Mushaf Data...",
        hasError: false,
        errorMessage: "",
      ),
    );

    final bg = backgroundDownloadService;
    if (bg != null && bg.isNativeAndroidSupported) {
      try {
        await bg.ensureNotificationPermission();
        final rootDir = await getApplicationDocumentsDirectory();
        final baseDirPath = await getBasePathUseCase();
        final zipFilePath = p.join(rootDir.path, "KFGQPC_V4_layout.zip");
        await bg.startMushafDownload(
          primaryUrl: MushafRemoteDataSource.primaryDownloadUrl,
          fallbackUrl: MushafRemoteDataSource.fallbackDownloadUrl,
          zipFilePath: zipFilePath,
          baseDirPath: baseDirPath,
          readyMarkerFile: MushafLocalDataSource.readyMarkerFile,
        );
      } catch (e) {
        if (isClosed) return;
        emit(
          state.copyWith(
            isDownloading: false,
            isExtracting: false,
            hasError: true,
            errorMessage: e.toString(),
            downloadStatus:
                "Download failed. Please check your connection and try again.",
          ),
        );
      }
      return;
    }

    try {
      if (bg != null) {
        await bg.ensureNotificationPermission();
      }
      await downloadUseCase(
        onProgress: (progress, status) {
          if (isClosed) return;
          final clamped = progress.clamp(0.0, 1.0);
          final isExtracting = clamped >= 0.5;
          emit(
            state.copyWith(
              downloadProgress: clamped,
              downloadStatus: status,
              isExtracting: isExtracting,
            ),
          );
          if (bg != null && bg.isIosLocalNotificationSupported) {
            bg.showIosProgressNotification(
              id: BackgroundDownloadService.mushafNotifId,
              title: isExtracting ? "Installing Mushaf" : "Downloading Mushaf",
              body: status,
              progress: clamped,
            );
          }
        },
      );
      if (isClosed) return;

      if (bg != null && bg.isIosLocalNotificationSupported) {
        await bg.cancelIosNotification(BackgroundDownloadService.mushafNotifId);
        await bg.showIosResultNotification(
          id: BackgroundDownloadService.mushafNotifId + 100,
          title: "Mushaf Downloaded",
          body: "15-Line Madani Mushaf is ready for offline reading.",
        );
      }

      await _finalizeMushafReady();
    } on MushafDownloadCancelledException {
      if (bg != null && bg.isIosLocalNotificationSupported) {
        await bg.cancelIosNotification(BackgroundDownloadService.mushafNotifId);
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          isDownloading: false,
          isExtracting: false,
          downloadProgress: 0.0,
          downloadStatus: "",
          hasError: false,
          errorMessage: "",
        ),
      );
    } catch (e) {
      if (bg != null && bg.isIosLocalNotificationSupported) {
        await bg.cancelIosNotification(BackgroundDownloadService.mushafNotifId);
        await bg.showIosResultNotification(
          id: BackgroundDownloadService.mushafNotifId + 100,
          title: "Mushaf Download Failed",
          body: "Please check your internet connection and try again.",
        );
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          isDownloading: false,
          isExtracting: false,
          hasError: true,
          errorMessage: e.toString(),
          downloadStatus:
              "Download failed. Please check your connection and try again.",
        ),
      );
    }
  }

  void cancelDownload() {
    final bg = backgroundDownloadService;
    if (bg != null && bg.isNativeAndroidSupported) {
      bg.cancelMushafDownload();
    } else if (bg != null && bg.isIosLocalNotificationSupported) {
      bg.cancelIosNotification(BackgroundDownloadService.mushafNotifId);
    }
    downloadUseCase.cancel();
    if (isClosed) return;
    emit(
      state.copyWith(
        isDownloading: false,
        isExtracting: false,
        downloadProgress: 0.0,
        downloadStatus: "",
        hasError: false,
        errorMessage: "",
      ),
    );
  }

  Future<void> deleteMushaf() async {
    await deleteUseCase();
    if (isClosed) return;
    emit(
      state.copyWith(
        dataReady: false,
        isDownloading: false,
        isExtracting: false,
        downloadProgress: 0.0,
        downloadStatus: "",
        hasError: false,
        errorMessage: "",
      ),
    );
  }

  Future<void> setPage(int page) async {
    final safePage = page.clamp(1, MushafPageHelper.totalPages);
    await saveLastPageUseCase(safePage);
    if (isClosed) return;
    emit(state.copyWith(currentPage: safePage));
  }

  void toggleUiVisibility() {
    emit(state.copyWith(isUiVisible: !state.isUiVisible));
  }

  void setUiVisibility(bool visible) {
    if (state.isUiVisible != visible) {
      emit(state.copyWith(isUiVisible: visible));
    }
  }

  @override
  Future<void> close() {
    _bgSub?.cancel();
    return super.close();
  }
}
