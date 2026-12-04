// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qibla_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$QiblaState {

 double? get compassHeading; double? get kaabaAngle; double? get sensorAccuracy; double? get distanceToKaabaKm; double get magneticDeclination; bool get needsCalibration; bool get isLoading; bool get isAtKaaba; bool get isSensorSupported; bool get isAligned; bool get hasError;
/// Create a copy of QiblaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QiblaStateCopyWith<QiblaState> get copyWith => _$QiblaStateCopyWithImpl<QiblaState>(this as QiblaState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as QiblaState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QiblaState&&(identical(other.compassHeading, _this.compassHeading) || other.compassHeading == _this.compassHeading)&&(identical(other.kaabaAngle, _this.kaabaAngle) || other.kaabaAngle == _this.kaabaAngle)&&(identical(other.sensorAccuracy, _this.sensorAccuracy) || other.sensorAccuracy == _this.sensorAccuracy)&&(identical(other.distanceToKaabaKm, _this.distanceToKaabaKm) || other.distanceToKaabaKm == _this.distanceToKaabaKm)&&(identical(other.magneticDeclination, _this.magneticDeclination) || other.magneticDeclination == _this.magneticDeclination)&&(identical(other.needsCalibration, _this.needsCalibration) || other.needsCalibration == _this.needsCalibration)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.isAtKaaba, _this.isAtKaaba) || other.isAtKaaba == _this.isAtKaaba)&&(identical(other.isSensorSupported, _this.isSensorSupported) || other.isSensorSupported == _this.isSensorSupported)&&(identical(other.isAligned, _this.isAligned) || other.isAligned == _this.isAligned)&&(identical(other.hasError, _this.hasError) || other.hasError == _this.hasError));
}


@override
int get hashCode {
  final _this = this as QiblaState;
  return Object.hash(runtimeType,_this.compassHeading,_this.kaabaAngle,_this.sensorAccuracy,_this.distanceToKaabaKm,_this.magneticDeclination,_this.needsCalibration,_this.isLoading,_this.isAtKaaba,_this.isSensorSupported,_this.isAligned,_this.hasError);
}

@override
String toString() {
  final _this = this as QiblaState;
  return 'QiblaState(compassHeading: ${_this.compassHeading}, kaabaAngle: ${_this.kaabaAngle}, sensorAccuracy: ${_this.sensorAccuracy}, distanceToKaabaKm: ${_this.distanceToKaabaKm}, magneticDeclination: ${_this.magneticDeclination}, needsCalibration: ${_this.needsCalibration}, isLoading: ${_this.isLoading}, isAtKaaba: ${_this.isAtKaaba}, isSensorSupported: ${_this.isSensorSupported}, isAligned: ${_this.isAligned}, hasError: ${_this.hasError})';
}


}

/// @nodoc
abstract mixin class $QiblaStateCopyWith<$Res>  {
  factory $QiblaStateCopyWith(QiblaState value, $Res Function(QiblaState) _then) = _$QiblaStateCopyWithImpl;
@useResult
$Res call({
 double? compassHeading, double? kaabaAngle, double? sensorAccuracy, double? distanceToKaabaKm, double magneticDeclination, bool needsCalibration, bool isLoading, bool isAtKaaba, bool isSensorSupported, bool isAligned, bool hasError
});




}
/// @nodoc
class _$QiblaStateCopyWithImpl<$Res>
    implements $QiblaStateCopyWith<$Res> {
  _$QiblaStateCopyWithImpl(this._self, this._then);

  final QiblaState _self;
  final $Res Function(QiblaState) _then;

/// Create a copy of QiblaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? compassHeading = freezed,Object? kaabaAngle = freezed,Object? sensorAccuracy = freezed,Object? distanceToKaabaKm = freezed,Object? magneticDeclination = null,Object? needsCalibration = null,Object? isLoading = null,Object? isAtKaaba = null,Object? isSensorSupported = null,Object? isAligned = null,Object? hasError = null,}) {
  return _then(QiblaState(
compassHeading: freezed == compassHeading ? _self.compassHeading : compassHeading // ignore: cast_nullable_to_non_nullable
as double?,kaabaAngle: freezed == kaabaAngle ? _self.kaabaAngle : kaabaAngle // ignore: cast_nullable_to_non_nullable
as double?,sensorAccuracy: freezed == sensorAccuracy ? _self.sensorAccuracy : sensorAccuracy // ignore: cast_nullable_to_non_nullable
as double?,distanceToKaabaKm: freezed == distanceToKaabaKm ? _self.distanceToKaabaKm : distanceToKaabaKm // ignore: cast_nullable_to_non_nullable
as double?,magneticDeclination: null == magneticDeclination ? _self.magneticDeclination : magneticDeclination // ignore: cast_nullable_to_non_nullable
as double,needsCalibration: null == needsCalibration ? _self.needsCalibration : needsCalibration // ignore: cast_nullable_to_non_nullable
as bool,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isAtKaaba: null == isAtKaaba ? _self.isAtKaaba : isAtKaaba // ignore: cast_nullable_to_non_nullable
as bool,isSensorSupported: null == isSensorSupported ? _self.isSensorSupported : isSensorSupported // ignore: cast_nullable_to_non_nullable
as bool,isAligned: null == isAligned ? _self.isAligned : isAligned // ignore: cast_nullable_to_non_nullable
as bool,hasError: null == hasError ? _self.hasError : hasError // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [QiblaState].
extension QiblaStatePatterns on QiblaState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QiblaState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QiblaState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QiblaState value)  $default,){
final _that = this;
switch (_that) {
case _QiblaState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QiblaState value)?  $default,){
final _that = this;
switch (_that) {
case _QiblaState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double? compassHeading,  double? kaabaAngle,  double? sensorAccuracy,  double? distanceToKaabaKm,  double magneticDeclination,  bool needsCalibration,  bool isLoading,  bool isAtKaaba,  bool isSensorSupported,  bool isAligned,  bool hasError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QiblaState() when $default != null:
return $default(_that.compassHeading,_that.kaabaAngle,_that.sensorAccuracy,_that.distanceToKaabaKm,_that.magneticDeclination,_that.needsCalibration,_that.isLoading,_that.isAtKaaba,_that.isSensorSupported,_that.isAligned,_that.hasError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double? compassHeading,  double? kaabaAngle,  double? sensorAccuracy,  double? distanceToKaabaKm,  double magneticDeclination,  bool needsCalibration,  bool isLoading,  bool isAtKaaba,  bool isSensorSupported,  bool isAligned,  bool hasError)  $default,) {final _that = this;
switch (_that) {
case _QiblaState():
return $default(_that.compassHeading,_that.kaabaAngle,_that.sensorAccuracy,_that.distanceToKaabaKm,_that.magneticDeclination,_that.needsCalibration,_that.isLoading,_that.isAtKaaba,_that.isSensorSupported,_that.isAligned,_that.hasError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double? compassHeading,  double? kaabaAngle,  double? sensorAccuracy,  double? distanceToKaabaKm,  double magneticDeclination,  bool needsCalibration,  bool isLoading,  bool isAtKaaba,  bool isSensorSupported,  bool isAligned,  bool hasError)?  $default,) {final _that = this;
switch (_that) {
case _QiblaState() when $default != null:
return $default(_that.compassHeading,_that.kaabaAngle,_that.sensorAccuracy,_that.distanceToKaabaKm,_that.magneticDeclination,_that.needsCalibration,_that.isLoading,_that.isAtKaaba,_that.isSensorSupported,_that.isAligned,_that.hasError);case _:
  return null;

}
}

}

/// @nodoc


class _QiblaState implements QiblaState {
  const _QiblaState({this.compassHeading, this.kaabaAngle, this.sensorAccuracy, this.distanceToKaabaKm, this.magneticDeclination = 0.0, this.needsCalibration = false, this.isLoading = true, this.isAtKaaba = false, this.isSensorSupported = true, this.isAligned = false, this.hasError = false});
  

@override final  double? compassHeading;
@override final  double? kaabaAngle;
@override final  double? sensorAccuracy;
@override final  double? distanceToKaabaKm;
@override@JsonKey() final  double magneticDeclination;
@override@JsonKey() final  bool needsCalibration;
@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isAtKaaba;
@override@JsonKey() final  bool isSensorSupported;
@override@JsonKey() final  bool isAligned;
@override@JsonKey() final  bool hasError;

/// Create a copy of QiblaState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QiblaStateCopyWith<_QiblaState> get copyWith => __$QiblaStateCopyWithImpl<_QiblaState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QiblaState&&(identical(other.compassHeading, compassHeading) || other.compassHeading == compassHeading)&&(identical(other.kaabaAngle, kaabaAngle) || other.kaabaAngle == kaabaAngle)&&(identical(other.sensorAccuracy, sensorAccuracy) || other.sensorAccuracy == sensorAccuracy)&&(identical(other.distanceToKaabaKm, distanceToKaabaKm) || other.distanceToKaabaKm == distanceToKaabaKm)&&(identical(other.magneticDeclination, magneticDeclination) || other.magneticDeclination == magneticDeclination)&&(identical(other.needsCalibration, needsCalibration) || other.needsCalibration == needsCalibration)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isAtKaaba, isAtKaaba) || other.isAtKaaba == isAtKaaba)&&(identical(other.isSensorSupported, isSensorSupported) || other.isSensorSupported == isSensorSupported)&&(identical(other.isAligned, isAligned) || other.isAligned == isAligned)&&(identical(other.hasError, hasError) || other.hasError == hasError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,compassHeading,kaabaAngle,sensorAccuracy,distanceToKaabaKm,magneticDeclination,needsCalibration,isLoading,isAtKaaba,isSensorSupported,isAligned,hasError);
}

@override
String toString() {
    return 'QiblaState(compassHeading: $compassHeading, kaabaAngle: $kaabaAngle, sensorAccuracy: $sensorAccuracy, distanceToKaabaKm: $distanceToKaabaKm, magneticDeclination: $magneticDeclination, needsCalibration: $needsCalibration, isLoading: $isLoading, isAtKaaba: $isAtKaaba, isSensorSupported: $isSensorSupported, isAligned: $isAligned, hasError: $hasError)';
}


}

/// @nodoc
abstract mixin class _$QiblaStateCopyWith<$Res> implements $QiblaStateCopyWith<$Res> {
  factory _$QiblaStateCopyWith(_QiblaState value, $Res Function(_QiblaState) _then) = __$QiblaStateCopyWithImpl;
@override @useResult
$Res call({
 double? compassHeading, double? kaabaAngle, double? sensorAccuracy, double? distanceToKaabaKm, double magneticDeclination, bool needsCalibration, bool isLoading, bool isAtKaaba, bool isSensorSupported, bool isAligned, bool hasError
});




}
/// @nodoc
class __$QiblaStateCopyWithImpl<$Res>
    implements _$QiblaStateCopyWith<$Res> {
  __$QiblaStateCopyWithImpl(this._self, this._then);

  final _QiblaState _self;
  final $Res Function(_QiblaState) _then;

/// Create a copy of QiblaState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? compassHeading = freezed,Object? kaabaAngle = freezed,Object? sensorAccuracy = freezed,Object? distanceToKaabaKm = freezed,Object? magneticDeclination = null,Object? needsCalibration = null,Object? isLoading = null,Object? isAtKaaba = null,Object? isSensorSupported = null,Object? isAligned = null,Object? hasError = null,}) {
  return _then(_QiblaState(
compassHeading: freezed == compassHeading ? _self.compassHeading : compassHeading // ignore: cast_nullable_to_non_nullable
as double?,kaabaAngle: freezed == kaabaAngle ? _self.kaabaAngle : kaabaAngle // ignore: cast_nullable_to_non_nullable
as double?,sensorAccuracy: freezed == sensorAccuracy ? _self.sensorAccuracy : sensorAccuracy // ignore: cast_nullable_to_non_nullable
as double?,distanceToKaabaKm: freezed == distanceToKaabaKm ? _self.distanceToKaabaKm : distanceToKaabaKm // ignore: cast_nullable_to_non_nullable
as double?,magneticDeclination: null == magneticDeclination ? _self.magneticDeclination : magneticDeclination // ignore: cast_nullable_to_non_nullable
as double,needsCalibration: null == needsCalibration ? _self.needsCalibration : needsCalibration // ignore: cast_nullable_to_non_nullable
as bool,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isAtKaaba: null == isAtKaaba ? _self.isAtKaaba : isAtKaaba // ignore: cast_nullable_to_non_nullable
as bool,isSensorSupported: null == isSensorSupported ? _self.isSensorSupported : isSensorSupported // ignore: cast_nullable_to_non_nullable
as bool,isAligned: null == isAligned ? _self.isAligned : isAligned // ignore: cast_nullable_to_non_nullable
as bool,hasError: null == hasError ? _self.hasError : hasError // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
