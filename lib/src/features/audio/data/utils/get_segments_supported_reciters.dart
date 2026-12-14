import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/data/resources/recitations.dart";

List<ReciterInfoModel> getSegmentsSupportedReciters({
  AudioPlaybackMode? mode,
}) {
  final effectiveMode = mode ?? AudioPlaybackMode.ayahByAyah;
  List<ReciterInfoModel> recitations = recitationsInfoList
      .map((e) => ReciterInfoModel.fromMap(e))
      .where((element) => element.hasWordSegmentsForMode(effectiveMode))
      .map((e) => e.copyWith(supportWordSegmentation: true))
      .toList();
  return recitations;
}
