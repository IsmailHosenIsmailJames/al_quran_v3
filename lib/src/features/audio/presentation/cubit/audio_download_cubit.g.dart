// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_download_cubit.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AudioDownloadState _$AudioDownloadStateFromJson(Map<String, dynamic> json) =>
    _AudioDownloadState(
      surahNumber: (json['surahNumber'] as num?)?.toInt() ?? 0,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      isDownloading: json['isDownloading'] as bool? ?? false,
      reciterKey: json['reciterKey'] as String? ?? "",
      reciterName: json['reciterName'] as String? ?? "",
      surahName: json['surahName'] as String? ?? "",
      downloadedAyahs: (json['downloadedAyahs'] as num?)?.toInt() ?? 0,
      totalAyahs: (json['totalAyahs'] as num?)?.toInt() ?? 0,
      isBulkDownloading: json['isBulkDownloading'] as bool? ?? false,
      bulkCompletedSurahs: (json['bulkCompletedSurahs'] as num?)?.toInt() ?? 0,
      bulkTotalSurahs: (json['bulkTotalSurahs'] as num?)?.toInt() ?? 0,
      lastCompletedSurahId:
          (json['lastCompletedSurahId'] as num?)?.toInt() ?? 0,
      completionTick: (json['completionTick'] as num?)?.toInt() ?? 0,
      errorMessage: json['errorMessage'] as String?,
      lastCancelled: json['lastCancelled'] as bool? ?? false,
    );

Map<String, dynamic> _$AudioDownloadStateToJson(_AudioDownloadState instance) =>
    <String, dynamic>{
      'surahNumber': instance.surahNumber,
      'progress': instance.progress,
      'isDownloading': instance.isDownloading,
      'reciterKey': instance.reciterKey,
      'reciterName': instance.reciterName,
      'surahName': instance.surahName,
      'downloadedAyahs': instance.downloadedAyahs,
      'totalAyahs': instance.totalAyahs,
      'isBulkDownloading': instance.isBulkDownloading,
      'bulkCompletedSurahs': instance.bulkCompletedSurahs,
      'bulkTotalSurahs': instance.bulkTotalSurahs,
      'lastCompletedSurahId': instance.lastCompletedSurahId,
      'completionTick': instance.completionTick,
      'errorMessage': instance.errorMessage,
      'lastCancelled': instance.lastCancelled,
    };
