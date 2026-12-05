import "package:freezed_annotation/freezed_annotation.dart";

part "indopak_mushaf_state.freezed.dart";

@freezed
abstract class IndoPakMushafState with _$IndoPakMushafState {
  const factory IndoPakMushafState({
    @Default(true) bool isChecking,
    @Default(false) bool isDownloading,
    @Default(false) bool isExtracting,
    @Default(0.0) double downloadProgress,
    @Default("") String downloadStatus,
    @Default(false) bool hasError,
    @Default("") String errorMessage,
    @Default(false) bool dataReady,
    @Default("") String baseDirPath,
    @Default(1) int currentPage,
    @Default(true) bool isUiVisible,
  }) = _IndoPakMushafState;
}
