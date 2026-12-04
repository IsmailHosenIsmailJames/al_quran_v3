import "package:al_quran_v3/src/features/quran_resources/data/utils/location_resources_function.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:injectable/injectable.dart";
import "package:material_ui/material_ui.dart";

part 'manual_location_selection_cubit.freezed.dart';

/// Strongly typed city entry parsed from the world-cities resource map.
class CityEntry {
  final String city;
  final String division;
  final String country;
  final double latitude;
  final double longitude;

  const CityEntry({
    required this.city,
    required this.division,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  /// Disambiguated subtitle combining division/state when it differs from city name.
  String get subtitleLabel {
    if (division.isNotEmpty &&
        division.toLowerCase() != city.toLowerCase()) {
      return "$division • $country";
    }
    return country;
  }

  /// Display name saved for Prayer/Qibla/Widget headers.
  String get fullDisplayName => "$city, $country";

  /// Parses numeric or string coordinate values safely.
  static double? parseCoordinate(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim());
    return double.tryParse(raw.toString().trim());
  }

  static CityEntry? fromRaw({
    required dynamic rawCity,
    required String division,
    required String country,
  }) {
    if (rawCity is! Map) return null;
    final cityName = rawCity["city"]?.toString().trim() ?? "";
    final lat = parseCoordinate(rawCity["lat"]);
    final lon = parseCoordinate(rawCity["lng"]);
    if (cityName.isEmpty || lat == null || lon == null) return null;
    return CityEntry(
      city: cityName,
      division: division.trim(),
      country: country.trim(),
      latitude: lat,
      longitude: lon,
    );
  }
}

@freezed
abstract class ManualLocationSelectionState
    with _$ManualLocationSelectionState {
  const factory ManualLocationSelectionState({
    @Default(0.0) double? downloadProgress,
    String? country,
    String? division,
    String? city,
    CityEntry? selectedCity,
    Map? locationData,
    @Default([]) List<String> countries,
    @Default([]) List<String> divisions,
    @Default([]) List<CityEntry> cityList,
    @Default([]) List<CityEntry> allCities,
    @Default(false) bool isLoading,
    @Default(false) bool isDownloading,
    @Default(false) bool isError,
    @Default(false) bool isSuccess,
  }) = _ManualLocationSelectionState;
}

@injectable
class ManualLocationSelectionCubit extends Cubit<ManualLocationSelectionState> {
  ManualLocationSelectionCubit() : super(const ManualLocationSelectionState());

  void changeData({
    double? downloadProgress,
    String? country,
    String? division,
    String? city,
    CityEntry? selectedCity,
    List<String>? countries,
    List<String>? divisions,
    List<CityEntry>? cityList,
    List<CityEntry>? allCities,
    Map? locationData,
    bool? isLoading,
    bool? isDownloading,
    bool? isError,
    bool? isSuccess,
  }) {
    emit(
      state.copyWith(
        downloadProgress: downloadProgress ?? state.downloadProgress,
        country: country ?? state.country,
        division: division ?? state.division,
        city: city ?? state.city,
        selectedCity: selectedCity ?? state.selectedCity,
        countries: countries ?? state.countries,
        divisions: divisions ?? state.divisions,
        locationData: locationData ?? state.locationData,
        cityList: cityList ?? state.cityList,
        allCities: allCities ?? state.allCities,
        isLoading: isLoading ?? state.isLoading,
        isDownloading: isDownloading ?? state.isDownloading,
        isError: isError ?? state.isError,
        isSuccess: isSuccess ?? state.isSuccess,
      ),
    );
  }

  void _commitLoadedData(Map data) {
    final countries = data.keys.map((k) => k.toString()).toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final indexed = <CityEntry>[];
    for (final countryName in countries) {
      final countryData = data[countryName];
      if (countryData is Map) {
        for (final adminEntry in countryData.entries) {
          final divisionName = adminEntry.key.toString();
          final rawCities = adminEntry.value;
          if (rawCities is List) {
            for (final rawCity in rawCities) {
              final entry = CityEntry.fromRaw(
                rawCity: rawCity,
                division: divisionName,
                country: countryName,
              );
              if (entry != null) {
                indexed.add(entry);
              }
            }
          }
        }
      }
    }

    emit(
      state.copyWith(
        locationData: data,
        countries: countries,
        allCities: indexed,
        isLoading: false,
        isDownloading: false,
        isSuccess: true,
        isError: false,
      ),
    );
  }

  /// Preloads locally cached city data without initiating any network request.
  Future<void> preloadLocalIfAvailable() async {
    if (state.locationData != null || state.isLoading) return;
    final data = await LocationResourcesFunction.loadLocalOnlyIfCached();
    if (!isClosed && data != null) {
      _commitLoadedData(data);
    }
  }

  Future<void> loadData([BuildContext? context]) async {
    if (state.locationData != null) return; // already loaded

    emit(
      state.copyWith(
        isLoading: true,
        isDownloading: false,
        isError: false,
        isSuccess: false,
      ),
    );
    Map? data = await LocationResourcesFunction.loadLocationResources();

    if (data == null) {
      if (!isClosed) {
        emit(state.copyWith(isDownloading: true));
      }
      final bool downloaded =
          await LocationResourcesFunction.downloadLocationResources(
            context: context,
          );
      if (downloaded) {
        data = await LocationResourcesFunction.loadLocationResources();
      }
    }

    if (isClosed) return;

    if (data != null) {
      _commitLoadedData(data);
    } else {
      emit(
        state.copyWith(
          isLoading: false,
          isDownloading: false,
          isSuccess: false,
          isError: true,
        ),
      );
    }
  }

  List<CityEntry> _citiesForCountry(
    String country, {
    String? divisionFilter,
  }) {
    final countryData = state.locationData?[country];
    if (countryData is! Map) return const [];

    final cities = <CityEntry>[];
    if (divisionFilter != null && divisionFilter.isNotEmpty) {
      final rawCities = countryData[divisionFilter];
      if (rawCities is List) {
        for (final rawCity in rawCities) {
          final entry = CityEntry.fromRaw(
            rawCity: rawCity,
            division: divisionFilter,
            country: country,
          );
          if (entry != null) cities.add(entry);
        }
      }
    } else {
      for (final adminEntry in countryData.entries) {
        final divisionName = adminEntry.key.toString();
        final rawCities = adminEntry.value;
        if (rawCities is List) {
          for (final rawCity in rawCities) {
            final entry = CityEntry.fromRaw(
              rawCity: rawCity,
              division: divisionName,
              country: country,
            );
            if (entry != null) cities.add(entry);
          }
        }
      }
    }

    cities.sort((a, b) {
      final byCity = a.city.toLowerCase().compareTo(b.city.toLowerCase());
      if (byCity != 0) return byCity;
      return a.division.toLowerCase().compareTo(b.division.toLowerCase());
    });
    return cities;
  }

  void selectCountry(String country) {
    if (state.locationData == null) return;

    final countryData = state.locationData![country];
    final divisions = <String>[];
    if (countryData is Map) {
      for (final key in countryData.keys) {
        final name = key.toString().trim();
        if (name.isNotEmpty) divisions.add(name);
      }
      divisions.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    }

    final cities = _citiesForCountry(country);

    // Explicitly reset division & city so stale selections from the previous country never linger.
    emit(
      state.copyWith(
        country: country,
        division: null,
        city: null,
        selectedCity: null,
        divisions: divisions,
        cityList: cities,
      ),
    );
  }

  void selectDivision(String? division) {
    final country = state.country;
    if (country == null || state.locationData == null) return;

    final cities = _citiesForCountry(country, divisionFilter: division);
    emit(
      state.copyWith(
        division: division,
        city: null,
        selectedCity: null,
        cityList: cities,
      ),
    );
  }

  void selectCityEntry(CityEntry entry) {
    if (state.locationData != null && state.country != entry.country) {
      selectCountry(entry.country);
    }
    emit(
      state.copyWith(
        country: entry.country,
        division: entry.division.isEmpty ? null : entry.division,
        city: entry.city,
        selectedCity: entry,
      ),
    );
  }

  void selectCity(String city) {
    final match = state.cityList.cast<CityEntry?>().firstWhere(
      (e) => e?.city.toLowerCase() == city.toLowerCase(),
      orElse: () => null,
    );
    emit(state.copyWith(city: city, selectedCity: match));
  }

  /// Fast global search across city, division/state, and country names.
  /// Prioritizes city prefix matches before substring and region matches.
  List<CityEntry> searchGlobalCities(String query, {int limit = 60}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return state.allCities.take(limit).toList();
    }

    final prefixMatches = <CityEntry>[];
    final cityContainsMatches = <CityEntry>[];
    final regionMatches = <CityEntry>[];

    for (final entry in state.allCities) {
      final cityLower = entry.city.toLowerCase();
      if (cityLower.startsWith(q)) {
        prefixMatches.add(entry);
      } else if (cityLower.contains(q)) {
        cityContainsMatches.add(entry);
      } else if (entry.division.toLowerCase().contains(q) ||
          entry.country.toLowerCase().contains(q)) {
        regionMatches.add(entry);
      }
      if (prefixMatches.length >= limit) break;
    }

    final combined = <CityEntry>[
      ...prefixMatches,
      ...cityContainsMatches,
      ...regionMatches,
    ];
    if (combined.length <= limit) return combined;
    return combined.sublist(0, limit);
  }
}
