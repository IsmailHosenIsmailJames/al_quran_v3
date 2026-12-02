import "package:freezed_annotation/freezed_annotation.dart";

part 'qibla_state.freezed.dart';

@freezed
abstract class QiblaState with _$QiblaState {
  const factory QiblaState({
    double? compassHeading,
    double? kaabaAngle,
    double? sensorAccuracy,
    double? distanceToKaabaKm,
    @Default(0.0) double magneticDeclination,
    @Default(false) bool needsCalibration,
    @Default(true) bool isLoading,
    @Default(false) bool isAtKaaba,
    @Default(true) bool isSensorSupported,
    @Default(false) bool isAligned,
    @Default(false) bool hasError,
  }) = _QiblaState;
}
