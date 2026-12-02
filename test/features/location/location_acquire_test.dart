import "dart:io";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/localization/languages.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/location/presentation/cubit/location_data_qibla_data_cubit.dart";
import "package:al_quran_v3/src/features/location/presentation/cubit/manual_location_selection_cubit.dart";
import "package:al_quran_v3/src/features/location/presentation/models/lat_lon.dart";
import "package:al_quran_v3/src/features/location/presentation/screens/location_acquire_screen.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/background_notification_scheduler.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/location_resources_function.dart";
import "package:cupertino_ui/cupertino_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_localizations/flutter_localizations.dart"
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import "package:flutter_test/flutter_test.dart";
import "package:hive_ce/hive.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  final mockWorldCities = <String, dynamic>{
    "United States": {
      "California": [
        {"city": "Springfield", "lat": "34.05", "lng": "-118.24"},
        {"city": "San Jose", "lat": 37.3382, "lng": -121.8863},
      ],
      "Illinois": [
        {"city": "Springfield", "lat": "39.7817", "lng": "-89.6501"},
        {"city": "Chicago", "lat": "41.8781", "lng": "-87.6298"},
      ],
    },
    "Bangladesh": {
      "Dhaka": [
        {"city": "Dhaka", "lat": "23.8103", "lng": "90.4125"},
      ],
      "Chittagong": [
        {"city": "Chattogram", "lat": "22.3569", "lng": "91.7832"},
      ],
    },
  };

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp("hive_location_test_");
    Hive.init(tempDir.path);
    await Hive.openBox("user");
    await Hive.openBox("theme");
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeFunctions.initThemeFunction();
    await ReminderScheduler.init();
    LocationResourcesFunction.setCachedLocationDataForTest(mockWorldCities);
  });

  tearDown(() {
    LocationResourcesFunction.clearCache();
  });

  group("ManualLocationSelectionCubit Tests", () {
    test("loads sorted countries, preserves divisions, and resets city/division on country change", () async {
      final cubit = ManualLocationSelectionCubit();
      await cubit.loadData();

      expect(cubit.state.countries, equals(["Bangladesh", "United States"]));
      expect(cubit.state.allCities.length, equals(6));

      cubit.selectCountry("Bangladesh");
      expect(cubit.state.country, equals("Bangladesh"));
      expect(cubit.state.divisions, equals(["Chittagong", "Dhaka"]));
      expect(cubit.state.cityList.length, equals(2));

      cubit.selectCity("Dhaka");
      expect(cubit.state.city, equals("Dhaka"));
      expect(cubit.state.selectedCity?.division, equals("Dhaka"));

      // Switching country MUST clear previous country's city & division
      cubit.selectCountry("United States");
      expect(cubit.state.country, equals("United States"));
      expect(cubit.state.city, isNull);
      expect(cubit.state.selectedCity, isNull);
      expect(cubit.state.division, isNull);
      expect(cubit.state.divisions, equals(["California", "Illinois"]));
      expect(cubit.state.cityList.length, equals(4));

      // Selecting a division narrows cityList while keeping duplicate names clearly labeled
      cubit.selectDivision("Illinois");
      expect(cubit.state.division, equals("Illinois"));
      expect(cubit.state.cityList.map((e) => e.city), equals(["Chicago", "Springfield"]));
      expect(cubit.state.cityList.last.latitude, closeTo(39.7817, 0.001));

      // Clearing division shows all cities across divisions
      cubit.selectDivision(null);
      expect(cubit.state.cityList.length, equals(4));

      await cubit.close();
    });

    test("searchGlobalCities matches city, division, and country prefix-first", () async {
      final cubit = ManualLocationSelectionCubit();
      await cubit.loadData();

      final springfields = cubit.searchGlobalCities("Spring");
      expect(springfields.length, equals(2));
      expect(springfields.map((e) => e.division).toSet(), equals({"California", "Illinois"}));

      final illinoisCities = cubit.searchGlobalCities("Illinois");
      expect(illinoisCities.length, equals(2));

      expect(CityEntry.parseCoordinate(37.3382), closeTo(37.3382, 0.0001));
      expect(CityEntry.parseCoordinate(" 90.4125 "), closeTo(90.4125, 0.0001));
      expect(CityEntry.parseCoordinate("bad"), isNull);

      await cubit.close();
    });
  });

  group("LocationAcquire Widget Tests", () {
    Widget buildHarness({
      required LocationQiblaPrayerDataCubit locationCubit,
      bool backToPage = false,
      double width = 420,
      Locale locale = const Locale("en"),
    }) {
      final langInfo = usedAppLanguageMap.firstWhere(
        (l) => l.locale.languageCode == locale.languageCode,
        orElse: () => usedAppLanguageMap.first,
      );
      return MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => LanguageCubit(langInfo)),
          BlocProvider.value(value: locationCubit),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(size: Size(width, 820)),
            child: LocationAcquire(backToPage: backToPage),
          ),
        ),
      );
    }

    testWidgets("selecting Country -> Division -> City saves coordinates and cached city name", (tester) async {
      final locationCubit = LocationQiblaPrayerDataCubit();
      await locationCubit.saveLocationData(
        const LatLon(latitude: 51.5074, longitude: -0.1278),
        displayName: "London, UK",
      );

      await tester.pumpWidget(
        buildHarness(locationCubit: locationCubit, backToPage: true, width: 320),
      );
      await tester.pumpAndSettle();

      // Current location banner visible when backToPage == true
      expect(find.text("London, UK"), findsOneWidget);

      // Expand Manual Location card
      await tester.ensureVisible(find.text("Manual Location"));
      await tester.tap(find.text("Manual Location"));
      await tester.pumpAndSettle();

      // Global search button visible inside manual mode
      expect(find.text("Search for a city"), findsOneWidget);

      // Pick Country -> Bangladesh
      await tester.ensureVisible(find.text("Select Country"));
      await tester.tap(find.text("Select Country"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Bangladesh"));
      await tester.pumpAndSettle();

      // Pick City -> Dhaka
      await tester.ensureVisible(find.text("Select City"));
      await tester.tap(find.text("Select City"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Dhaka").first);
      await tester.pumpAndSettle();

      expect(locationCubit.state.latLon?.latitude, closeTo(23.8103, 0.001));
      expect(locationCubit.state.latLon?.longitude, closeTo(90.4125, 0.001));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString("user_location_name"), equals("Dhaka, Bangladesh"));

      await locationCubit.close();
    });

    testWidgets("Custom Coordinates form validates bounds and saves valid location", (tester) async {
      final locationCubit = LocationQiblaPrayerDataCubit();
      await tester.pumpWidget(buildHarness(locationCubit: locationCubit));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text("Custom Coordinates / Address"));
      await tester.tap(find.text("Custom Coordinates / Address"));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, "Lat (-90..90)"), "95");
      await tester.enterText(find.widgetWithText(TextField, "Lon (-180..180)"), "39.8262");
      await tester.ensureVisible(find.text("Save"));
      await tester.tap(find.text("Save"));
      await tester.pump();

      expect(find.text("Latitude must be between -90 and 90"), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, "Lat (-90..90)"), "21.4225");
      await tester.enterText(find.widgetWithText(TextField, "Lon (-180..180)"), "39.8262");
      await tester.enterText(find.widgetWithText(TextField, "Optional city / label"), "Makkah");
      await tester.tap(find.text("Save"));
      await tester.pumpAndSettle();

      expect(locationCubit.state.latLon?.latitude, closeTo(21.4225, 0.001));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString("user_location_name"), equals("Makkah"));

      await locationCubit.close();
    });

    testWidgets("Bengali locale renders localized custom card strings and Bengali coordinate digits", (tester) async {
      final locationCubit = LocationQiblaPrayerDataCubit();
      await locationCubit.saveLocationData(
        const LatLon(latitude: 24.27, longitude: 89.82),
        displayName: "Tangail, Bangladesh",
      );

      await tester.pumpWidget(
        buildHarness(
          locationCubit: locationCubit,
          backToPage: true,
          locale: const Locale("bn"),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("কাস্টম স্থানাঙ্ক / ঠিকানা"), findsOneWidget);
      expect(find.text("ঠিকানা খুঁজুন অথবা অক্ষাংশ ও দ্রাঘিমাংশ লিখুন"), findsOneWidget);
      expect(find.textContaining("২৪.২৭°"), findsOneWidget);
      expect(find.byIcon(Icons.edit_location_alt_outlined), findsOneWidget);
      expect(find.byIcon(Icons.public_rounded), findsOneWidget);

      await locationCubit.close();
    });
  });
}
