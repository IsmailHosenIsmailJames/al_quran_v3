import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_loop_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/widgets/popup_ayah_range_selector.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeFunctions.initThemeFunction();
    Hive.init("./test_hive_ayah_range_selector");
    if (!Hive.isBoxOpen("user")) {
      await Hive.openBox("user");
    }
  });

  tearDownAll(() async {
    await Hive.close();
  });

  Widget buildTestApp({
    required int initialSurah,
    int? initialStartAyah,
    int? initialEndAyah,
    AudioLoopCubit? loopCubit,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => LanguageCubit(null)),
        loopCubit != null
            ? BlocProvider.value(value: loopCubit)
            : BlocProvider(create: (_) => AudioLoopCubit()),
        BlocProvider(create: (_) => ReciterCubit()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale("en"),
        home: Scaffold(
          body: AyahRangeSelectorSheet(
            initialSurah: initialSurah,
            initialStartAyah: initialStartAyah ?? 1,
            initialEndAyah: initialEndAyah,
          ),
        ),
      ),
    );
  }

  group("AyahRangeSelectorSheet Widget Tests", () {
    testWidgets(
      "Al-Fatihah (7 ayahs) hides First 10 & First 20 and renders without overflow at 360x780",
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(buildTestApp(initialSurah: 1));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text("Full Surah"), findsOneWidget);
        expect(find.text("First 5"), findsOneWidget);
        expect(find.text("First 10"), findsNothing);
        expect(find.text("First 20"), findsNothing);

        await tester.pumpWidget(const SizedBox());
        await tester.pump();
      },
    );

    testWidgets(
      "Al-Baqarah (286 ayahs) shows First 5, First 10 & First 20 and renders without overflow at 360x780",
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(buildTestApp(initialSurah: 2));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text("Full Surah"), findsOneWidget);
        expect(find.text("First 5"), findsOneWidget);
        expect(find.text("First 10"), findsOneWidget);
        expect(find.text("First 20"), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump();
      },
    );

    testWidgets(
      "Preserves active range when reopened mid-playback instead of overwriting From Ayah",
      (tester) async {
        final loopCubit = AudioLoopCubit();
        addTearDown(loopCubit.close);
        await loopCubit.setRange(
          startSurah: 1,
          startAyah: 2,
          endSurah: 1,
          endAyah: 7,
          repeatTargetCount: 5,
          repeatEachAyah: 2,
          pauseBetweenAyahsSeconds: 5,
        );

        await tester.pumpWidget(
          buildTestApp(
            initialSurah: 1,
            initialStartAyah: 4,
            loopCubit: loopCubit,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.textContaining("Ayah 2 – 7"), findsOneWidget);
        expect(
          find.text("6 verses selected out of 7"),
          findsOneWidget,
        );
        expect(
          find.text("6 verses • Each 2x • 5s pause • Loop 5x"),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox());
        await tester.pump();
      },
    );

    testWidgets(
      "Shows singular verse grammar when This Ayah is tapped",
      (tester) async {
        await tester.pumpWidget(
          buildTestApp(initialSurah: 1, initialStartAyah: 3),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text("This Ayah"));
        await tester.pumpAndSettle();
        await tester.tap(find.text("This Ayah"));
        await tester.pumpAndSettle();

        expect(find.textContaining("Ayah 3"), findsWidgets);
        expect(
          find.text("1 verse selected out of 7"),
          findsOneWidget,
        );
        expect(find.text("1 verse • Loop ∞"), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump();
      },
    );
  });
}
