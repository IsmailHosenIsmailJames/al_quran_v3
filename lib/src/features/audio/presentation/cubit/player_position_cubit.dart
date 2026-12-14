import "package:al_quran_v3/src/features/audio/data/models/audio_player_position_model.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class PlayerPositionCubit extends Cubit<AudioPlayerPositionModel> {
  PlayerPositionCubit() : super(const AudioPlayerPositionModel());

  void changeCurrentPosition(
    Duration? position, {
    int? wordSegmentOffsetMs,
    bool? isPreambleActive,
    String? preambleLabel,
    bool clearPreamble = false,
  }) {
    emit(
      state.copyWith(
        currentDuration: position,
        wordSegmentOffsetMs: wordSegmentOffsetMs ?? state.wordSegmentOffsetMs,
        isPreambleActive:
            clearPreamble ? false : (isPreambleActive ?? state.isPreambleActive),
        preambleLabel:
            clearPreamble ? null : (preambleLabel ?? state.preambleLabel),
      ),
    );
  }

  void changeBufferPosition(Duration? position) {
    emit(state.copyWith(bufferDuration: position));
  }

  void changeTotalDuration(Duration? duration) {
    emit(state.copyWith(totalDuration: duration));
  }

  void changeWordOffsetAndPreamble({
    required int wordSegmentOffsetMs,
    bool isPreambleActive = false,
    String? preambleLabel,
  }) {
    emit(
      state.copyWith(
        wordSegmentOffsetMs: wordSegmentOffsetMs,
        isPreambleActive: isPreambleActive,
        preambleLabel: preambleLabel,
      ),
    );
  }

  void changeData(AudioPlayerPositionModel audioPositionData) {
    emit(audioPositionData);
  }
}
