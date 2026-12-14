import "dart:async";

import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:injectable/injectable.dart";

part 'audio_download_cubit.freezed.dart';
part 'audio_download_cubit.g.dart';

@freezed
abstract class AudioDownloadState with _$AudioDownloadState {
  @JsonSerializable(explicitToJson: true)
  const factory AudioDownloadState({
    @Default(0) int surahNumber,
    @Default(0.0) double progress,
    @Default(false) bool isDownloading,
    @Default("") String reciterKey,
    @Default("") String reciterName,
    @Default("") String surahName,
    @Default(0) int downloadedAyahs,
    @Default(0) int totalAyahs,
    @Default(false) bool isBulkDownloading,
    @Default(0) int bulkCompletedSurahs,
    @Default(0) int bulkTotalSurahs,
    @Default(0) int lastCompletedSurahId,
    @Default(0) int completionTick,
    String? errorMessage,
    @Default(false) bool lastCancelled,
  }) = _AudioDownloadState;

  factory AudioDownloadState.fromJson(Map<String, dynamic> json) =>
      _$AudioDownloadStateFromJson(json);
}

@lazySingleton
class AudioDownloadCubit extends Cubit<AudioDownloadState> {
  final BackgroundDownloadService? _backgroundDownloadService;
  StreamSubscription<AudioDownloadSnapshot>? _bgSub;

  /// Live map of surah IDs to per-surah download progress during parallel
  /// bulk downloads (up to 3 active surahs at once).
  final ValueNotifier<Map<int, double>> activeSurahProgressNotifier =
      ValueNotifier<Map<int, double>>(const {});

  /// Live map of surah IDs to completed ayah counts during parallel downloads.
  final ValueNotifier<Map<int, int>> activeSurahDoneAyahsNotifier =
      ValueNotifier<Map<int, int>>(const {});

  Map<int, double> get activeSurahProgress =>
      activeSurahProgressNotifier.value;

  Map<int, int> get activeSurahDoneAyahs =>
      activeSurahDoneAyahsNotifier.value;

  AudioDownloadCubit({BackgroundDownloadService? backgroundDownloadService})
    : _backgroundDownloadService = backgroundDownloadService,
      super(const AudioDownloadState()) {
    _bgSub = _backgroundDownloadService?.audioEvents.listen(_onNativeEvent);
  }

  Future<void> syncFromBackground() async {
    final bg = _backgroundDownloadService;
    if (bg == null || !bg.isNativeAndroidSupported) return;
    final snapshot = (await bg.getSnapshot()).audio;
    if (isClosed) return;

    if (snapshot.isActive) {
      _onNativeEvent(snapshot);
    } else if (state.isDownloading || state.isBulkDownloading) {
      if (snapshot.status == "completed" ||
          snapshot.status == "cancelled" ||
          snapshot.status == "failed") {
        _onNativeEvent(snapshot);
      } else {
        finishDownload(cancelled: false);
      }
    } else if (snapshot.completionTick > state.completionTick) {
      emit(
        state.copyWith(
          lastCompletedSurahId: snapshot.lastCompletedSurahId,
          completionTick: snapshot.completionTick,
        ),
      );
    }
  }

  void _onNativeEvent(AudioDownloadSnapshot snapshot) {
    if (isClosed) return;

    switch (snapshot.status) {
      case "downloading":
        activeSurahProgressNotifier.value = snapshot.activeSurahProgress.isNotEmpty
            ? Map<int, double>.unmodifiable(snapshot.activeSurahProgress)
            : (snapshot.surahNumber > 0
                  ? Map<int, double>.unmodifiable({
                      snapshot.surahNumber: snapshot.progress.clamp(0.0, 1.0),
                    })
                  : const {});
        activeSurahDoneAyahsNotifier.value =
            snapshot.activeSurahDoneAyahs.isNotEmpty
            ? Map<int, int>.unmodifiable(snapshot.activeSurahDoneAyahs)
            : (snapshot.surahNumber > 0 && !snapshot.isBulk
                  ? Map<int, int>.unmodifiable({
                      snapshot.surahNumber: snapshot.downloadedAyahs,
                    })
                  : const {});
        emit(
          state.copyWith(
            isDownloading: true,
            reciterKey: snapshot.reciterKey,
            reciterName: snapshot.reciterName,
            surahNumber: snapshot.surahNumber,
            surahName: snapshot.surahName,
            progress: snapshot.progress.clamp(0.0, 1.0),
            downloadedAyahs: snapshot.downloadedAyahs,
            totalAyahs: snapshot.totalAyahs,
            isBulkDownloading: snapshot.isBulk,
            bulkCompletedSurahs: snapshot.bulkCompletedSurahs,
            bulkTotalSurahs: snapshot.bulkTotalSurahs,
            lastCompletedSurahId: snapshot.lastCompletedSurahId,
            completionTick: snapshot.completionTick > state.completionTick
                ? snapshot.completionTick
                : state.completionTick,
            errorMessage: null,
            lastCancelled: false,
          ),
        );
        break;
      case "completed":
        activeSurahProgressNotifier.value = const {};
        activeSurahDoneAyahsNotifier.value = const {};
        emit(
          state.copyWith(
            isDownloading: false,
            surahNumber: 0,
            progress: 0.0,
            downloadedAyahs: 0,
            totalAyahs: 0,
            isBulkDownloading: false,
            bulkCompletedSurahs: snapshot.bulkCompletedSurahs,
            bulkTotalSurahs: snapshot.bulkTotalSurahs,
            lastCompletedSurahId: snapshot.lastCompletedSurahId,
            completionTick: snapshot.completionTick > state.completionTick
                ? snapshot.completionTick
                : state.completionTick + 1,
            errorMessage: null,
            lastCancelled: false,
          ),
        );
        break;
      case "cancelled":
        activeSurahProgressNotifier.value = const {};
        activeSurahDoneAyahsNotifier.value = const {};
        emit(
          state.copyWith(
            isDownloading: false,
            surahNumber: 0,
            progress: 0.0,
            downloadedAyahs: 0,
            totalAyahs: 0,
            isBulkDownloading: false,
            lastCompletedSurahId: snapshot.lastCompletedSurahId,
            completionTick: snapshot.completionTick > state.completionTick
                ? snapshot.completionTick
                : state.completionTick + 1,
            errorMessage: null,
            lastCancelled: true,
          ),
        );
        break;
      case "failed":
        activeSurahProgressNotifier.value = const {};
        activeSurahDoneAyahsNotifier.value = const {};
        emit(
          state.copyWith(
            isDownloading: false,
            surahNumber: 0,
            progress: 0.0,
            downloadedAyahs: 0,
            totalAyahs: 0,
            isBulkDownloading: false,
            lastCompletedSurahId: snapshot.lastCompletedSurahId,
            completionTick: snapshot.completionTick > state.completionTick
                ? snapshot.completionTick
                : state.completionTick + 1,
            errorMessage:
                snapshot.error ??
                "Download failed. Please check your internet connection.",
            lastCancelled: false,
          ),
        );
        break;
    }
  }

  void beginDownload({
    required String reciterKey,
    required String reciterName,
    required int surahNumber,
    required String surahName,
    required int totalAyahs,
    bool isBulk = false,
    int bulkCompletedSurahs = 0,
    int bulkTotalSurahs = 0,
  }) {
    if (isClosed) return;
    emit(
      state.copyWith(
        isDownloading: true,
        reciterKey: reciterKey,
        reciterName: reciterName,
        surahNumber: surahNumber,
        surahName: surahName,
        progress: 0.0,
        downloadedAyahs: 0,
        totalAyahs: totalAyahs,
        isBulkDownloading: isBulk,
        bulkCompletedSurahs: bulkCompletedSurahs,
        bulkTotalSurahs: bulkTotalSurahs,
        errorMessage: null,
        lastCancelled: false,
      ),
    );
  }

  void updateDownloadProgress({
    required double progress,
    int? downloadedAyahs,
  }) {
    if (isClosed) return;
    emit(
      state.copyWith(
        progress: progress.clamp(0.0, 1.0),
        downloadedAyahs: downloadedAyahs ?? state.downloadedAyahs,
      ),
    );
  }

  void markSurahFinished({
    required int surahId,
    int? bulkCompletedSurahs,
  }) {
    if (isClosed) return;
    emit(
      state.copyWith(
        lastCompletedSurahId: surahId,
        bulkCompletedSurahs: bulkCompletedSurahs ?? state.bulkCompletedSurahs,
        completionTick: state.completionTick + 1,
      ),
    );
  }

  void updateBulkParallelProgress({
    required String reciterKey,
    required String reciterName,
    required int bulkCompletedSurahs,
    required int bulkTotalSurahs,
    required Map<int, double> activeSurahProgress,
    Map<int, int> activeSurahDoneAyahs = const {},
    required int primarySurahNumber,
    required String primarySurahName,
    required double overallProgress,
  }) {
    if (isClosed) return;
    activeSurahProgressNotifier.value = Map<int, double>.unmodifiable(
      activeSurahProgress,
    );
    activeSurahDoneAyahsNotifier.value = Map<int, int>.unmodifiable(
      activeSurahDoneAyahs,
    );
    emit(
      state.copyWith(
        isDownloading: true,
        isBulkDownloading: true,
        reciterKey: reciterKey,
        reciterName: reciterName,
        surahNumber: primarySurahNumber,
        surahName: primarySurahName,
        progress: overallProgress.clamp(0.0, 1.0),
        downloadedAyahs: activeSurahDoneAyahs[primarySurahNumber] ?? 0,
        totalAyahs: 0,
        bulkCompletedSurahs: bulkCompletedSurahs,
        bulkTotalSurahs: bulkTotalSurahs,
        errorMessage: null,
        lastCancelled: false,
      ),
    );
  }

  void finishDownload({
    bool cancelled = false,
    String? errorMessage,
    bool preserveBulkCounts = false,
  }) {
    if (isClosed) return;
    activeSurahProgressNotifier.value = const {};
    activeSurahDoneAyahsNotifier.value = const {};
    emit(
      state.copyWith(
        isDownloading: false,
        surahNumber: 0,
        progress: 0.0,
        downloadedAyahs: 0,
        totalAyahs: 0,
        isBulkDownloading: false,
        bulkCompletedSurahs: preserveBulkCounts
            ? state.bulkCompletedSurahs
            : 0,
        bulkTotalSurahs: preserveBulkCounts ? state.bulkTotalSurahs : 0,
        completionTick: state.completionTick + 1,
        errorMessage: errorMessage,
        lastCancelled: cancelled,
      ),
    );
  }

  void updateDownloadingSurahNumber(int index) {
    if (isClosed) return;
    emit(state.copyWith(surahNumber: index));
  }

  void updateProgress(double progress) {
    if (isClosed) return;
    emit(state.copyWith(progress: progress));
  }

  void updateIsDownloading(bool isDownloading) {
    if (isClosed) return;
    emit(state.copyWith(isDownloading: isDownloading));
  }

  @override
  Future<void> close() {
    _bgSub?.cancel();
    activeSurahProgressNotifier.dispose();
    activeSurahDoneAyahsNotifier.dispose();
    return super.close();
  }
}
