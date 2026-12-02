import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/features/location/presentation/models/lat_lon.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:geocoding/geocoding.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

AddressClass? address;
LatLon? _lastLatLon;
String? _lastLocaleKey;
Future<String>? _cachedFuture;

/// Primes the in-memory and persistent location display name cache
/// (e.g. when the user selects a city manually or enters a custom label).
Future<void> primeLocationNameCache({
  required LatLon latLon,
  required String displayName,
}) async {
  final trimmed = displayName.trim();
  if (trimmed.isEmpty) return;
  _lastLatLon = latLon;
  _cachedFuture = Future.value(trimmed);
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("user_location_name", trimmed);
  } catch (_) {}
}

Future<String> locationName(BuildContext context, LatLon latLon) {
  final localeKey = context.read<LanguageCubit>().state.locale.languageCode;
  if (_cachedFuture == null ||
      _lastLatLon?.latitude != latLon.latitude ||
      _lastLatLon?.longitude != latLon.longitude ||
      (_lastLocaleKey != null && _lastLocaleKey != localeKey)) {
    _lastLatLon = latLon;
    _lastLocaleKey = localeKey;
    _cachedFuture = _fetchLocationName(localeKey, latLon);
  }
  return _cachedFuture!;
}

Future<String> _fetchLocationName(String localeCode, LatLon latLon) async {
  try {
    final Geocoding geocoding = Geocoding(locale: Locale(localeCode));

    final placeMarks = await geocoding.placemarkFromCoordinates(
      latLon.latitude,
      latLon.longitude,
    );

    address = AddressClass();
    for (final placeMark in placeMarks) {
      address!.name = placeMark.name;
      address!.subThoroughfare = placeMark.subThoroughfare;
      address!.thoroughfare = placeMark.thoroughfare;
      address!.subLocality = placeMark.subLocality;
      address!.locality = placeMark.locality;
      address!.subAdministrativeArea = placeMark.subAdministrativeArea;
      address!.administrativeArea = placeMark.administrativeArea;
      address!.postalCode = placeMark.postalCode;
      address!.country = placeMark.country;
      address!.isoCountryCode = placeMark.isoCountryCode;
    }

    final shortCity = [
      address!.locality ??
          address!.subAdministrativeArea ??
          address!.administrativeArea ??
          address!.name,
      address!.country,
    ].where((e) => e != null && e.isNotEmpty).join(", ");
    if (shortCity.isNotEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("user_location_name", shortCity);
      } catch (_) {}
    }

    final resolved = [
      address!.name,
      address!.subThoroughfare,
      address!.thoroughfare,
      address!.subLocality,
      address!.locality,
      address!.subAdministrativeArea,
      address!.administrativeArea,
      address!.postalCode,
      address!.country,
      address!.isoCountryCode,
    ].where((e) => e != null && e.isNotEmpty).toSet().join(", ");

    if (resolved.isNotEmpty) return resolved;
  } catch (_) {}

  // Offline fallback: return the cached saved location name if available
  try {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString("user_location_name");
    if (saved != null && saved.trim().isNotEmpty) {
      return saved.trim();
    }
  } catch (_) {}

  return "${latLon.latitude.toStringAsFixed(2)}°, ${latLon.longitude.toStringAsFixed(2)}°";
}

class AddressClass {
  String? name;
  String? subThoroughfare;
  String? thoroughfare;
  String? subLocality;
  String? locality;
  String? subAdministrativeArea;
  String? administrativeArea;
  String? postalCode;
  String? country;
  String? isoCountryCode;

  AddressClass({
    this.name,
    this.subThoroughfare,
    this.thoroughfare,
    this.subLocality,
    this.locality,
    this.subAdministrativeArea,
    this.administrativeArea,
    this.postalCode,
    this.country,
    this.isoCountryCode,
  });
}
