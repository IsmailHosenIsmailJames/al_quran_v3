import "dart:math" as math;

import "package:vector_math/vector_math.dart" as vector;

const double kKaabaLatitude = 21.422487;
const double kKaabaLongitude = 39.826206;
const double _earthRadiusKm = 6371.0088;

/// Pure mathematical utilities for Qibla bearing, great-circle distance,
/// shortest circular angle differences, and circular EMA smoothing.
class QiblaMath {
  const QiblaMath._();

  /// Normalizes any angle in degrees into `[0, 360)`.
  static double normalizeAngle(double degrees) {
    final normalized = degrees % 360.0;
    return normalized < 0 ? normalized + 360.0 : normalized;
  }

  /// Signed shortest angular difference from [fromDeg] to [toDeg] in `(-180, 180]`.
  /// Positive values indicate turning clockwise (right).
  static double shortestAngularDifference(double fromDeg, double toDeg) {
    var diff = (toDeg - fromDeg + 540.0) % 360.0 - 180.0;
    if (diff == -180.0) diff = 180.0;
    return diff;
  }

  /// Great-circle initial bearing from `(userLat, userLon)` to the Kaaba in `[0, 360)`.
  static double calculateQiblaAngle(double userLat, double userLon) {
    if (isAtKaaba(userLat, userLon, thresholdKm: 0.01)) {
      return 0.0;
    }

    final userLatRad = vector.radians(userLat);
    final userLonRad = vector.radians(userLon);
    final kaabaLatRad = vector.radians(kKaabaLatitude);
    final kaabaLonRad = vector.radians(kKaabaLongitude);

    final deltaLon = kaabaLonRad - userLonRad;

    final y = math.sin(deltaLon) * math.cos(kaabaLatRad);
    final x =
        math.cos(userLatRad) * math.sin(kaabaLatRad) -
        math.sin(userLatRad) * math.cos(kaabaLatRad) * math.cos(deltaLon);

    final bearingDeg = vector.degrees(math.atan2(y, x));
    return normalizeAngle(bearingDeg);
  }

  /// Great-circle Haversine distance from `(userLat, userLon)` to the Kaaba in km.
  static double calculateDistanceToKaabaKm(double userLat, double userLon) {
    final dLat = vector.radians(kKaabaLatitude - userLat);
    final dLon = vector.radians(kKaabaLongitude - userLon);
    final lat1 = vector.radians(userLat);
    final lat2 = vector.radians(kKaabaLatitude);

    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  /// Returns `true` when the user is practically at Masjid al-Haram (< 500 m).
  static bool isAtKaaba(
    double userLat,
    double userLon, {
    double thresholdKm = 0.5,
  }) {
    return calculateDistanceToKaabaKm(userLat, userLon) <= thresholdKm;
  }

  /// Circular exponential moving average filter across `0° / 360°` without wrap glitches.
  static double smoothAngle(
    double? previousDeg,
    double currentDeg, {
    double alpha = 0.22,
  }) {
    final normalizedCurrent = normalizeAngle(currentDeg);
    if (previousDeg == null) return normalizedCurrent;

    final prevRad = vector.radians(previousDeg);
    final currRad = vector.radians(normalizedCurrent);

    final sinMean =
        (1.0 - alpha) * math.sin(prevRad) + alpha * math.sin(currRad);
    final cosMean =
        (1.0 - alpha) * math.cos(prevRad) + alpha * math.cos(currRad);

    return normalizeAngle(vector.degrees(math.atan2(sinMean, cosMean)));
  }
}
