import 'package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'recitation_info_model.freezed.dart';
part 'recitation_info_model.g.dart';

@freezed
abstract class ReciterInfoModel with _$ReciterInfoModel {
  @JsonSerializable(explicitToJson: true)
  const factory ReciterInfoModel({
    required String link,
    required String name,
    bool? supportWordSegmentation,
    String? source,
    String? style,
    String? img,
    String? bio,
    @JsonKey(name: 'segments_url') String? segmentsUrl,
    @JsonKey(name: 'continuous_slug') String? continuousSlug,
    @JsonKey(name: 'continuous_audio_url') String? continuousAudioUrl,
    @JsonKey(name: 'surah_segments_url') String? surahSegmentsUrl,
    @JsonKey(name: 'surahs_meta_url') String? surahsMetaUrl,
    @Default(false) bool isDownloading,
  }) = _ReciterInfoModel;

  factory ReciterInfoModel.fromJson(Map<String, dynamic> json) =>
      _$ReciterInfoModelFromJson(json);

  factory ReciterInfoModel.fromMap(Map<String, dynamic> json) =>
      ReciterInfoModel.fromJson(json);

  const ReciterInfoModel._();

  bool get hasWordSegments => segmentsUrl != null && segmentsUrl!.isNotEmpty;

  bool get supportsContinuous =>
      continuousSlug != null &&
      continuousSlug!.isNotEmpty &&
      continuousAudioUrl != null &&
      continuousAudioUrl!.isNotEmpty &&
      surahSegmentsUrl != null &&
      surahSegmentsUrl!.isNotEmpty;

  bool hasWordSegmentsForMode(AudioPlaybackMode mode) {
    if (mode == AudioPlaybackMode.continuous && supportsContinuous) {
      return surahSegmentsUrl != null && surahSegmentsUrl!.isNotEmpty;
    }
    return hasWordSegments;
  }

  String? activeSegmentsUrl(AudioPlaybackMode mode) {
    if (mode == AudioPlaybackMode.continuous && supportsContinuous) {
      return surahSegmentsUrl;
    }
    return segmentsUrl;
  }

  String get normalizedLink => link.replaceAll(RegExp(r'/+$'), '');

  String get normalizedContinuousAudioLink =>
      (continuousAudioUrl ?? '').replaceAll(RegExp(r'/+$'), '');

  Map<String, dynamic> toMap() => toJson();
}
