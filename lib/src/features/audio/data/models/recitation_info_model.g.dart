// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recitation_info_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReciterInfoModel _$ReciterInfoModelFromJson(Map<String, dynamic> json) =>
    _ReciterInfoModel(
      link: json['link'] as String,
      name: json['name'] as String,
      supportWordSegmentation: json['supportWordSegmentation'] as bool?,
      source: json['source'] as String?,
      style: json['style'] as String?,
      img: json['img'] as String?,
      bio: json['bio'] as String?,
      segmentsUrl: json['segments_url'] as String?,
      continuousSlug: json['continuous_slug'] as String?,
      continuousAudioUrl: json['continuous_audio_url'] as String?,
      surahSegmentsUrl: json['surah_segments_url'] as String?,
      surahsMetaUrl: json['surahs_meta_url'] as String?,
      isDownloading: json['isDownloading'] as bool? ?? false,
    );

Map<String, dynamic> _$ReciterInfoModelToJson(_ReciterInfoModel instance) =>
    <String, dynamic>{
      'link': instance.link,
      'name': instance.name,
      'supportWordSegmentation': instance.supportWordSegmentation,
      'source': instance.source,
      'style': instance.style,
      'img': instance.img,
      'bio': instance.bio,
      'segments_url': instance.segmentsUrl,
      'continuous_slug': instance.continuousSlug,
      'continuous_audio_url': instance.continuousAudioUrl,
      'surah_segments_url': instance.surahSegmentsUrl,
      'surahs_meta_url': instance.surahsMetaUrl,
      'isDownloading': instance.isDownloading,
    };
