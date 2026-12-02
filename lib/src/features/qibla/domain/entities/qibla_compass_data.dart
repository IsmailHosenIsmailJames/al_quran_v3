import "package:al_quran_v3/src/features/qibla/domain/utils/qibla_math.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part 'qibla_compass_data.freezed.dart';

@freezed
abstract class QiblaCompassData with _$QiblaCompassData {
  const factory QiblaCompassData({
    required double heading,
    required double kaabaAngle,
    required bool isAligned,
  }) = _QiblaCompassData;

  /// Computes whether the current heading aligns with Kaaba angle within tolerance,
  /// properly handling wrap-around across North (`0° / 360°`).
  static bool checkIsAligned(
    double heading,
    double kaabaAngle, {
    double tolerance = 5.0,
  }) {
    return QiblaMath.shortestAngularDifference(heading, kaabaAngle).abs() <
        tolerance;
  }
}
