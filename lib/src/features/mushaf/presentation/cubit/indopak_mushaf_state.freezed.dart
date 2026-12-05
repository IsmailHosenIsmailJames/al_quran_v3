// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'indopak_mushaf_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IndoPakMushafState {

 bool get isChecking; bool get isDownloading; bool get isExtracting; double get downloadProgress; String get downloadStatus; bool get hasError; String get errorMessage; bool get dataReady; String get baseDirPath; int get currentPage; bool get isUiVisible;
/// Create a copy of IndoPakMushafState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IndoPakMushafStateCopyWith<IndoPakMushafState> get copyWith => _$IndoPakMushafStateCopyWithImpl<IndoPakMushafState>(this as IndoPakMushafState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IndoPakMushafState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IndoPakMushafState&&(identical(other.isChecking, _this.isChecking) || other.isChecking == _this.isChecking)&&(identical(other.isDownloading, _this.isDownloading) || other.isDownloading == _this.isDownloading)&&(identical(other.isExtracting, _this.isExtracting) || other.isExtracting == _this.isExtracting)&&(identical(other.downloadProgress, _this.downloadProgress) || other.downloadProgress == _this.downloadProgress)&&(identical(other.downloadStatus, _this.downloadStatus) || other.downloadStatus == _this.downloadStatus)&&(identical(other.hasError, _this.hasError) || other.hasError == _this.hasError)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage)&&(identical(other.dataReady, _this.dataReady) || other.dataReady == _this.dataReady)&&(identical(other.baseDirPath, _this.baseDirPath) || other.baseDirPath == _this.baseDirPath)&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&(identical(other.isUiVisible, _this.isUiVisible) || other.isUiVisible == _this.isUiVisible));
}


@override
int get hashCode {
  final _this = this as IndoPakMushafState;
  return Object.hash(runtimeType,_this.isChecking,_this.isDownloading,_this.isExtracting,_this.downloadProgress,_this.downloadStatus,_this.hasError,_this.errorMessage,_this.dataReady,_this.baseDirPath,_this.currentPage,_this.isUiVisible);
}

@override
String toString() {
  final _this = this as IndoPakMushafState;
  return 'IndoPakMushafState(isChecking: ${_this.isChecking}, isDownloading: ${_this.isDownloading}, isExtracting: ${_this.isExtracting}, downloadProgress: ${_this.downloadProgress}, downloadStatus: ${_this.downloadStatus}, hasError: ${_this.hasError}, errorMessage: ${_this.errorMessage}, dataReady: ${_this.dataReady}, baseDirPath: ${_this.baseDirPath}, currentPage: ${_this.currentPage}, isUiVisible: ${_this.isUiVisible})';
}


}

/// @nodoc
abstract mixin class $IndoPakMushafStateCopyWith<$Res>  {
  factory $IndoPakMushafStateCopyWith(IndoPakMushafState value, $Res Function(IndoPakMushafState) _then) = _$IndoPakMushafStateCopyWithImpl;
@useResult
$Res call({
 bool isChecking, bool isDownloading, bool isExtracting, double downloadProgress, String downloadStatus, bool hasError, String errorMessage, bool dataReady, String baseDirPath, int currentPage, bool isUiVisible
});




}
/// @nodoc
class _$IndoPakMushafStateCopyWithImpl<$Res>
    implements $IndoPakMushafStateCopyWith<$Res> {
  _$IndoPakMushafStateCopyWithImpl(this._self, this._then);

  final IndoPakMushafState _self;
  final $Res Function(IndoPakMushafState) _then;

/// Create a copy of IndoPakMushafState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isChecking = null,Object? isDownloading = null,Object? isExtracting = null,Object? downloadProgress = null,Object? downloadStatus = null,Object? hasError = null,Object? errorMessage = null,Object? dataReady = null,Object? baseDirPath = null,Object? currentPage = null,Object? isUiVisible = null,}) {
  return _then(IndoPakMushafState(
isChecking: null == isChecking ? _self.isChecking : isChecking // ignore: cast_nullable_to_non_nullable
as bool,isDownloading: null == isDownloading ? _self.isDownloading : isDownloading // ignore: cast_nullable_to_non_nullable
as bool,isExtracting: null == isExtracting ? _self.isExtracting : isExtracting // ignore: cast_nullable_to_non_nullable
as bool,downloadProgress: null == downloadProgress ? _self.downloadProgress : downloadProgress // ignore: cast_nullable_to_non_nullable
as double,downloadStatus: null == downloadStatus ? _self.downloadStatus : downloadStatus // ignore: cast_nullable_to_non_nullable
as String,hasError: null == hasError ? _self.hasError : hasError // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: null == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String,dataReady: null == dataReady ? _self.dataReady : dataReady // ignore: cast_nullable_to_non_nullable
as bool,baseDirPath: null == baseDirPath ? _self.baseDirPath : baseDirPath // ignore: cast_nullable_to_non_nullable
as String,currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,isUiVisible: null == isUiVisible ? _self.isUiVisible : isUiVisible // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [IndoPakMushafState].
extension IndoPakMushafStatePatterns on IndoPakMushafState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IndoPakMushafState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IndoPakMushafState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IndoPakMushafState value)  $default,){
final _that = this;
switch (_that) {
case _IndoPakMushafState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IndoPakMushafState value)?  $default,){
final _that = this;
switch (_that) {
case _IndoPakMushafState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isChecking,  bool isDownloading,  bool isExtracting,  double downloadProgress,  String downloadStatus,  bool hasError,  String errorMessage,  bool dataReady,  String baseDirPath,  int currentPage,  bool isUiVisible)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IndoPakMushafState() when $default != null:
return $default(_that.isChecking,_that.isDownloading,_that.isExtracting,_that.downloadProgress,_that.downloadStatus,_that.hasError,_that.errorMessage,_that.dataReady,_that.baseDirPath,_that.currentPage,_that.isUiVisible);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isChecking,  bool isDownloading,  bool isExtracting,  double downloadProgress,  String downloadStatus,  bool hasError,  String errorMessage,  bool dataReady,  String baseDirPath,  int currentPage,  bool isUiVisible)  $default,) {final _that = this;
switch (_that) {
case _IndoPakMushafState():
return $default(_that.isChecking,_that.isDownloading,_that.isExtracting,_that.downloadProgress,_that.downloadStatus,_that.hasError,_that.errorMessage,_that.dataReady,_that.baseDirPath,_that.currentPage,_that.isUiVisible);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isChecking,  bool isDownloading,  bool isExtracting,  double downloadProgress,  String downloadStatus,  bool hasError,  String errorMessage,  bool dataReady,  String baseDirPath,  int currentPage,  bool isUiVisible)?  $default,) {final _that = this;
switch (_that) {
case _IndoPakMushafState() when $default != null:
return $default(_that.isChecking,_that.isDownloading,_that.isExtracting,_that.downloadProgress,_that.downloadStatus,_that.hasError,_that.errorMessage,_that.dataReady,_that.baseDirPath,_that.currentPage,_that.isUiVisible);case _:
  return null;

}
}

}

/// @nodoc


class _IndoPakMushafState implements IndoPakMushafState {
  const _IndoPakMushafState({this.isChecking = true, this.isDownloading = false, this.isExtracting = false, this.downloadProgress = 0.0, this.downloadStatus = "", this.hasError = false, this.errorMessage = "", this.dataReady = false, this.baseDirPath = "", this.currentPage = 1, this.isUiVisible = true});
  

@override@JsonKey() final  bool isChecking;
@override@JsonKey() final  bool isDownloading;
@override@JsonKey() final  bool isExtracting;
@override@JsonKey() final  double downloadProgress;
@override@JsonKey() final  String downloadStatus;
@override@JsonKey() final  bool hasError;
@override@JsonKey() final  String errorMessage;
@override@JsonKey() final  bool dataReady;
@override@JsonKey() final  String baseDirPath;
@override@JsonKey() final  int currentPage;
@override@JsonKey() final  bool isUiVisible;

/// Create a copy of IndoPakMushafState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IndoPakMushafStateCopyWith<_IndoPakMushafState> get copyWith => __$IndoPakMushafStateCopyWithImpl<_IndoPakMushafState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IndoPakMushafState&&(identical(other.isChecking, isChecking) || other.isChecking == isChecking)&&(identical(other.isDownloading, isDownloading) || other.isDownloading == isDownloading)&&(identical(other.isExtracting, isExtracting) || other.isExtracting == isExtracting)&&(identical(other.downloadProgress, downloadProgress) || other.downloadProgress == downloadProgress)&&(identical(other.downloadStatus, downloadStatus) || other.downloadStatus == downloadStatus)&&(identical(other.hasError, hasError) || other.hasError == hasError)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.dataReady, dataReady) || other.dataReady == dataReady)&&(identical(other.baseDirPath, baseDirPath) || other.baseDirPath == baseDirPath)&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.isUiVisible, isUiVisible) || other.isUiVisible == isUiVisible));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isChecking,isDownloading,isExtracting,downloadProgress,downloadStatus,hasError,errorMessage,dataReady,baseDirPath,currentPage,isUiVisible);
}

@override
String toString() {
    return 'IndoPakMushafState(isChecking: $isChecking, isDownloading: $isDownloading, isExtracting: $isExtracting, downloadProgress: $downloadProgress, downloadStatus: $downloadStatus, hasError: $hasError, errorMessage: $errorMessage, dataReady: $dataReady, baseDirPath: $baseDirPath, currentPage: $currentPage, isUiVisible: $isUiVisible)';
}


}

/// @nodoc
abstract mixin class _$IndoPakMushafStateCopyWith<$Res> implements $IndoPakMushafStateCopyWith<$Res> {
  factory _$IndoPakMushafStateCopyWith(_IndoPakMushafState value, $Res Function(_IndoPakMushafState) _then) = __$IndoPakMushafStateCopyWithImpl;
@override @useResult
$Res call({
 bool isChecking, bool isDownloading, bool isExtracting, double downloadProgress, String downloadStatus, bool hasError, String errorMessage, bool dataReady, String baseDirPath, int currentPage, bool isUiVisible
});




}
/// @nodoc
class __$IndoPakMushafStateCopyWithImpl<$Res>
    implements _$IndoPakMushafStateCopyWith<$Res> {
  __$IndoPakMushafStateCopyWithImpl(this._self, this._then);

  final _IndoPakMushafState _self;
  final $Res Function(_IndoPakMushafState) _then;

/// Create a copy of IndoPakMushafState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isChecking = null,Object? isDownloading = null,Object? isExtracting = null,Object? downloadProgress = null,Object? downloadStatus = null,Object? hasError = null,Object? errorMessage = null,Object? dataReady = null,Object? baseDirPath = null,Object? currentPage = null,Object? isUiVisible = null,}) {
  return _then(_IndoPakMushafState(
isChecking: null == isChecking ? _self.isChecking : isChecking // ignore: cast_nullable_to_non_nullable
as bool,isDownloading: null == isDownloading ? _self.isDownloading : isDownloading // ignore: cast_nullable_to_non_nullable
as bool,isExtracting: null == isExtracting ? _self.isExtracting : isExtracting // ignore: cast_nullable_to_non_nullable
as bool,downloadProgress: null == downloadProgress ? _self.downloadProgress : downloadProgress // ignore: cast_nullable_to_non_nullable
as double,downloadStatus: null == downloadStatus ? _self.downloadStatus : downloadStatus // ignore: cast_nullable_to_non_nullable
as String,hasError: null == hasError ? _self.hasError : hasError // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: null == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String,dataReady: null == dataReady ? _self.dataReady : dataReady // ignore: cast_nullable_to_non_nullable
as bool,baseDirPath: null == baseDirPath ? _self.baseDirPath : baseDirPath // ignore: cast_nullable_to_non_nullable
as String,currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,isUiVisible: null == isUiVisible ? _self.isUiVisible : isUiVisible // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
