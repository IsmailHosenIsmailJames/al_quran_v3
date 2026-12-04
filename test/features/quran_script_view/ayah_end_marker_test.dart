import "dart:io";

import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/localization/languages.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_script_function.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/script_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/tajweed_text_preser.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/script_view/ayah_end_marker.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/script_view/quran_page_script_widget.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const String hiveDirPath = "./test_hive_ayah_end_marker";

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeFunctions.initThemeFunction();
    Hive.init(hiveDirPath);
    if (!Hive.isBoxOpen("user")) {
      await Hive.openBox("user");
    }

    QuranScriptFunction.currentScript = QuranScriptType.uthmani;
    QuranScriptFunction.quranScriptMap = {
      "1": {
        "1": ["بِسۡمِ", "ٱللَّهِ", "١"],
        "7": ["صِرَٰطَ", "ٱلَّذِينَ", "٧"],
      },
      "2": {
        "286": ["لَا", "يُكَلِّفُ", "٢٨٦"],
      },
      "37": {
        "130": ["عَلَىٰٓ", "إِلۡ", '<rule class="madda_normal">يَاسِي</rule>نَ'],
      },
    };
  });

  tearDownAll(() async {
    await Hive.close();
    final dir = Directory(hiveDirPath);
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  group("formatLocalizedAyahNumber", () {
    test("formats digits according to app locale", () {
      expect(formatLocalizedAyahNumber(1, "en"), equals("1"));
      expect(formatLocalizedAyahNumber(70, "en"), equals("70"));
      expect(formatLocalizedAyahNumber(286, "en"), equals("286"));

      expect(formatLocalizedAyahNumber(1, "bn"), equals("১"));
      expect(formatLocalizedAyahNumber(70, "bn"), equals("৭০"));
      expect(formatLocalizedAyahNumber(286, "bn"), equals("২৮৬"));

      expect(formatLocalizedAyahNumber(1, "ar"), equals("١"));
      expect(formatLocalizedAyahNumber(70, "ar"), equals("٧٠"));
      expect(formatLocalizedAyahNumber(286, "ar"), equals("٢٨٦"));

      expect(formatLocalizedAyahNumber(1, "fa"), equals("۱"));
      expect(formatLocalizedAyahNumber(70, "fa"), equals("۷۰"));
      expect(formatLocalizedAyahNumber(286, "fa"), equals("۲۸۶"));

      expect(formatLocalizedAyahNumber(70, "zz_UNKNOWN"), equals("70"));
    });
  });

  group("isAyahEndToken", () {
    test("recognizes Arabic-Indic, Western, and tagged end tokens", () {
      expect(isAyahEndToken("١"), isTrue);
      expect(isAyahEndToken("٧٠"), isTrue);
      expect(isAyahEndToken("٢٨٦"), isTrue);
      expect(isAyahEndToken('<rule class="madda_normal">١٣٠</rule>'), isTrue);
      expect(isAyahEndToken('<span class="end">٧٠</span>'), isTrue);
      expect(isAyahEndToken("70"), isTrue);

      expect(isAyahEndToken("بِسْمِ"), isFalse);
      expect(isAyahEndToken('<rule class="madda_normal">يَاسِي</rule>نَ'), isFalse);
      expect(isAyahEndToken(""), isFalse);
    });
  });

  group("AyahEndMarker widget", () {
    testWidgets(
      "renders localized numeral from LanguageCubit and updates dynamically",
      (tester) async {
        final languageCubit = LanguageCubit(
          usedAppLanguageMap.firstWhere((e) => e.locale.languageCode == "en"),
        );

        await tester.pumpWidget(
          BlocProvider.value(
            value: languageCubit,
            child: const MaterialApp(
              home: Scaffold(
                body: Center(
                  child: AyahEndMarker(ayahNumber: 70, fontSize: 26),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text("70"), findsOneWidget);

        await languageCubit.changeLanguage(
          usedAppLanguageMap.firstWhere((e) => e.locale.languageCode == "bn"),
        );
        await tester.pumpAndSettle();
        expect(find.text("৭০"), findsOneWidget);

        await languageCubit.changeLanguage(
          usedAppLanguageMap.firstWhere((e) => e.locale.languageCode == "ar"),
        );
        await tester.pumpAndSettle();
        expect(find.text("٧٠"), findsOneWidget);

        await languageCubit.close();
      },
    );

    testWidgets(
      "renders cleanly across 1-3 digits, sizes, and themes without providers",
      (tester) async {
        for (final brightness in [Brightness.light, Brightness.dark]) {
          for (final fontSize in [18.0, 26.0, 48.0]) {
            for (final ayahNumber in [1, 70, 286]) {
              await tester.pumpWidget(
                MaterialApp(
                  theme: ThemeData(brightness: brightness),
                  home: Scaffold(
                    body: Center(
                      child: AyahEndMarker(
                        ayahNumber: ayahNumber,
                        fontSize: fontSize,
                        languageCodeOverride: "en",
                      ),
                    ),
                  ),
                ),
              );
              await tester.pump();
              expect(tester.takeException(), isNull);
              expect(find.text(ayahNumber.toString()), findsOneWidget);
            }
          }
        }
      },
    );
  });

  group("QuranScriptScriptView AyahEndMarker integration", () {
    Widget wrapWithProviders({
      required LanguageCubit languageCubit,
      required ThemeCubit themeCubit,
      required QuranViewCubit quranViewCubit,
      required Widget child,
    }) {
      return MultiBlocProvider(
        providers: [
          BlocProvider.value(value: languageCubit),
          BlocProvider.value(value: themeCubit),
          BlocProvider.value(value: quranViewCubit),
        ],
        child: MaterialApp(home: Scaffold(body: child)),
      );
    }

    testWidgets(
      "renders calligraphic AyahEndMarker for full ayah and hides on limitWord / wordIndex",
      (tester) async {
        final bnLang = usedAppLanguageMap.firstWhere(
          (e) => e.locale.languageCode == "bn",
        );
        final enLang = usedAppLanguageMap.firstWhere(
          (e) => e.locale.languageCode == "en",
        );
        final languageCubit = LanguageCubit(bnLang);
        final themeCubit = ThemeCubit();
        final quranViewCubit = QuranViewCubit();

        // 1. Full ayah -> shows AyahEndMarker with Bengali numeral "১"
        await tester.pumpWidget(
          wrapWithProviders(
            languageCubit: languageCubit,
            themeCubit: themeCubit,
            quranViewCubit: quranViewCubit,
            child: QuranScriptScriptView(
              scriptInfo: const ScriptInfo(
                surahNumber: 1,
                ayahNumber: 1,
                quranScriptType: QuranScriptType.uthmani,
                showWordHighlights: false,
              ),
              isUthmani: true,
              themeState: themeCubit.state,
              tajweedColorEnable: true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AyahEndMarker), findsOneWidget);
        expect(find.text("১"), findsOneWidget);

        // Switch to English -> shows "1"
        await languageCubit.changeLanguage(enLang);
        await tester.pumpAndSettle();
        expect(find.text("1"), findsOneWidget);

        // 2. Truncated ayah (limitWord: 1) -> does NOT show AyahEndMarker
        await tester.pumpWidget(
          wrapWithProviders(
            languageCubit: languageCubit,
            themeCubit: themeCubit,
            quranViewCubit: quranViewCubit,
            child: QuranScriptScriptView(
              scriptInfo: const ScriptInfo(
                surahNumber: 1,
                ayahNumber: 1,
                quranScriptType: QuranScriptType.uthmani,
                limitWord: 1,
                showWordHighlights: false,
              ),
              isUthmani: true,
              themeState: themeCubit.state,
              tajweedColorEnable: true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AyahEndMarker), findsNothing);

        // 3. Single-word mode (wordIndex: 0) -> does NOT show AyahEndMarker
        await tester.pumpWidget(
          wrapWithProviders(
            languageCubit: languageCubit,
            themeCubit: themeCubit,
            quranViewCubit: quranViewCubit,
            child: QuranScriptScriptView(
              scriptInfo: const ScriptInfo(
                surahNumber: 1,
                ayahNumber: 1,
                quranScriptType: QuranScriptType.uthmani,
                wordIndex: 0,
                showWordHighlights: false,
              ),
              isUthmani: true,
              themeState: themeCubit.state,
              tajweedColorEnable: true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AyahEndMarker), findsNothing);

        // 4. Ayah without trailing digit token (like Uthmani 37:130) -> appends AyahEndMarker
        await tester.pumpWidget(
          wrapWithProviders(
            languageCubit: languageCubit,
            themeCubit: themeCubit,
            quranViewCubit: quranViewCubit,
            child: QuranScriptScriptView(
              scriptInfo: const ScriptInfo(
                surahNumber: 37,
                ayahNumber: 130,
                quranScriptType: QuranScriptType.uthmani,
                showWordHighlights: false,
              ),
              isUthmani: true,
              themeState: themeCubit.state,
              tajweedColorEnable: true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AyahEndMarker), findsOneWidget);
        expect(find.text("130"), findsOneWidget);

        await languageCubit.close();
        await themeCubit.close();
        await quranViewCubit.close();
      },
    );
  });
}
