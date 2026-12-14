import "dart:async";

import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/image_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_state.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";

/// Reusable offline archive Mushaf cubit with Android foreground service
/// support, iOS progress/status notifications, background sync, and single-flight
/// download management for any [ImageMushafConfig].
class ImageMushafCubit extends Cubit<IndoPakMushafState> {
  final ImageMushafConfig config;
  final ImageMushafDataSource dataSource;
  final BackgroundDownloadService? backgroundDownloadService;

  int? _pendingInitialPage;
  int _checkRequestId = 0;
  StreamSubscription<MushafDownloadSnapshot>? _bgSub;

  ImageMushafCubit({
    required this.config,
    required this.dataSource,
    this.backgroundDownloadService,
  }) : super(const IndoPakMushafState()) {
    _bgSub = backgroundDownloadService
        ?.mushafEventsFor(config.id)
        .listen(_onNativeEvent);
    checkStatus();
  }

  Future<void> prepareForOpen({
    int? initialPage,
    bool autoDownload = false,
  }) async {
    if (initialPage != null) {
      _pendingInitialPage = initialPage.clamp(1, config.totalPages);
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

    final snapshot = (await bg.getSnapshot()).mushafFor(config.id);
    if (isClosed) return;

    if (snapshot.isActive) {
      await _onNativeEvent(snapshot);
    } else if (state.isDownloading || state.isExtracting) {
      if (snapshot.status == "completed" ||
          await dataSource.isMushafDownloaded()) {
        await _finalizeReady();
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
                : "Downloading ${config.downloadTitle}...",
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
        await _finalizeReady();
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

  Future<void> checkStatus({
    int? initialPage,
    bool autoDownload = false,
  }) async {
    if (initialPage != null) {
      _pendingInitialPage = initialPage.clamp(1, config.totalPages);
    }

    if (state.isDownloading || state.isExtracting) {
      return;
    }

    final int requestId = ++_checkRequestId;
    emit(state.copyWith(isChecking: true, hasError: false, errorMessage: ""));

    try {
      final bg = backgroundDownloadService;
      if (bg != null && bg.isNativeAndroidSupported) {
        final snapshot = (await bg.getSnapshot()).mushafFor(config.id);
        if (isClosed || requestId != _checkRequestId) return;
        if (snapshot.isActive) {
          await _onNativeEvent(snapshot);
          return;
        }
      }

      final isDownloaded = await dataSource.isMushafDownloaded();
      if (isClosed || requestId != _checkRequestId) return;

      final basePath = await dataSource.getBasePath();
      if (isClosed || requestId != _checkRequestId) return;

      int lastPage = 1;
      if (isDownloaded) {
        if (_pendingInitialPage != null) {
          lastPage = _pendingInitialPage!;
          _pendingInitialPage = null;
          await dataSource.saveLastReadPage(lastPage);
        } else {
          lastPage = await dataSource.getLastReadPage();
        }
        if (isClosed || requestId != _checkRequestId) return;
        lastPage = lastPage.clamp(1, config.totalPages);
      }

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

  Future<void> _finalizeReady() async {
    final basePath = await dataSource.getBasePath();
    if (isClosed) return;
    final int? pending = _pendingInitialPage;
    _pendingInitialPage = null;
    final int resolvedPage = pending ?? await dataSource.getLastReadPage();
    if (isClosed) return;
    final int safePage = resolvedPage.clamp(1, config.totalPages);
    if (pending != null) {
      await dataSource.saveLastReadPage(safePage);
      if (isClosed) return;
    }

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

  Future<void> downloadMushaf() async {
    if (state.isDownloading || state.isExtracting) return;

    emit(
      state.copyWith(
        isChecking: false,
        isDownloading: true,
        isExtracting: false,
        downloadProgress: 0.0,
        downloadStatus: "Downloading ${config.downloadTitle}...",
        hasError: false,
        errorMessage: "",
      ),
    );

    final bg = backgroundDownloadService;
    if (bg != null && bg.isNativeAndroidSupported) {
      try {
        await bg.ensureNotificationPermission();
        final rootDir = await getApplicationDocumentsDirectory();
        final baseDirPath = await dataSource.getBasePath();
        final zipFilePath = p.join(rootDir.path, config.zipFileName);
        await bg.startMushafDownload(
          mushafId: config.id,
          title: config.downloadTitle,
          resultTitle: "${config.downloadTitle} Downloaded",
          resultBody: config.readyNotificationBody,
          primaryUrl: config.offlineZipUrl,
          fallbackUrl: config.fallbackZipUrl ?? "",
          zipFilePath: zipFilePath,
          baseDirPath: baseDirPath,
          readyMarkerFile: config.readyMarkerFile,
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

    final int? iosProgressId = bg?.iosProgressNotifIdFor(config.id);
    final int? iosResultId = bg?.iosResultNotifIdFor(config.id);

    try {
      if (bg != null) {
        await bg.ensureNotificationPermission();
      }
      await dataSource.downloadFullOfflinePackage(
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
          if (bg != null &&
              bg.isIosLocalNotificationSupported &&
              iosProgressId != null) {
            bg.showIosProgressNotification(
              id: iosProgressId,
              title: isExtracting
                  ? "Installing ${config.downloadTitle}"
                  : "Downloading ${config.downloadTitle}",
              body: status,
              progress: clamped,
            );
          }
        },
      );
      if (isClosed) return;

      if (bg != null &&
          bg.isIosLocalNotificationSupported &&
          iosProgressId != null &&
          iosResultId != null) {
        await bg.cancelIosNotification(iosProgressId);
        await bg.showIosResultNotification(
          id: iosResultId,
          title: "${config.downloadTitle} Downloaded",
          body: config.readyNotificationBody,
        );
      }

      await _finalizeReady();
    } on ImageMushafDownloadCancelledException {
      if (bg != null &&
          bg.isIosLocalNotificationSupported &&
          iosProgressId != null) {
        await bg.cancelIosNotification(iosProgressId);
      }
      if (isClosed) return;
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
    } catch (e) {
      if (bg != null &&
          bg.isIosLocalNotificationSupported &&
          iosProgressId != null &&
          iosResultId != null) {
        await bg.cancelIosNotification(iosProgressId);
        await bg.showIosResultNotification(
          id: iosResultId,
          title: "${config.downloadTitle} Download Failed",
          body: "Please check your internet connection and try again.",
        );
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          isChecking: false,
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
      bg.cancelMushafDownload(mushafId: config.id);
    } else if (bg != null && bg.isIosLocalNotificationSupported) {
      bg.cancelIosNotification(bg.iosProgressNotifIdFor(config.id));
    }
    dataSource.cancelOfflineDownload();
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
    await dataSource.deleteAllData();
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
    final safePage = page.clamp(1, config.totalPages);
    await dataSource.saveLastReadPage(safePage);
    if (isClosed) return;
    if (state.currentPage != safePage) {
      emit(state.copyWith(currentPage: safePage));
    }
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
