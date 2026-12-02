import "dart:async";

import "package:al_quran_v3/src/features/qibla/domain/entities/qibla_compass_data.dart";
import "package:al_quran_v3/src/features/qibla/domain/repositories/qibla_repository.dart";
import "package:al_quran_v3/src/features/qibla/domain/usecases/calculate_qibla_angle_usecase.dart";
import "package:al_quran_v3/src/features/qibla/domain/usecases/get_compass_heading_usecase.dart";
import "package:al_quran_v3/src/features/qibla/domain/usecases/trigger_alignment_vibration_usecase.dart";
import "package:al_quran_v3/src/features/qibla/domain/utils/qibla_math.dart";
import "package:al_quran_v3/src/features/qibla/presentation/cubit/qibla_cubit.dart";
import "package:flutter_test/flutter_test.dart";

class _FakeQiblaRepository implements QiblaRepository {
  final StreamController<CompassReading?> controller =
      StreamController<CompassReading?>.broadcast();
  int vibrateCount = 0;

  @override
  double calculateQiblaAngle(double userLat, double userLon) {
    return QiblaMath.calculateQiblaAngle(userLat, userLon);
  }

  @override
  Stream<double?> getCompassHeadingStream() {
    return controller.stream.map((r) => r?.heading);
  }

  @override
  Stream<CompassReading?> getCompassReadingStream() {
    return controller.stream;
  }

  @override
  Future<bool> hasVibrator() async => true;

  @override
  Future<void> vibrate() async {
    vibrateCount++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group("QiblaMath Tests", () {
    test("calculateQiblaAngle returns accurate bearings for global cities", () {
      // Dhaka, Bangladesh (~277.5 deg WNW)
      final dhaka = QiblaMath.calculateQiblaAngle(23.8103, 90.4125);
      expect(dhaka, closeTo(277.6, 1.0));

      // London, UK (~118.9 deg ESE)
      final london = QiblaMath.calculateQiblaAngle(51.5074, -0.1278);
      expect(london, closeTo(118.9, 1.0));

      // New York, USA (~58.5 deg ENE)
      final nyc = QiblaMath.calculateQiblaAngle(40.7128, -74.0060);
      expect(nyc, closeTo(58.5, 1.0));

      // Cape Town, South Africa (~23 deg NNE)
      final capeTown = QiblaMath.calculateQiblaAngle(-33.9249, 18.4241);
      expect(capeTown, closeTo(23.0, 1.5));

      // Directly south of Makkah -> due North (0 deg)
      final dueSouth = QiblaMath.calculateQiblaAngle(10.0, kKaabaLongitude);
      expect(dueSouth, closeTo(0.0, 0.2));
    });

    test("calculateQiblaAngle and isAtKaaba handle Masjid al-Haram safely", () {
      final angle = QiblaMath.calculateQiblaAngle(
        kKaabaLatitude,
        kKaabaLongitude,
      );
      expect(angle, equals(0.0));
      expect(QiblaMath.isAtKaaba(kKaabaLatitude, kKaabaLongitude), isTrue);
      expect(QiblaMath.isAtKaaba(23.8103, 90.4125), isFalse);
    });

    test("calculateDistanceToKaabaKm computes expected great-circle distance", () {
      // Dhaka to Makkah is ~5,160 km
      final distance = QiblaMath.calculateDistanceToKaabaKm(23.8103, 90.4125);
      expect(distance, inInclusiveRange(5100.0, 5220.0));
    });

    test(
      "QiblaCompassData.checkIsAligned handles 0/360 degree North wrap-around",
      () {
        expect(QiblaCompassData.checkIsAligned(359.0, 2.0), isTrue);
        expect(QiblaCompassData.checkIsAligned(1.0, 358.0), isTrue);
        expect(QiblaCompassData.checkIsAligned(0.0, 357.5), isTrue);
        expect(QiblaCompassData.checkIsAligned(10.0, 350.0), isFalse);
      },
    );

    test("smoothAngle interpolates circularly across 0/360 without flipping", () {
      final smoothed = QiblaMath.smoothAngle(358.0, 2.0, alpha: 0.5);
      // Shortest midpoint between 358 and 2 is ~0 / 360, NEVER 180
      final errorFromNorth = QiblaMath.shortestAngularDifference(
        smoothed,
        0.0,
      ).abs();
      expect(errorFromNorth, lessThan(2.0));
    });
  });

  group("QiblaCubit Tests", () {
    late _FakeQiblaRepository repo;
    late QiblaCubit cubit;

    setUp(() {
      repo = _FakeQiblaRepository();
      cubit = QiblaCubit(
        GetCompassHeadingUseCase(repo),
        CalculateQiblaAngleUseCase(repo),
        TriggerAlignmentVibrationUseCase(repo),
      );
    });

    tearDown(() async {
      await cubit.close();
      await repo.controller.close();
    });

    test(
      "starts compass stream when updateLocation is called after creation",
      () async {
        expect(cubit.state.kaabaAngle, isNull);

        cubit.updateLocation(latitude: 23.8103, longitude: 90.4125);
        expect(cubit.state.kaabaAngle, isNotNull);
        expect(cubit.state.distanceToKaabaKm, greaterThan(5000));
        expect(cubit.state.isLoading, isTrue);

        repo.controller.add(
          const CompassReading(heading: 277.6, accuracy: 15.0),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(cubit.state.isLoading, isFalse);
        expect(cubit.state.isSensorSupported, isTrue);
        expect(cubit.state.needsCalibration, isFalse);
        expect(cubit.state.isAligned, isTrue);
        expect(repo.vibrateCount, equals(1));
      },
    );

    test("flags needsCalibration when sensor accuracy is low or unreliable", () async {
      cubit.init(latitude: 23.8103, longitude: 90.4125);

      repo.controller.add(const CompassReading(heading: 100.0, accuracy: 45.0));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state.needsCalibration, isTrue);

      repo.controller.add(const CompassReading(heading: 100.0, accuracy: null));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state.needsCalibration, isTrue);

      repo.controller.add(const CompassReading(heading: 105.0, accuracy: 15.0));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state.needsCalibration, isFalse);
    });

    test("hysteresis prevents duplicate vibration at alignment boundary", () async {
      cubit.init(preCalculatedKaabaAngle: 180.0);

      // Enters <= 3.5 deg tolerance -> vibrates once
      repo.controller.add(const CompassReading(heading: 182.0, accuracy: 15.0));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state.isAligned, isTrue);
      expect(repo.vibrateCount, equals(1));

      // Drifts slightly to 4.5 deg (between 3.5 enter & 6.0 exit) -> remains aligned
      repo.controller.add(const CompassReading(heading: 184.5, accuracy: 15.0));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state.isAligned, isTrue);
      expect(repo.vibrateCount, equals(1));

      // Drifts far away (> 6.0 deg) -> exits aligned state cleanly
      for (int i = 0; i < 6; i++) {
        repo.controller.add(
          const CompassReading(heading: 200.0, accuracy: 15.0),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(cubit.state.isAligned, isFalse);
      expect(repo.vibrateCount, equals(1));
    });

    test("null reading stream emits sensor unsupported", () async {
      cubit.init(latitude: 23.8103, longitude: 90.4125);
      repo.controller.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.isSensorSupported, isFalse);
    });
  });
}
