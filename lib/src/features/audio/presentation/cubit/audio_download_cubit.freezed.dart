// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audio_download_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AudioDownloadState {

 int get surahNumber; double get progress; bool get isDownloading; String get reciterKey; String get reciterName; String get surahName; int get downloadedAyahs; int get totalAyahs; bool get isBulkDownloading; int get bulkCompletedSurahs; int get bulkTotalSurahs; int get lastCompletedSurahId; int get completionTick; String? get errorMessage; bool get lastCancelled;
/// Create a copy of AudioDownloadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AudioDownloadStateCopyWith<AudioDownloadState> get copyWith => _$AudioDownloadStateCopyWithImpl<AudioDownloadState>(this as AudioDownloadState, _$identity);

  /// Serializes this AudioDownloadState to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AudioDownloadState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AudioDownloadState&&(identical(other.surahNumber, _this.surahNumber) || other.surahNumber == _this.surahNumber)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&(identical(other.isDownloading, _this.isDownloading) || other.isDownloading == _this.isDownloading)&&(identical(other.reciterKey, _this.reciterKey) || other.reciterKey == _this.reciterKey)&&(identical(other.reciterName, _this.reciterName) || other.reciterName == _this.reciterName)&&(identical(other.surahName, _this.surahName) || other.surahName == _this.surahName)&&(identical(other.downloadedAyahs, _this.downloadedAyahs) || other.downloadedAyahs == _this.downloadedAyahs)&&(identical(other.totalAyahs, _this.totalAyahs) || other.totalAyahs == _this.totalAyahs)&&(identical(other.isBulkDownloading, _this.isBulkDownloading) || other.isBulkDownloading == _this.isBulkDownloading)&&(identical(other.bulkCompletedSurahs, _this.bulkCompletedSurahs) || other.bulkCompletedSurahs == _this.bulkCompletedSurahs)&&(identical(other.bulkTotalSurahs, _this.bulkTotalSurahs) || other.bulkTotalSurahs == _this.bulkTotalSurahs)&&(identical(other.lastCompletedSurahId, _this.lastCompletedSurahId) || other.lastCompletedSurahId == _this.lastCompletedSurahId)&&(identical(other.completionTick, _this.completionTick) || other.completionTick == _this.completionTick)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage)&&(identical(other.lastCancelled, _this.lastCancelled) || other.lastCancelled == _this.lastCancelled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AudioDownloadState;
  return Object.hash(runtimeType,_this.surahNumber,_this.progress,_this.isDownloading,_this.reciterKey,_this.reciterName,_this.surahName,_this.downloadedAyahs,_this.totalAyahs,_this.isBulkDownloading,_this.bulkCompletedSurahs,_this.bulkTotalSurahs,_this.lastCompletedSurahId,_this.completionTick,_this.errorMessage,_this.lastCancelled);
}

@override
String toString() {
  final _this = this as AudioDownloadState;
  return 'AudioDownloadState(surahNumber: ${_this.surahNumber}, progress: ${_this.progress}, isDownloading: ${_this.isDownloading}, reciterKey: ${_this.reciterKey}, reciterName: ${_this.reciterName}, surahName: ${_this.surahName}, downloadedAyahs: ${_this.downloadedAyahs}, totalAyahs: ${_this.totalAyahs}, isBulkDownloading: ${_this.isBulkDownloading}, bulkCompletedSurahs: ${_this.bulkCompletedSurahs}, bulkTotalSurahs: ${_this.bulkTotalSurahs}, lastCompletedSurahId: ${_this.lastCompletedSurahId}, completionTick: ${_this.completionTick}, errorMessage: ${_this.errorMessage}, lastCancelled: ${_this.lastCancelled})';
}


}

/// @nodoc
abstract mixin class $AudioDownloadStateCopyWith<$Res>  {
  factory $AudioDownloadStateCopyWith(AudioDownloadState value, $Res Function(AudioDownloadState) _then) = _$AudioDownloadStateCopyWithImpl;
@useResult
$Res call({
 int surahNumber, double progress, bool isDownloading, String reciterKey, String reciterName, String surahName, int downloadedAyahs, int totalAyahs, bool isBulkDownloading, int bulkCompletedSurahs, int bulkTotalSurahs, int lastCompletedSurahId, int completionTick, String? errorMessage, bool lastCancelled
});




}
/// @nodoc
class _$AudioDownloadStateCopyWithImpl<$Res>
    implements $AudioDownloadStateCopyWith<$Res> {
  _$AudioDownloadStateCopyWithImpl(this._self, this._then);

  final AudioDownloadState _self;
  final $Res Function(AudioDownloadState) _then;

/// Create a copy of AudioDownloadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? surahNumber = null,Object? progress = null,Object? isDownloading = null,Object? reciterKey = null,Object? reciterName = null,Object? surahName = null,Object? downloadedAyahs = null,Object? totalAyahs = null,Object? isBulkDownloading = null,Object? bulkCompletedSurahs = null,Object? bulkTotalSurahs = null,Object? lastCompletedSurahId = null,Object? completionTick = null,Object? errorMessage = freezed,Object? lastCancelled = null,}) {
  return _then(AudioDownloadState(
surahNumber: null == surahNumber ? _self.surahNumber : surahNumber // ignore: cast_nullable_to_non_nullable
as int,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,isDownloading: null == isDownloading ? _self.isDownloading : isDownloading // ignore: cast_nullable_to_non_nullable
as bool,reciterKey: null == reciterKey ? _self.reciterKey : reciterKey // ignore: cast_nullable_to_non_nullable
as String,reciterName: null == reciterName ? _self.reciterName : reciterName // ignore: cast_nullable_to_non_nullable
as String,surahName: null == surahName ? _self.surahName : surahName // ignore: cast_nullable_to_non_nullable
as String,downloadedAyahs: null == downloadedAyahs ? _self.downloadedAyahs : downloadedAyahs // ignore: cast_nullable_to_non_nullable
as int,totalAyahs: null == totalAyahs ? _self.totalAyahs : totalAyahs // ignore: cast_nullable_to_non_nullable
as int,isBulkDownloading: null == isBulkDownloading ? _self.isBulkDownloading : isBulkDownloading // ignore: cast_nullable_to_non_nullable
as bool,bulkCompletedSurahs: null == bulkCompletedSurahs ? _self.bulkCompletedSurahs : bulkCompletedSurahs // ignore: cast_nullable_to_non_nullable
as int,bulkTotalSurahs: null == bulkTotalSurahs ? _self.bulkTotalSurahs : bulkTotalSurahs // ignore: cast_nullable_to_non_nullable
as int,lastCompletedSurahId: null == lastCompletedSurahId ? _self.lastCompletedSurahId : lastCompletedSurahId // ignore: cast_nullable_to_non_nullable
as int,completionTick: null == completionTick ? _self.completionTick : completionTick // ignore: cast_nullable_to_non_nullable
as int,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,lastCancelled: null == lastCancelled ? _self.lastCancelled : lastCancelled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AudioDownloadState].
extension AudioDownloadStatePatterns on AudioDownloadState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AudioDownloadState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AudioDownloadState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AudioDownloadState value)  $default,){
final _that = this;
switch (_that) {
case _AudioDownloadState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AudioDownloadState value)?  $default,){
final _that = this;
switch (_that) {
case _AudioDownloadState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int surahNumber,  double progress,  bool isDownloading,  String reciterKey,  String reciterName,  String surahName,  int downloadedAyahs,  int totalAyahs,  bool isBulkDownloading,  int bulkCompletedSurahs,  int bulkTotalSurahs,  int lastCompletedSurahId,  int completionTick,  String? errorMessage,  bool lastCancelled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AudioDownloadState() when $default != null:
return $default(_that.surahNumber,_that.progress,_that.isDownloading,_that.reciterKey,_that.reciterName,_that.surahName,_that.downloadedAyahs,_that.totalAyahs,_that.isBulkDownloading,_that.bulkCompletedSurahs,_that.bulkTotalSurahs,_that.lastCompletedSurahId,_that.completionTick,_that.errorMessage,_that.lastCancelled);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int surahNumber,  double progress,  bool isDownloading,  String reciterKey,  String reciterName,  String surahName,  int downloadedAyahs,  int totalAyahs,  bool isBulkDownloading,  int bulkCompletedSurahs,  int bulkTotalSurahs,  int lastCompletedSurahId,  int completionTick,  String? errorMessage,  bool lastCancelled)  $default,) {final _that = this;
switch (_that) {
case _AudioDownloadState():
return $default(_that.surahNumber,_that.progress,_that.isDownloading,_that.reciterKey,_that.reciterName,_that.surahName,_that.downloadedAyahs,_that.totalAyahs,_that.isBulkDownloading,_that.bulkCompletedSurahs,_that.bulkTotalSurahs,_that.lastCompletedSurahId,_that.completionTick,_that.errorMessage,_that.lastCancelled);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int surahNumber,  double progress,  bool isDownloading,  String reciterKey,  String reciterName,  String surahName,  int downloadedAyahs,  int totalAyahs,  bool isBulkDownloading,  int bulkCompletedSurahs,  int bulkTotalSurahs,  int lastCompletedSurahId,  int completionTick,  String? errorMessage,  bool lastCancelled)?  $default,) {final _that = this;
switch (_that) {
case _AudioDownloadState() when $default != null:
return $default(_that.surahNumber,_that.progress,_that.isDownloading,_that.reciterKey,_that.reciterName,_that.surahName,_that.downloadedAyahs,_that.totalAyahs,_that.isBulkDownloading,_that.bulkCompletedSurahs,_that.bulkTotalSurahs,_that.lastCompletedSurahId,_that.completionTick,_that.errorMessage,_that.lastCancelled);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _AudioDownloadState implements AudioDownloadState {
  const _AudioDownloadState({this.surahNumber = 0, this.progress = 0.0, this.isDownloading = false, this.reciterKey = "", this.reciterName = "", this.surahName = "", this.downloadedAyahs = 0, this.totalAyahs = 0, this.isBulkDownloading = false, this.bulkCompletedSurahs = 0, this.bulkTotalSurahs = 0, this.lastCompletedSurahId = 0, this.completionTick = 0, this.errorMessage, this.lastCancelled = false});
  factory _AudioDownloadState.fromJson(Map<String, dynamic> json) => _$AudioDownloadStateFromJson(json);

@override@JsonKey() final  int surahNumber;
@override@JsonKey() final  double progress;
@override@JsonKey() final  bool isDownloading;
@override@JsonKey() final  String reciterKey;
@override@JsonKey() final  String reciterName;
@override@JsonKey() final  String surahName;
@override@JsonKey() final  int downloadedAyahs;
@override@JsonKey() final  int totalAyahs;
@override@JsonKey() final  bool isBulkDownloading;
@override@JsonKey() final  int bulkCompletedSurahs;
@override@JsonKey() final  int bulkTotalSurahs;
@override@JsonKey() final  int lastCompletedSurahId;
@override@JsonKey() final  int completionTick;
@override final  String? errorMessage;
@override@JsonKey() final  bool lastCancelled;

/// Create a copy of AudioDownloadState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AudioDownloadStateCopyWith<_AudioDownloadState> get copyWith => __$AudioDownloadStateCopyWithImpl<_AudioDownloadState>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AudioDownloadStateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AudioDownloadState&&(identical(other.surahNumber, surahNumber) || other.surahNumber == surahNumber)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.isDownloading, isDownloading) || other.isDownloading == isDownloading)&&(identical(other.reciterKey, reciterKey) || other.reciterKey == reciterKey)&&(identical(other.reciterName, reciterName) || other.reciterName == reciterName)&&(identical(other.surahName, surahName) || other.surahName == surahName)&&(identical(other.downloadedAyahs, downloadedAyahs) || other.downloadedAyahs == downloadedAyahs)&&(identical(other.totalAyahs, totalAyahs) || other.totalAyahs == totalAyahs)&&(identical(other.isBulkDownloading, isBulkDownloading) || other.isBulkDownloading == isBulkDownloading)&&(identical(other.bulkCompletedSurahs, bulkCompletedSurahs) || other.bulkCompletedSurahs == bulkCompletedSurahs)&&(identical(other.bulkTotalSurahs, bulkTotalSurahs) || other.bulkTotalSurahs == bulkTotalSurahs)&&(identical(other.lastCompletedSurahId, lastCompletedSurahId) || other.lastCompletedSurahId == lastCompletedSurahId)&&(identical(other.completionTick, completionTick) || other.completionTick == completionTick)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.lastCancelled, lastCancelled) || other.lastCancelled == lastCancelled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,surahNumber,progress,isDownloading,reciterKey,reciterName,surahName,downloadedAyahs,totalAyahs,isBulkDownloading,bulkCompletedSurahs,bulkTotalSurahs,lastCompletedSurahId,completionTick,errorMessage,lastCancelled);
}

@override
String toString() {
    return 'AudioDownloadState(surahNumber: $surahNumber, progress: $progress, isDownloading: $isDownloading, reciterKey: $reciterKey, reciterName: $reciterName, surahName: $surahName, downloadedAyahs: $downloadedAyahs, totalAyahs: $totalAyahs, isBulkDownloading: $isBulkDownloading, bulkCompletedSurahs: $bulkCompletedSurahs, bulkTotalSurahs: $bulkTotalSurahs, lastCompletedSurahId: $lastCompletedSurahId, completionTick: $completionTick, errorMessage: $errorMessage, lastCancelled: $lastCancelled)';
}


}

/// @nodoc
abstract mixin class _$AudioDownloadStateCopyWith<$Res> implements $AudioDownloadStateCopyWith<$Res> {
  factory _$AudioDownloadStateCopyWith(_AudioDownloadState value, $Res Function(_AudioDownloadState) _then) = __$AudioDownloadStateCopyWithImpl;
@override @useResult
$Res call({
 int surahNumber, double progress, bool isDownloading, String reciterKey, String reciterName, String surahName, int downloadedAyahs, int totalAyahs, bool isBulkDownloading, int bulkCompletedSurahs, int bulkTotalSurahs, int lastCompletedSurahId, int completionTick, String? errorMessage, bool lastCancelled
});




}
/// @nodoc
class __$AudioDownloadStateCopyWithImpl<$Res>
    implements _$AudioDownloadStateCopyWith<$Res> {
  __$AudioDownloadStateCopyWithImpl(this._self, this._then);

  final _AudioDownloadState _self;
  final $Res Function(_AudioDownloadState) _then;

/// Create a copy of AudioDownloadState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? surahNumber = null,Object? progress = null,Object? isDownloading = null,Object? reciterKey = null,Object? reciterName = null,Object? surahName = null,Object? downloadedAyahs = null,Object? totalAyahs = null,Object? isBulkDownloading = null,Object? bulkCompletedSurahs = null,Object? bulkTotalSurahs = null,Object? lastCompletedSurahId = null,Object? completionTick = null,Object? errorMessage = freezed,Object? lastCancelled = null,}) {
  return _then(_AudioDownloadState(
surahNumber: null == surahNumber ? _self.surahNumber : surahNumber // ignore: cast_nullable_to_non_nullable
as int,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,isDownloading: null == isDownloading ? _self.isDownloading : isDownloading // ignore: cast_nullable_to_non_nullable
as bool,reciterKey: null == reciterKey ? _self.reciterKey : reciterKey // ignore: cast_nullable_to_non_nullable
as String,reciterName: null == reciterName ? _self.reciterName : reciterName // ignore: cast_nullable_to_non_nullable
as String,surahName: null == surahName ? _self.surahName : surahName // ignore: cast_nullable_to_non_nullable
as String,downloadedAyahs: null == downloadedAyahs ? _self.downloadedAyahs : downloadedAyahs // ignore: cast_nullable_to_non_nullable
as int,totalAyahs: null == totalAyahs ? _self.totalAyahs : totalAyahs // ignore: cast_nullable_to_non_nullable
as int,isBulkDownloading: null == isBulkDownloading ? _self.isBulkDownloading : isBulkDownloading // ignore: cast_nullable_to_non_nullable
as bool,bulkCompletedSurahs: null == bulkCompletedSurahs ? _self.bulkCompletedSurahs : bulkCompletedSurahs // ignore: cast_nullable_to_non_nullable
as int,bulkTotalSurahs: null == bulkTotalSurahs ? _self.bulkTotalSurahs : bulkTotalSurahs // ignore: cast_nullable_to_non_nullable
as int,lastCompletedSurahId: null == lastCompletedSurahId ? _self.lastCompletedSurahId : lastCompletedSurahId // ignore: cast_nullable_to_non_nullable
as int,completionTick: null == completionTick ? _self.completionTick : completionTick // ignore: cast_nullable_to_non_nullable
as int,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,lastCancelled: null == lastCancelled ? _self.lastCancelled : lastCancelled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
