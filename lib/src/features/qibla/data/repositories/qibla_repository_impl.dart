import "dart:async";

import "package:al_quran_v3/src/features/qibla/data/datasources/compass_datasource.dart";
import "package:al_quran_v3/src/features/qibla/data/datasources/vibration_datasource.dart";
import "package:al_quran_v3/src/features/qibla/domain/repositories/qibla_repository.dart";
import "package:al_quran_v3/src/features/qibla/domain/utils/qibla_math.dart";
import "package:injectable/injectable.dart";

const double kaabaLatDegrees = kKaabaLatitude;
const double kaabaLonDegrees = kKaabaLongitude;

@LazySingleton(as: QiblaRepository)
class QiblaRepositoryImpl implements QiblaRepository {
  final CompassDatasource _compassDatasource;
  final VibrationDatasource _vibrationDatasource;

  QiblaRepositoryImpl(this._compassDatasource, this._vibrationDatasource);

  @override
  Stream<CompassReading?> getCompassReadingStream() {
    final stream = _compassDatasource.compassEvents;
    if (stream == null) {
      return Stream.value(null);
    }
    return stream.map((event) {
      final heading = event.heading;
      if (heading == null) return null;
      return CompassReading(
        heading: QiblaMath.normalizeAngle(heading),
        accuracy: event.accuracy,
      );
    });
  }

  @override
  Stream<double?> getCompassHeadingStream() {
    return getCompassReadingStream().map((reading) => reading?.heading);
  }

  @override
  double calculateQiblaAngle(double userLat, double userLon) {
    return QiblaMath.calculateQiblaAngle(userLat, userLon);
  }

  @override
  Future<bool> hasVibrator() {
    return _vibrationDatasource.hasVibrator();
  }

  @override
  Future<void> vibrate() async {
    bool hasCustomSupport = await _vibrationDatasource
        .hasCustomVibrationsSupport();
    await _vibrationDatasource.vibrate(
      amplitude: hasCustomSupport ? 200 : -1,
      duration: 100,
    );
  }
}
