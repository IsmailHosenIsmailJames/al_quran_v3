// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recitation_info_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReciterInfoModel {

 String get link; String get name; bool? get supportWordSegmentation; String? get source; String? get style; String? get img; String? get bio;@JsonKey(name: 'segments_url') String? get segmentsUrl;@JsonKey(name: 'continuous_slug') String? get continuousSlug;@JsonKey(name: 'continuous_audio_url') String? get continuousAudioUrl;@JsonKey(name: 'surah_segments_url') String? get surahSegmentsUrl;@JsonKey(name: 'surahs_meta_url') String? get surahsMetaUrl; bool get isDownloading;
/// Create a copy of ReciterInfoModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReciterInfoModelCopyWith<ReciterInfoModel> get copyWith => _$ReciterInfoModelCopyWithImpl<ReciterInfoModel>(this as ReciterInfoModel, _$identity);

  /// Serializes this ReciterInfoModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReciterInfoModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReciterInfoModel&&(identical(other.link, _this.link) || other.link == _this.link)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.supportWordSegmentation, _this.supportWordSegmentation) || other.supportWordSegmentation == _this.supportWordSegmentation)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.style, _this.style) || other.style == _this.style)&&(identical(other.img, _this.img) || other.img == _this.img)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.segmentsUrl, _this.segmentsUrl) || other.segmentsUrl == _this.segmentsUrl)&&(identical(other.continuousSlug, _this.continuousSlug) || other.continuousSlug == _this.continuousSlug)&&(identical(other.continuousAudioUrl, _this.continuousAudioUrl) || other.continuousAudioUrl == _this.continuousAudioUrl)&&(identical(other.surahSegmentsUrl, _this.surahSegmentsUrl) || other.surahSegmentsUrl == _this.surahSegmentsUrl)&&(identical(other.surahsMetaUrl, _this.surahsMetaUrl) || other.surahsMetaUrl == _this.surahsMetaUrl)&&(identical(other.isDownloading, _this.isDownloading) || other.isDownloading == _this.isDownloading));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReciterInfoModel;
  return Object.hash(runtimeType,_this.link,_this.name,_this.supportWordSegmentation,_this.source,_this.style,_this.img,_this.bio,_this.segmentsUrl,_this.continuousSlug,_this.continuousAudioUrl,_this.surahSegmentsUrl,_this.surahsMetaUrl,_this.isDownloading);
}

@override
String toString() {
  final _this = this as ReciterInfoModel;
  return 'ReciterInfoModel(link: ${_this.link}, name: ${_this.name}, supportWordSegmentation: ${_this.supportWordSegmentation}, source: ${_this.source}, style: ${_this.style}, img: ${_this.img}, bio: ${_this.bio}, segmentsUrl: ${_this.segmentsUrl}, continuousSlug: ${_this.continuousSlug}, continuousAudioUrl: ${_this.continuousAudioUrl}, surahSegmentsUrl: ${_this.surahSegmentsUrl}, surahsMetaUrl: ${_this.surahsMetaUrl}, isDownloading: ${_this.isDownloading})';
}


}

/// @nodoc
abstract mixin class $ReciterInfoModelCopyWith<$Res>  {
  factory $ReciterInfoModelCopyWith(ReciterInfoModel value, $Res Function(ReciterInfoModel) _then) = _$ReciterInfoModelCopyWithImpl;
@useResult
$Res call({
 String link, String name, bool? supportWordSegmentation, String? source, String? style, String? img, String? bio,@JsonKey(name: 'segments_url') String? segmentsUrl,@JsonKey(name: 'continuous_slug') String? continuousSlug,@JsonKey(name: 'continuous_audio_url') String? continuousAudioUrl,@JsonKey(name: 'surah_segments_url') String? surahSegmentsUrl,@JsonKey(name: 'surahs_meta_url') String? surahsMetaUrl, bool isDownloading
});




}
/// @nodoc
class _$ReciterInfoModelCopyWithImpl<$Res>
    implements $ReciterInfoModelCopyWith<$Res> {
  _$ReciterInfoModelCopyWithImpl(this._self, this._then);

  final ReciterInfoModel _self;
  final $Res Function(ReciterInfoModel) _then;

/// Create a copy of ReciterInfoModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? link = null,Object? name = null,Object? supportWordSegmentation = freezed,Object? source = freezed,Object? style = freezed,Object? img = freezed,Object? bio = freezed,Object? segmentsUrl = freezed,Object? continuousSlug = freezed,Object? continuousAudioUrl = freezed,Object? surahSegmentsUrl = freezed,Object? surahsMetaUrl = freezed,Object? isDownloading = null,}) {
  return _then(ReciterInfoModel(
link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,supportWordSegmentation: freezed == supportWordSegmentation ? _self.supportWordSegmentation : supportWordSegmentation // ignore: cast_nullable_to_non_nullable
as bool?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as String?,img: freezed == img ? _self.img : img // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,segmentsUrl: freezed == segmentsUrl ? _self.segmentsUrl : segmentsUrl // ignore: cast_nullable_to_non_nullable
as String?,continuousSlug: freezed == continuousSlug ? _self.continuousSlug : continuousSlug // ignore: cast_nullable_to_non_nullable
as String?,continuousAudioUrl: freezed == continuousAudioUrl ? _self.continuousAudioUrl : continuousAudioUrl // ignore: cast_nullable_to_non_nullable
as String?,surahSegmentsUrl: freezed == surahSegmentsUrl ? _self.surahSegmentsUrl : surahSegmentsUrl // ignore: cast_nullable_to_non_nullable
as String?,surahsMetaUrl: freezed == surahsMetaUrl ? _self.surahsMetaUrl : surahsMetaUrl // ignore: cast_nullable_to_non_nullable
as String?,isDownloading: null == isDownloading ? _self.isDownloading : isDownloading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReciterInfoModel].
extension ReciterInfoModelPatterns on ReciterInfoModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReciterInfoModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReciterInfoModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReciterInfoModel value)  $default,){
final _that = this;
switch (_that) {
case _ReciterInfoModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReciterInfoModel value)?  $default,){
final _that = this;
switch (_that) {
case _ReciterInfoModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String link,  String name,  bool? supportWordSegmentation,  String? source,  String? style,  String? img,  String? bio, @JsonKey(name: 'segments_url')  String? segmentsUrl, @JsonKey(name: 'continuous_slug')  String? continuousSlug, @JsonKey(name: 'continuous_audio_url')  String? continuousAudioUrl, @JsonKey(name: 'surah_segments_url')  String? surahSegmentsUrl, @JsonKey(name: 'surahs_meta_url')  String? surahsMetaUrl,  bool isDownloading)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReciterInfoModel() when $default != null:
return $default(_that.link,_that.name,_that.supportWordSegmentation,_that.source,_that.style,_that.img,_that.bio,_that.segmentsUrl,_that.continuousSlug,_that.continuousAudioUrl,_that.surahSegmentsUrl,_that.surahsMetaUrl,_that.isDownloading);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String link,  String name,  bool? supportWordSegmentation,  String? source,  String? style,  String? img,  String? bio, @JsonKey(name: 'segments_url')  String? segmentsUrl, @JsonKey(name: 'continuous_slug')  String? continuousSlug, @JsonKey(name: 'continuous_audio_url')  String? continuousAudioUrl, @JsonKey(name: 'surah_segments_url')  String? surahSegmentsUrl, @JsonKey(name: 'surahs_meta_url')  String? surahsMetaUrl,  bool isDownloading)  $default,) {final _that = this;
switch (_that) {
case _ReciterInfoModel():
return $default(_that.link,_that.name,_that.supportWordSegmentation,_that.source,_that.style,_that.img,_that.bio,_that.segmentsUrl,_that.continuousSlug,_that.continuousAudioUrl,_that.surahSegmentsUrl,_that.surahsMetaUrl,_that.isDownloading);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String link,  String name,  bool? supportWordSegmentation,  String? source,  String? style,  String? img,  String? bio, @JsonKey(name: 'segments_url')  String? segmentsUrl, @JsonKey(name: 'continuous_slug')  String? continuousSlug, @JsonKey(name: 'continuous_audio_url')  String? continuousAudioUrl, @JsonKey(name: 'surah_segments_url')  String? surahSegmentsUrl, @JsonKey(name: 'surahs_meta_url')  String? surahsMetaUrl,  bool isDownloading)?  $default,) {final _that = this;
switch (_that) {
case _ReciterInfoModel() when $default != null:
return $default(_that.link,_that.name,_that.supportWordSegmentation,_that.source,_that.style,_that.img,_that.bio,_that.segmentsUrl,_that.continuousSlug,_that.continuousAudioUrl,_that.surahSegmentsUrl,_that.surahsMetaUrl,_that.isDownloading);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ReciterInfoModel extends ReciterInfoModel {
  const _ReciterInfoModel({required this.link, required this.name, this.supportWordSegmentation, this.source, this.style, this.img, this.bio, @JsonKey(name: 'segments_url') this.segmentsUrl, @JsonKey(name: 'continuous_slug') this.continuousSlug, @JsonKey(name: 'continuous_audio_url') this.continuousAudioUrl, @JsonKey(name: 'surah_segments_url') this.surahSegmentsUrl, @JsonKey(name: 'surahs_meta_url') this.surahsMetaUrl, this.isDownloading = false}): super._();
  factory _ReciterInfoModel.fromJson(Map<String, dynamic> json) => _$ReciterInfoModelFromJson(json);

@override final  String link;
@override final  String name;
@override final  bool? supportWordSegmentation;
@override final  String? source;
@override final  String? style;
@override final  String? img;
@override final  String? bio;
@override@JsonKey(name: 'segments_url') final  String? segmentsUrl;
@override@JsonKey(name: 'continuous_slug') final  String? continuousSlug;
@override@JsonKey(name: 'continuous_audio_url') final  String? continuousAudioUrl;
@override@JsonKey(name: 'surah_segments_url') final  String? surahSegmentsUrl;
@override@JsonKey(name: 'surahs_meta_url') final  String? surahsMetaUrl;
@override@JsonKey() final  bool isDownloading;

/// Create a copy of ReciterInfoModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReciterInfoModelCopyWith<_ReciterInfoModel> get copyWith => __$ReciterInfoModelCopyWithImpl<_ReciterInfoModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReciterInfoModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReciterInfoModel&&(identical(other.link, link) || other.link == link)&&(identical(other.name, name) || other.name == name)&&(identical(other.supportWordSegmentation, supportWordSegmentation) || other.supportWordSegmentation == supportWordSegmentation)&&(identical(other.source, source) || other.source == source)&&(identical(other.style, style) || other.style == style)&&(identical(other.img, img) || other.img == img)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.segmentsUrl, segmentsUrl) || other.segmentsUrl == segmentsUrl)&&(identical(other.continuousSlug, continuousSlug) || other.continuousSlug == continuousSlug)&&(identical(other.continuousAudioUrl, continuousAudioUrl) || other.continuousAudioUrl == continuousAudioUrl)&&(identical(other.surahSegmentsUrl, surahSegmentsUrl) || other.surahSegmentsUrl == surahSegmentsUrl)&&(identical(other.surahsMetaUrl, surahsMetaUrl) || other.surahsMetaUrl == surahsMetaUrl)&&(identical(other.isDownloading, isDownloading) || other.isDownloading == isDownloading));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,link,name,supportWordSegmentation,source,style,img,bio,segmentsUrl,continuousSlug,continuousAudioUrl,surahSegmentsUrl,surahsMetaUrl,isDownloading);
}

@override
String toString() {
    return 'ReciterInfoModel(link: $link, name: $name, supportWordSegmentation: $supportWordSegmentation, source: $source, style: $style, img: $img, bio: $bio, segmentsUrl: $segmentsUrl, continuousSlug: $continuousSlug, continuousAudioUrl: $continuousAudioUrl, surahSegmentsUrl: $surahSegmentsUrl, surahsMetaUrl: $surahsMetaUrl, isDownloading: $isDownloading)';
}


}

/// @nodoc
abstract mixin class _$ReciterInfoModelCopyWith<$Res> implements $ReciterInfoModelCopyWith<$Res> {
  factory _$ReciterInfoModelCopyWith(_ReciterInfoModel value, $Res Function(_ReciterInfoModel) _then) = __$ReciterInfoModelCopyWithImpl;
@override @useResult
$Res call({
 String link, String name, bool? supportWordSegmentation, String? source, String? style, String? img, String? bio,@JsonKey(name: 'segments_url') String? segmentsUrl,@JsonKey(name: 'continuous_slug') String? continuousSlug,@JsonKey(name: 'continuous_audio_url') String? continuousAudioUrl,@JsonKey(name: 'surah_segments_url') String? surahSegmentsUrl,@JsonKey(name: 'surahs_meta_url') String? surahsMetaUrl, bool isDownloading
});




}
/// @nodoc
class __$ReciterInfoModelCopyWithImpl<$Res>
    implements _$ReciterInfoModelCopyWith<$Res> {
  __$ReciterInfoModelCopyWithImpl(this._self, this._then);

  final _ReciterInfoModel _self;
  final $Res Function(_ReciterInfoModel) _then;

/// Create a copy of ReciterInfoModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? link = null,Object? name = null,Object? supportWordSegmentation = freezed,Object? source = freezed,Object? style = freezed,Object? img = freezed,Object? bio = freezed,Object? segmentsUrl = freezed,Object? continuousSlug = freezed,Object? continuousAudioUrl = freezed,Object? surahSegmentsUrl = freezed,Object? surahsMetaUrl = freezed,Object? isDownloading = null,}) {
  return _then(_ReciterInfoModel(
link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,supportWordSegmentation: freezed == supportWordSegmentation ? _self.supportWordSegmentation : supportWordSegmentation // ignore: cast_nullable_to_non_nullable
as bool?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as String?,img: freezed == img ? _self.img : img // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,segmentsUrl: freezed == segmentsUrl ? _self.segmentsUrl : segmentsUrl // ignore: cast_nullable_to_non_nullable
as String?,continuousSlug: freezed == continuousSlug ? _self.continuousSlug : continuousSlug // ignore: cast_nullable_to_non_nullable
as String?,continuousAudioUrl: freezed == continuousAudioUrl ? _self.continuousAudioUrl : continuousAudioUrl // ignore: cast_nullable_to_non_nullable
as String?,surahSegmentsUrl: freezed == surahSegmentsUrl ? _self.surahSegmentsUrl : surahSegmentsUrl // ignore: cast_nullable_to_non_nullable
as String?,surahsMetaUrl: freezed == surahsMetaUrl ? _self.surahsMetaUrl : surahsMetaUrl // ignore: cast_nullable_to_non_nullable
as String?,isDownloading: null == isDownloading ? _self.isDownloading : isDownloading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
