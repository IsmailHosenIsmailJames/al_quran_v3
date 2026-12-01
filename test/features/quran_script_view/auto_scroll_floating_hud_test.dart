import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/auto_scroll/auto_scroll_floating_hud.dart";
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
    Hive.init("./test_hive_auto_scroll_hud");
    if (!Hive.isBoxOpen("user")) {
      await Hive.openBox("user");
    }
  });

  tearDownAll(() async {
    await Hive.close();
  });

  testWidgets(
    "AutoScrollFloatingHud renders without overflow on narrow 360px screen when paused by touch",
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final autoScrollCubit = AutoScrollCubit()
        ..activate(initialAyahKey: "2:282", initialIndex: 281)
        ..pauseByTouch();
      addTearDown(autoScrollCubit.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => ThemeCubit()),
            BlocProvider.value(value: autoScrollCubit),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  Positioned.fill(child: AutoScrollFloatingHud()),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text("Auto-Scroll"), findsOneWidget);
      expect(find.text("Paused"), findsOneWidget);
      expect(find.text("Ayah 2:282"), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    },
  );
}
