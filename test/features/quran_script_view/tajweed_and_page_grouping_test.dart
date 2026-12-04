import "package:al_quran_v3/src/features/quran_script_view/domain/utils/gen_ayahs_key.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/tajweed_rules.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/tajweed_text_preser.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_cubit.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group("Tajweed Fast Scanner & Plain Text Tests", () {
    test(
      "getPlainTextAyahFromTajweedWords strips nested rule and span tags cleanly",
      () {
        final words = <String>[
          'بِسْمِ',
          '<rule class="ham_wasl">ٱ</rule>للَّهِ',
          '<rule class="madda_normal"><rule class="ghunnah">إِنَّ</rule>ا</rule>',
          '<span class="end">١</span>',
        ];

        final plain = getPlainTextAyahFromTajweedWords(words);
        expect(plain, equals("بِسْمِ ٱللَّهِ إِنَّا ١"));
      },
    );

    testWidgets(
      "parseTajweedWord applies light and dark rule colors and handles plain fallback",
      (tester) async {
        late TextSpan lightSpan;
        late TextSpan darkSpan;
        late TextSpan disabledSpan;

        final words = <String>[
          '<rule class="ghunnah">إِنَّ</rule>',
          '١',
        ];

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light(),
            home: Builder(
              builder: (context) {
                lightSpan = parseTajweedWord(
                  baseStyle: const TextStyle(fontSize: 24, color: Colors.black),
                  context: context,
                  words: words,
                  surahNumber: 108,
                  ayahNumber: 1,
                  skipWordTap: true,
                  tajweedColorEnable: true,
                  wordIndex: 0,
                );
                disabledSpan = parseTajweedWord(
                  baseStyle: const TextStyle(fontSize: 24, color: Colors.black),
                  context: context,
                  words: words,
                  surahNumber: 108,
                  ayahNumber: 1,
                  skipWordTap: true,
                  tajweedColorEnable: false,
                  wordIndex: 0,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          MaterialApp(
            themeMode: ThemeMode.dark,
            darkTheme: ThemeData.dark(),
            home: Builder(
              builder: (context) {
                darkSpan = parseTajweedWord(
                  baseStyle: const TextStyle(fontSize: 24, color: Colors.white),
                  context: context,
                  words: words,
                  surahNumber: 108,
                  ayahNumber: 1,
                  skipWordTap: true,
                  tajweedColorEnable: true,
                  wordIndex: 0,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(lightSpan.children, isNotNull);
        expect(
          (lightSpan.children!.first as TextSpan).style?.color,
          equals(GhunnahRule.lightColor),
        );
        expect(
          (darkSpan.children!.first as TextSpan).style?.color,
          equals(GhunnahRule.darkColor),
        );
        expect(disabledSpan.text, equals("إِنَّ "));
      },
    );

    test("TapGestureRecognizerPool tracks and disposes recognizers", () {
      final pool = TapGestureRecognizerPool();
      final r1 = pool.obtain(() {});
      final r2 = pool.obtain(() {});
      expect(r1, isNotNull);
      expect(r2, isNotNull);
      pool.reset();
      pool.dispose();
    });
  });

  group("Page Grouping & AutoScroll Wakelock Tests", () {
    test(
      "groupAyahKeysByPage splits cleanly on Mushaf page boundaries without stealing next page first ayah",
      () {
        // Page 2 contains 2:1..2:5; Page 3 begins at 2:6
        final keys = getListOfAyahKeyExperimental(
          startAyahKey: "2:1",
          endAyahKey: "2:7",
        );
        final pages = groupAyahKeysByPage(keys);

        expect(pages.length, equals(2));
        expect(pages[0], equals(["2:1", "2:2", "2:3", "2:4", "2:5"]));
        expect(pages[1], equals(["2:6", "2:7"]));
      },
    );

    test("groupAyahKeysByPage splits cleanly across Surah boundaries", () {
      final keys = getListOfAyahKeyExperimental(
        startAyahKey: "112:1",
        endAyahKey: "114:6",
      );
      final pages = groupAyahKeysByPage(keys);

      expect(pages.length, equals(3));
      expect(pages[0], equals(["112:1", "112:2", "112:3", "112:4"]));
      expect(pages[1], equals(["113:1", "113:2", "113:3", "113:4", "113:5"]));
      expect(
        pages[2],
        equals(["114:1", "114:2", "114:3", "114:4", "114:5", "114:6"]),
      );
    });

    test(
      "AutoScrollCubit respects global keep_wake_lock preference on pause and deactivate",
      () async {
        Hive.init("./test_hive_tajweed_grouping");
        final box = await Hive.openBox("user");
        await box.put("keep_wake_lock", true);

        final cubit = AutoScrollCubit();
        cubit.activate(initialAyahKey: "2:1", initialIndex: 0);
        expect(cubit.state.isActive, isTrue);

        cubit.pause();
        expect(cubit.state.isPlaying, isFalse);

        cubit.deactivate();
        expect(cubit.state.isActive, isFalse);
        expect(box.get("keep_wake_lock"), isTrue);

        await cubit.close();
        await Hive.close();
      },
    );
  });
}
