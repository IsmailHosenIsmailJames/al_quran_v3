import "dart:io";

import "package:al_quran_v3/src/features/mushaf/data/datasources/indopak_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/indopak_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_state.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class IndoPakMushafCubit extends Cubit<IndoPakMushafState> {
  final IndoPakMushafDataSource dataSource;

  IndoPakMushafCubit({required this.dataSource})
    : super(const IndoPakMushafState());

  Future<void> prepareForOpen({int? initialPage}) async {
    final stats = await dataSource.getCacheStats();
    if (isClosed) return;

    final int targetPage = initialPage != null
        ? initialPage.clamp(1, IndopakMushafMetadata.totalPages)
        : await dataSource.getLastReadPage();
    if (isClosed) return;

    emit(
      state.copyWith(
        currentPage: targetPage,
        isFullyDownloaded: stats.isFullyDownloaded,
        cachedPageCount: stats.cachedPages,
      ),
    );

    if (initialPage != null) {
      await dataSource.saveLastReadPage(targetPage);
    }

    dataSource.prefetchAdjacentPages(targetPage);
  }

  Future<void> setPage(int page) async {
    final safePage = page.clamp(1, IndopakMushafMetadata.totalPages);
    if (state.currentPage != safePage) {
      emit(state.copyWith(currentPage: safePage));
    }
    await dataSource.saveLastReadPage(safePage);
    dataSource.prefetchAdjacentPages(safePage);
  }

  Future<File?> loadPageFile(int page) async {
    final hadCached = await dataSource.getCachedPageFile(page) != null;
    final file = await dataSource.fetchAndCachePage(page);
    if (!hadCached && file != null && !isClosed) {
      final stats = await dataSource.getCacheStats();
      if (!isClosed) {
        emit(
          state.copyWith(
            isFullyDownloaded: stats.isFullyDownloaded,
            cachedPageCount: stats.cachedPages,
          ),
        );
      }
    }
    return file;
  }

  Future<void> downloadOfflinePackage() async {
    if (state.isDownloadingOffline || state.isExtractingOffline) return;

    emit(
      state.copyWith(
        isDownloadingOffline: true,
        isExtractingOffline: false,
        offlineDownloadProgress: 0.0,
        offlineDownloadStatus: "Downloading Indo-Pak Mushaf...",
        hasOfflineError: false,
        offlineErrorMessage: "",
      ),
    );

    try {
      await dataSource.downloadFullOfflinePackage(
        onProgress: (progress, status) {
          if (isClosed) return;
          final clamped = progress.clamp(0.0, 1.0);
          emit(
            state.copyWith(
              offlineDownloadProgress: clamped,
              offlineDownloadStatus: status,
              isExtractingOffline: clamped >= 0.75,
            ),
          );
        },
      );
      if (isClosed) return;
      final stats = await dataSource.getCacheStats();
      if (isClosed) return;
      emit(
        state.copyWith(
          isDownloadingOffline: false,
          isExtractingOffline: false,
          offlineDownloadProgress: 1.0,
          offlineDownloadStatus: "Done",
          isFullyDownloaded: stats.isFullyDownloaded,
          cachedPageCount: stats.cachedPages,
          hasOfflineError: false,
          offlineErrorMessage: "",
          cacheRevision: state.cacheRevision + 1,
        ),
      );
    } on IndoPakDownloadCancelledException {
      if (isClosed) return;
      emit(
        state.copyWith(
          isDownloadingOffline: false,
          isExtractingOffline: false,
          offlineDownloadProgress: 0.0,
          offlineDownloadStatus: "",
          hasOfflineError: false,
          offlineErrorMessage: "",
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isDownloadingOffline: false,
          isExtractingOffline: false,
          hasOfflineError: true,
          offlineErrorMessage: e.toString(),
          offlineDownloadStatus:
              "Download failed. Please check your connection and try again.",
        ),
      );
    }
  }

  void cancelOfflineDownload() {
    dataSource.cancelOfflineDownload();
    if (isClosed) return;
    emit(
      state.copyWith(
        isDownloadingOffline: false,
        isExtractingOffline: false,
        offlineDownloadProgress: 0.0,
        offlineDownloadStatus: "",
        hasOfflineError: false,
        offlineErrorMessage: "",
      ),
    );
  }

  Future<void> deleteOfflineData() async {
    await dataSource.deleteAllData();
    if (isClosed) return;
    emit(
      state.copyWith(
        isFullyDownloaded: false,
        cachedPageCount: 0,
        isDownloadingOffline: false,
        isExtractingOffline: false,
        offlineDownloadProgress: 0.0,
        offlineDownloadStatus: "",
        hasOfflineError: false,
        offlineErrorMessage: "",
        cacheRevision: state.cacheRevision + 1,
      ),
    );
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
