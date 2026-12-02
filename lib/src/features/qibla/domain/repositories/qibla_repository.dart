/// A single compass sensor event containing normalized magnetic heading and accuracy.
class CompassReading {
  final double heading;
  final double? accuracy;

  const CompassReading({required this.heading, this.accuracy});
}

abstract class QiblaRepository {
  /// Returns a stream of compass heading values in degrees.
  Stream<double?> getCompassHeadingStream();

  /// Returns a stream of compass readings (heading + sensor accuracy).
  Stream<CompassReading?> getCompassReadingStream();

  /// Calculates Qibla direction angle (in degrees relative to North) given latitude and longitude.
  double calculateQiblaAngle(double userLat, double userLon);

  /// Checks if device supports vibration.
  Future<bool> hasVibrator();

  /// Triggers haptic vibration feedback.
  Future<void> vibrate();
}
