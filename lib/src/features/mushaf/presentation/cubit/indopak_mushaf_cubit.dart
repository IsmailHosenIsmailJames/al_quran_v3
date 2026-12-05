import "dart:async";

import "package:al_quran_v3/src/features/mushaf/data/datasources/indopak_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/indopak_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_state.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class IndoPakMushafCubit extends Cubit<IndoPakMushafState> {
  final IndoPakMushafDataSource dataSource;

  int? _pendingInitialPage;
  int _checkRequestId = 0;

  IndoPakMushafCubit({required this.dataSource})
    : super(const IndoPakMushafState()) {
    checkStatus();
  }

  Future<void> prepareForOpen({
    int? initialPage,
    bool autoDownload = false,
  }) async {
    if (initialPage != null) {
      _pendingInitialPage = initialPage.clamp(
        1,
        IndopakMushafMetadata.totalPages,
      );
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

  Future<void> checkStatus({
    int? initialPage,
    bool autoDownload = false,
  }) async {
    if (initialPage != null) {
      _pendingInitialPage = initialPage.clamp(
        1,
        IndopakMushafMetadata.totalPages,
      );
    }

    if (state.isDownloading || state.isExtracting) {
      return;
    }

    final int requestId = ++_checkRequestId;
    emit(state.copyWith(isChecking: true, hasError: false, errorMessage: ""));

    try {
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
        lastPage = lastPage.clamp(1, IndopakMushafMetadata.totalPages);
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
    final int safePage = resolvedPage.clamp(1, IndopakMushafMetadata.totalPages);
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
        downloadStatus: "Downloading Indo-Pak Mushaf...",
        hasError: false,
        errorMessage: "",
      ),
    );

    try {
      await dataSource.downloadFullOfflinePackage(
        onProgress: (progress, status) {
          if (isClosed) return;
          final clamped = progress.clamp(0.0, 1.0);
          emit(
            state.copyWith(
              downloadProgress: clamped,
              downloadStatus: status,
              isExtracting: clamped >= 0.75,
            ),
          );
        },
      );
      if (isClosed) return;
      await _finalizeReady();
    } on IndoPakDownloadCancelledException {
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
    final safePage = page.clamp(1, IndopakMushafMetadata.totalPages);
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
}
