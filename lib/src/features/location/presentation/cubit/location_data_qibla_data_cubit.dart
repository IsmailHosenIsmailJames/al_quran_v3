import "package:adhan_dart/adhan_dart.dart";
import "package:al_quran_v3/src/features/location/data/utils/location_geocoding.dart";
import "package:al_quran_v3/src/features/location/presentation/models/lat_lon.dart";
import "package:al_quran_v3/src/features/location/presentation/models/location_data_qibla_data_state.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/background_notification_scheduler.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/prayer_widget_service.dart";
import "package:al_quran_v3/src/core/services/foss_location_service.dart";
import "package:al_quran_v3/src/features/qibla/domain/utils/qibla_math.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:injectable/injectable.dart";
import "package:shared_preferences/shared_preferences.dart";

double _calcQibla(double lat, double lon) {
  return QiblaMath.calculateQiblaAngle(lat, lon);
}

@injectable
class LocationQiblaPrayerDataCubit extends Cubit<LocationQiblaPrayerDataState> {
  LocationQiblaPrayerDataCubit({
    @factoryParam LocationQiblaPrayerDataState? initState,
  }) : super(initState ?? const LocationQiblaPrayerDataState());

  Future<void> getLocation() async {
    emit(state.copyWith(isGettingLocation: true));
    try {
      FossPosition position = await FossLocationService.getCurrentPosition();
      await saveLocationData(
        LatLon(latitude: position.latitude, longitude: position.longitude),
        save: true,
      );
      emit(state.copyWith(isGettingLocation: false));
    } catch (e) {
      emit(state.copyWith(isGettingLocation: false));
    }
  }

  Future<void> updateLocationOnce() async {
    if (!state.hasInitialLocationUpdated) {
      emit(state.copyWith(hasInitialLocationUpdated: true));
      await getLocation();
    }
  }

  Future<void> alignWithDatabase() async {
    emit(await getSavedState());
  }

  Future<void> saveLocationData(
    LatLon latLon, {
    bool save = true,
    String? displayName,
  }) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    if (save) {
      await sharedPreferences.setString("user_location", latLon.toJsonString());
    }
    if (displayName != null && displayName.trim().isNotEmpty) {
      await primeLocationNameCache(
        latLon: latLon,
        displayName: displayName.trim(),
      );
    }
    final double kaabaAngle = _calcQibla(latLon.latitude, latLon.longitude);

    emit(state.copyWith(latLon: latLon, kaabaAngle: kaabaAngle));
    await ReminderScheduler.scheduleNotification();
    await PrayerWidgetService.updateWidgets(
      locationState: state,
      locationNameOverride: displayName?.trim(),
    );
  }

  Future<void> saveCalculationMethod(
    CalculationParameters calculationMethod, {
    bool save = true,
  }) async {
    final activeMadhab = state.madhab ?? Madhab.shafi;
    final methodCopy =
        CalculationMethodParameters.fromEnum(calculationMethod.method)
          ..madhab = activeMadhab;
    if (save) {
      SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      sharedPreferences.setString(
        "selected_calculation_method",
        methodCopy.method.name,
      );
    }
    emit(state.copyWith(calculationMethod: methodCopy, madhab: activeMadhab));
    await ReminderScheduler.scheduleNotification();
    await PrayerWidgetService.updateWidgets(locationState: state);
  }

  Future<void> saveMadhab(Madhab madhab, {bool save = true}) async {
    if (save) {
      SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      sharedPreferences.setString("selected_madhab", madhab.name);
    }
    final methodEnum =
        state.calculationMethod?.method ??
        CalculationMethodEnum.muslimWorldLeague;
    final calcMethod = CalculationMethodParameters.fromEnum(methodEnum)
      ..madhab = madhab;
    emit(state.copyWith(madhab: madhab, calculationMethod: calcMethod));
    await ReminderScheduler.scheduleNotification();
    await PrayerWidgetService.updateWidgets(locationState: state);
  }

  void changePrayerTimeDownloading(bool value) {
    emit(state.copyWith(isPrayerTimeDownloading: value));
  }

  static Future<LocationQiblaPrayerDataState> getSavedState() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? jsonLocation = sharedPreferences.getString("user_location");
    if (jsonLocation == null) {
      if (Hive.isBoxOpen("user")) {
        jsonLocation = Hive.box(
          "user",
        ).get("user_location", defaultValue: null);
        if (jsonLocation != null) {
          await sharedPreferences.setString("user_location", jsonLocation);
        }
      }
    }

    if (jsonLocation == null) {
      return const LocationQiblaPrayerDataState();
    } else {
      var latLong = LatLon.fromJsonString(jsonLocation);
      double kaabaAngle = _calcQibla(latLong.latitude, latLong.longitude);
      String? calculationMethodJson = sharedPreferences.getString(
        "selected_calculation_method",
      );
      CalculationParameters calculationMethod;
      if (calculationMethodJson != null) {
        calculationMethod = CalculationMethodParameters.fromEnum(
          CalculationMethodEnum.values.firstWhere(
            (element) => element.name == calculationMethodJson,
            orElse: () => CalculationMethodEnum.muslimWorldLeague,
          ),
        );
      } else {
        calculationMethod = CalculationMethodParameters.fromEnum(
          CalculationMethodEnum.muslimWorldLeague,
        );
      }
      String? madhab = sharedPreferences.getString("selected_madhab");
      Madhab madhabEnum;
      if (madhab != null) {
        madhabEnum = Madhab.values.firstWhere(
          (element) => element.name == madhab,
          orElse: () => Madhab.shafi,
        );
      } else {
        await sharedPreferences.setString("selected_madhab", Madhab.shafi.name);
        madhabEnum = Madhab.shafi;
      }

      calculationMethod.madhab = madhabEnum;

      return LocationQiblaPrayerDataState(
        latLon: latLong,
        kaabaAngle: kaabaAngle,
        calculationMethod: calculationMethod,
        madhab: madhabEnum,
      );
    }
  }
}
