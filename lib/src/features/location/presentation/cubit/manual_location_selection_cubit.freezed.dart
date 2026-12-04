// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'manual_location_selection_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ManualLocationSelectionState {

 double? get downloadProgress; String? get country; String? get division; String? get city; CityEntry? get selectedCity; Map<dynamic, dynamic>? get locationData; List<String> get countries; List<String> get divisions; List<CityEntry> get cityList; List<CityEntry> get allCities; bool get isLoading; bool get isDownloading; bool get isError; bool get isSuccess;
/// Create a copy of ManualLocationSelectionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManualLocationSelectionStateCopyWith<ManualLocationSelectionState> get copyWith => _$ManualLocationSelectionStateCopyWithImpl<ManualLocationSelectionState>(this as ManualLocationSelectionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ManualLocationSelectionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManualLocationSelectionState&&(identical(other.downloadProgress, _this.downloadProgress) || other.downloadProgress == _this.downloadProgress)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.division, _this.division) || other.division == _this.division)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.selectedCity, _this.selectedCity) || other.selectedCity == _this.selectedCity)&&const DeepCollectionEquality().equals(other.locationData, _this.locationData)&&const DeepCollectionEquality().equals(other.countries, _this.countries)&&const DeepCollectionEquality().equals(other.divisions, _this.divisions)&&const DeepCollectionEquality().equals(other.cityList, _this.cityList)&&const DeepCollectionEquality().equals(other.allCities, _this.allCities)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.isDownloading, _this.isDownloading) || other.isDownloading == _this.isDownloading)&&(identical(other.isError, _this.isError) || other.isError == _this.isError)&&(identical(other.isSuccess, _this.isSuccess) || other.isSuccess == _this.isSuccess));
}


@override
int get hashCode {
  final _this = this as ManualLocationSelectionState;
  return Object.hash(runtimeType,_this.downloadProgress,_this.country,_this.division,_this.city,_this.selectedCity,const DeepCollectionEquality().hash(_this.locationData),const DeepCollectionEquality().hash(_this.countries),const DeepCollectionEquality().hash(_this.divisions),const DeepCollectionEquality().hash(_this.cityList),const DeepCollectionEquality().hash(_this.allCities),_this.isLoading,_this.isDownloading,_this.isError,_this.isSuccess);
}

@override
String toString() {
  final _this = this as ManualLocationSelectionState;
  return 'ManualLocationSelectionState(downloadProgress: ${_this.downloadProgress}, country: ${_this.country}, division: ${_this.division}, city: ${_this.city}, selectedCity: ${_this.selectedCity}, locationData: ${_this.locationData}, countries: ${_this.countries}, divisions: ${_this.divisions}, cityList: ${_this.cityList}, allCities: ${_this.allCities}, isLoading: ${_this.isLoading}, isDownloading: ${_this.isDownloading}, isError: ${_this.isError}, isSuccess: ${_this.isSuccess})';
}


}

/// @nodoc
abstract mixin class $ManualLocationSelectionStateCopyWith<$Res>  {
  factory $ManualLocationSelectionStateCopyWith(ManualLocationSelectionState value, $Res Function(ManualLocationSelectionState) _then) = _$ManualLocationSelectionStateCopyWithImpl;
@useResult
$Res call({
 double? downloadProgress, String? country, String? division, String? city, CityEntry? selectedCity, Map<dynamic, dynamic>? locationData, List<String> countries, List<String> divisions, List<CityEntry> cityList, List<CityEntry> allCities, bool isLoading, bool isDownloading, bool isError, bool isSuccess
});




}
/// @nodoc
class _$ManualLocationSelectionStateCopyWithImpl<$Res>
    implements $ManualLocationSelectionStateCopyWith<$Res> {
  _$ManualLocationSelectionStateCopyWithImpl(this._self, this._then);

  final ManualLocationSelectionState _self;
  final $Res Function(ManualLocationSelectionState) _then;

/// Create a copy of ManualLocationSelectionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? downloadProgress = freezed,Object? country = freezed,Object? division = freezed,Object? city = freezed,Object? selectedCity = freezed,Object? locationData = freezed,Object? countries = null,Object? divisions = null,Object? cityList = null,Object? allCities = null,Object? isLoading = null,Object? isDownloading = null,Object? isError = null,Object? isSuccess = null,}) {
  return _then(ManualLocationSelectionState(
downloadProgress: freezed == downloadProgress ? _self.downloadProgress : downloadProgress // ignore: cast_nullable_to_non_nullable
as double?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,division: freezed == division ? _self.division : division // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,selectedCity: freezed == selectedCity ? _self.selectedCity : selectedCity // ignore: cast_nullable_to_non_nullable
as CityEntry?,locationData: freezed == locationData ? _self.locationData : locationData // ignore: cast_nullable_to_non_nullable
as Map<dynamic, dynamic>?,countries: null == countries ? _self.countries : countries // ignore: cast_nullable_to_non_nullable
as List<String>,divisions: null == divisions ? _self.divisions : divisions // ignore: cast_nullable_to_non_nullable
as List<String>,cityList: null == cityList ? _self.cityList : cityList // ignore: cast_nullable_to_non_nullable
as List<CityEntry>,allCities: null == allCities ? _self.allCities : allCities // ignore: cast_nullable_to_non_nullable
as List<CityEntry>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isDownloading: null == isDownloading ? _self.isDownloading : isDownloading // ignore: cast_nullable_to_non_nullable
as bool,isError: null == isError ? _self.isError : isError // ignore: cast_nullable_to_non_nullable
as bool,isSuccess: null == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ManualLocationSelectionState].
extension ManualLocationSelectionStatePatterns on ManualLocationSelectionState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManualLocationSelectionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManualLocationSelectionState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManualLocationSelectionState value)  $default,){
final _that = this;
switch (_that) {
case _ManualLocationSelectionState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManualLocationSelectionState value)?  $default,){
final _that = this;
switch (_that) {
case _ManualLocationSelectionState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double? downloadProgress,  String? country,  String? division,  String? city,  CityEntry? selectedCity,  Map<dynamic, dynamic>? locationData,  List<String> countries,  List<String> divisions,  List<CityEntry> cityList,  List<CityEntry> allCities,  bool isLoading,  bool isDownloading,  bool isError,  bool isSuccess)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManualLocationSelectionState() when $default != null:
return $default(_that.downloadProgress,_that.country,_that.division,_that.city,_that.selectedCity,_that.locationData,_that.countries,_that.divisions,_that.cityList,_that.allCities,_that.isLoading,_that.isDownloading,_that.isError,_that.isSuccess);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double? downloadProgress,  String? country,  String? division,  String? city,  CityEntry? selectedCity,  Map<dynamic, dynamic>? locationData,  List<String> countries,  List<String> divisions,  List<CityEntry> cityList,  List<CityEntry> allCities,  bool isLoading,  bool isDownloading,  bool isError,  bool isSuccess)  $default,) {final _that = this;
switch (_that) {
case _ManualLocationSelectionState():
return $default(_that.downloadProgress,_that.country,_that.division,_that.city,_that.selectedCity,_that.locationData,_that.countries,_that.divisions,_that.cityList,_that.allCities,_that.isLoading,_that.isDownloading,_that.isError,_that.isSuccess);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double? downloadProgress,  String? country,  String? division,  String? city,  CityEntry? selectedCity,  Map<dynamic, dynamic>? locationData,  List<String> countries,  List<String> divisions,  List<CityEntry> cityList,  List<CityEntry> allCities,  bool isLoading,  bool isDownloading,  bool isError,  bool isSuccess)?  $default,) {final _that = this;
switch (_that) {
case _ManualLocationSelectionState() when $default != null:
return $default(_that.downloadProgress,_that.country,_that.division,_that.city,_that.selectedCity,_that.locationData,_that.countries,_that.divisions,_that.cityList,_that.allCities,_that.isLoading,_that.isDownloading,_that.isError,_that.isSuccess);case _:
  return null;

}
}

}

/// @nodoc


class _ManualLocationSelectionState implements ManualLocationSelectionState {
  const _ManualLocationSelectionState({this.downloadProgress = 0.0, this.country, this.division, this.city, this.selectedCity,  Map<dynamic, dynamic>? locationData,  List<String> countries = const [],  List<String> divisions = const [],  List<CityEntry> cityList = const [],  List<CityEntry> allCities = const [], this.isLoading = false, this.isDownloading = false, this.isError = false, this.isSuccess = false}): _locationData = locationData,_countries = countries,_divisions = divisions,_cityList = cityList,_allCities = allCities;
  

@override@JsonKey() final  double? downloadProgress;
@override final  String? country;
@override final  String? division;
@override final  String? city;
@override final  CityEntry? selectedCity;
 final  Map<dynamic, dynamic>? _locationData;
@override Map<dynamic, dynamic>? get locationData {
  final value = _locationData;
  if (value == null) return null;
  if (_locationData is EqualUnmodifiableMapView) return _locationData;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  List<String> _countries;
@override@JsonKey() List<String> get countries {
  if (_countries is EqualUnmodifiableListView) return _countries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_countries);
}

 final  List<String> _divisions;
@override@JsonKey() List<String> get divisions {
  if (_divisions is EqualUnmodifiableListView) return _divisions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_divisions);
}

 final  List<CityEntry> _cityList;
@override@JsonKey() List<CityEntry> get cityList {
  if (_cityList is EqualUnmodifiableListView) return _cityList;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cityList);
}

 final  List<CityEntry> _allCities;
@override@JsonKey() List<CityEntry> get allCities {
  if (_allCities is EqualUnmodifiableListView) return _allCities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_allCities);
}

@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isDownloading;
@override@JsonKey() final  bool isError;
@override@JsonKey() final  bool isSuccess;

/// Create a copy of ManualLocationSelectionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManualLocationSelectionStateCopyWith<_ManualLocationSelectionState> get copyWith => __$ManualLocationSelectionStateCopyWithImpl<_ManualLocationSelectionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManualLocationSelectionState&&(identical(other.downloadProgress, downloadProgress) || other.downloadProgress == downloadProgress)&&(identical(other.country, country) || other.country == country)&&(identical(other.division, division) || other.division == division)&&(identical(other.city, city) || other.city == city)&&(identical(other.selectedCity, selectedCity) || other.selectedCity == selectedCity)&&const DeepCollectionEquality().equals(other.locationData, _locationData)&&const DeepCollectionEquality().equals(other.countries, _countries)&&const DeepCollectionEquality().equals(other.divisions, _divisions)&&const DeepCollectionEquality().equals(other.cityList, _cityList)&&const DeepCollectionEquality().equals(other.allCities, _allCities)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isDownloading, isDownloading) || other.isDownloading == isDownloading)&&(identical(other.isError, isError) || other.isError == isError)&&(identical(other.isSuccess, isSuccess) || other.isSuccess == isSuccess));
}


@override
int get hashCode {
    return Object.hash(runtimeType,downloadProgress,country,division,city,selectedCity,const DeepCollectionEquality().hash(_locationData),const DeepCollectionEquality().hash(_countries),const DeepCollectionEquality().hash(_divisions),const DeepCollectionEquality().hash(_cityList),const DeepCollectionEquality().hash(_allCities),isLoading,isDownloading,isError,isSuccess);
}

@override
String toString() {
    return 'ManualLocationSelectionState(downloadProgress: $downloadProgress, country: $country, division: $division, city: $city, selectedCity: $selectedCity, locationData: $locationData, countries: $countries, divisions: $divisions, cityList: $cityList, allCities: $allCities, isLoading: $isLoading, isDownloading: $isDownloading, isError: $isError, isSuccess: $isSuccess)';
}


}

/// @nodoc
abstract mixin class _$ManualLocationSelectionStateCopyWith<$Res> implements $ManualLocationSelectionStateCopyWith<$Res> {
  factory _$ManualLocationSelectionStateCopyWith(_ManualLocationSelectionState value, $Res Function(_ManualLocationSelectionState) _then) = __$ManualLocationSelectionStateCopyWithImpl;
@override @useResult
$Res call({
 double? downloadProgress, String? country, String? division, String? city, CityEntry? selectedCity, Map<dynamic, dynamic>? locationData, List<String> countries, List<String> divisions, List<CityEntry> cityList, List<CityEntry> allCities, bool isLoading, bool isDownloading, bool isError, bool isSuccess
});




}
/// @nodoc
class __$ManualLocationSelectionStateCopyWithImpl<$Res>
    implements _$ManualLocationSelectionStateCopyWith<$Res> {
  __$ManualLocationSelectionStateCopyWithImpl(this._self, this._then);

  final _ManualLocationSelectionState _self;
  final $Res Function(_ManualLocationSelectionState) _then;

/// Create a copy of ManualLocationSelectionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? downloadProgress = freezed,Object? country = freezed,Object? division = freezed,Object? city = freezed,Object? selectedCity = freezed,Object? locationData = freezed,Object? countries = null,Object? divisions = null,Object? cityList = null,Object? allCities = null,Object? isLoading = null,Object? isDownloading = null,Object? isError = null,Object? isSuccess = null,}) {
  return _then(_ManualLocationSelectionState(
downloadProgress: freezed == downloadProgress ? _self.downloadProgress : downloadProgress // ignore: cast_nullable_to_non_nullable
as double?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,division: freezed == division ? _self.division : division // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,selectedCity: freezed == selectedCity ? _self.selectedCity : selectedCity // ignore: cast_nullable_to_non_nullable
as CityEntry?,locationData: freezed == locationData ? _self._locationData : locationData // ignore: cast_nullable_to_non_nullable
as Map<dynamic, dynamic>?,countries: null == countries ? _self._countries : countries // ignore: cast_nullable_to_non_nullable
as List<String>,divisions: null == divisions ? _self._divisions : divisions // ignore: cast_nullable_to_non_nullable
as List<String>,cityList: null == cityList ? _self._cityList : cityList // ignore: cast_nullable_to_non_nullable
as List<CityEntry>,allCities: null == allCities ? _self._allCities : allCities // ignore: cast_nullable_to_non_nullable
as List<CityEntry>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isDownloading: null == isDownloading ? _self.isDownloading : isDownloading // ignore: cast_nullable_to_non_nullable
as bool,isError: null == isError ? _self.isError : isError // ignore: cast_nullable_to_non_nullable
as bool,isSuccess: null == isSuccess ? _self.isSuccess : isSuccess // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
