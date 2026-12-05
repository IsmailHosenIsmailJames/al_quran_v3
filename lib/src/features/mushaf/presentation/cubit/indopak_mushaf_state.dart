import "package:freezed_annotation/freezed_annotation.dart";

part "indopak_mushaf_state.freezed.dart";

@freezed
abstract class IndoPakMushafState with _$IndoPakMushafState {
  const factory IndoPakMushafState({
    @Default(1) int currentPage,
    @Default(true) bool isUiVisible,
    @Default(false) bool isFullyDownloaded,
    @Default(0) int cachedPageCount,
    @Default(false) bool isDownloadingOffline,
    @Default(false) bool isExtractingOffline,
    @Default(0.0) double offlineDownloadProgress,
    @Default("") String offlineDownloadStatus,
    @Default(false) bool hasOfflineError,
    @Default("") String offlineErrorMessage,
    @Default(0) int cacheRevision,
  }) = _IndoPakMushafState;
}
