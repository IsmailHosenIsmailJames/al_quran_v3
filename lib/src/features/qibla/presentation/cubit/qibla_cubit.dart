import "dart:async";

import "package:al_quran_v3/src/features/prayer_time/data/services/ringtone_service.dart";
import "package:al_quran_v3/src/features/qibla/domain/entities/qibla_compass_data.dart";
import "package:al_quran_v3/src/features/qibla/domain/repositories/qibla_repository.dart";
import "package:al_quran_v3/src/features/qibla/domain/usecases/calculate_qibla_angle_usecase.dart";
import "package:al_quran_v3/src/features/qibla/domain/usecases/get_compass_heading_usecase.dart";
import "package:al_quran_v3/src/features/qibla/domain/usecases/trigger_alignment_vibration_usecase.dart";
import "package:al_quran_v3/src/features/qibla/domain/utils/qibla_math.dart";
import "package:al_quran_v3/src/features/qibla/presentation/cubit/qibla_state.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";

@injectable
class QiblaCubit extends Cubit<QiblaState> {
  static const double _alignEnterToleranceDeg = 3.5;
  static const double _alignExitToleranceDeg = 6.0;
  static const double _minEmitDeltaDeg = 0.25;

  final GetCompassHeadingUseCase _getCompassHeadingUseCase;
  final CalculateQiblaAngleUseCase _calculateQiblaAngleUseCase;
  final TriggerAlignmentVibrationUseCase _triggerAlignmentVibrationUseCase;

  StreamSubscription<CompassReading?>? _compassSubscription;
  Timer? _sensorTimeoutTimer;
  double? _smoothedHeading;
  bool _vibratedOnce = false;

  QiblaCubit(
    this._getCompassHeadingUseCase,
    this._calculateQiblaAngleUseCase,
    this._triggerAlignmentVibrationUseCase,
  ) : super(const QiblaState());

  void init({
    double? latitude,
    double? longitude,
    double? preCalculatedKaabaAngle,
  }) {
    updateLocation(
      latitude: latitude,
      longitude: longitude,
      preCalculatedKaabaAngle: preCalculatedKaabaAngle,
    );
  }

  /// Updates location coordinates, Qibla bearing, distance to Kaaba,
  /// magnetic declination for True North, and ensures the compass stream is active.
  void updateLocation({
    double? latitude,
    double? longitude,
    double? preCalculatedKaabaAngle,
  }) {
    double? kaabaAngle = preCalculatedKaabaAngle;
    if (kaabaAngle == null && latitude != null && longitude != null) {
      kaabaAngle = _calculateQiblaAngleUseCase(latitude, longitude);
    }

    final distanceKm = (latitude != null && longitude != null)
        ? QiblaMath.calculateDistanceToKaabaKm(latitude, longitude)
        : state.distanceToKaabaKm;
    final atKaaba = (latitude != null && longitude != null)
        ? QiblaMath.isAtKaaba(latitude, longitude)
        : state.isAtKaaba;

    emit(
      state.copyWith(
        kaabaAngle: kaabaAngle,
        distanceToKaabaKm: distanceKm,
        isAtKaaba: atKaaba,
      ),
    );

    if (latitude != null && longitude != null) {
      _loadMagneticDeclination(latitude, longitude);
    }

    if (_compassSubscription == null) {
      _startCompassStream();
    }
  }

  void updateKaabaAngle(double kaabaAngle) {
    emit(state.copyWith(kaabaAngle: kaabaAngle));
    if (_compassSubscription == null) {
      _startCompassStream();
    }
  }

  Future<void> _loadMagneticDeclination(double lat, double lon) async {
    final declination = await RingtoneService.getMagneticDeclination(
      latitude: lat,
      longitude: lon,
    );
    if (!isClosed) {
      emit(state.copyWith(magneticDeclination: declination));
    }
  }

  void _startCompassStream() {
    _compassSubscription?.cancel();
    _sensorTimeoutTimer?.cancel();
    _smoothedHeading = null;

    if (!isClosed) {
      emit(state.copyWith(isLoading: true, hasError: false));
    }

    // If no sensor event arrives within 3 seconds, report sensor unsupported
    _sensorTimeoutTimer = Timer(const Duration(seconds: 3), () {
      if (!isClosed && state.isLoading && state.compassHeading == null) {
        emit(state.copyWith(isLoading: false, isSensorSupported: false));
      }
    });

    _compassSubscription = _getCompassHeadingUseCase.readingStream().listen(
      (reading) {
        _sensorTimeoutTimer?.cancel();
        if (reading == null) {
          emit(state.copyWith(isLoading: false, isSensorSupported: false));
          return;
        }

        // Convert magnetic heading to True North heading using geomagnetic declination
        final trueHeading = QiblaMath.normalizeAngle(
          reading.heading + state.magneticDeclination,
        );
        final nextSmoothed = QiblaMath.smoothAngle(
          _smoothedHeading,
          trueHeading,
        );

        // On Android: high=15, medium=30, low=45, unreliable=null; on iOS: headingAccuracy degrees
        final needsCalibration =
            reading.accuracy == null || reading.accuracy! > 30.0;

        // Hysteresis prevents rapid vibration/state chatter at alignment boundary
        bool isAligned = state.isAligned;
        if (state.isAtKaaba) {
          isAligned = true;
        } else if (state.kaabaAngle != null) {
          final tolerance = state.isAligned
              ? _alignExitToleranceDeg
              : _alignEnterToleranceDeg;
          isAligned = QiblaCompassData.checkIsAligned(
            nextSmoothed,
            state.kaabaAngle!,
            tolerance: tolerance,
          );
        } else {
          isAligned = false;
        }

        if (isAligned) {
          if (!_vibratedOnce) {
            _triggerAlignmentVibrationUseCase();
            _vibratedOnce = true;
          }
        } else {
          _vibratedOnce = false;
        }

        // Skip redundant emissions for tiny magnetometer jitter unless alignment/calibration changed
        final headingDelta = _smoothedHeading == null
            ? 999.0
            : QiblaMath.shortestAngularDifference(
                _smoothedHeading!,
                nextSmoothed,
              ).abs();
        _smoothedHeading = nextSmoothed;

        if (!state.isLoading &&
            headingDelta < _minEmitDeltaDeg &&
            isAligned == state.isAligned &&
            needsCalibration == state.needsCalibration) {
          return;
        }

        emit(
          state.copyWith(
            compassHeading: nextSmoothed,
            sensorAccuracy: reading.accuracy,
            needsCalibration: needsCalibration,
            isLoading: false,
            isAligned: isAligned,
            isSensorSupported: true,
            hasError: false,
          ),
        );
      },
      onError: (_) {
        _sensorTimeoutTimer?.cancel();
        emit(state.copyWith(isLoading: false, hasError: true));
      },
    );
  }

  @override
  Future<void> close() {
    _sensorTimeoutTimer?.cancel();
    _compassSubscription?.cancel();
    return super.close();
  }
}
