import "dart:io";

import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/features/mushaf/domain/usecases/mushaf_usecases.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/kfgqpc_v4_layout_screen.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/screens/quran_script_view.dart";
import "package:flutter/foundation.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";

/// Opens either the downloaded 15-Line Mushaf (if preferred by the user and
/// supported on this platform) or [QuranScriptView] at the requested position.
Future<void> openQuranReader(
  BuildContext context, {
  required String startKey,
  required String endKey,
  String? toScrollKey,
  int? initialPage,
}) async {
  final bool preferMushaf =
      !kIsWeb &&
      !Platform.isLinux &&
      Hive.isBoxOpen("user") &&
      Hive.box("user").get(
            AyahByAyahInScrollInfoCubit.preferMushafViewKey,
            defaultValue: false,
          ) ==
          true;

  if (preferMushaf) {
    bool isMushafDownloaded = false;
    try {
      if (getIt.isRegistered<CheckMushafDownloadedUseCase>()) {
        isMushafDownloaded = await getIt<CheckMushafDownloadedUseCase>()();
      }
    } catch (_) {}

    if (isMushafDownloaded && context.mounted) {
      final int targetPage =
          initialPage ?? getPageNumber(toScrollKey ?? startKey) ?? 1;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => KfgqpcV4LayoutScreen(initialPage: targetPage),
        ),
      );
      return;
    }
  }

  if (!context.mounted) return;
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => QuranScriptView(
        startKey: startKey,
        endKey: endKey,
        toScrollKey: toScrollKey,
      ),
    ),
  );
}
