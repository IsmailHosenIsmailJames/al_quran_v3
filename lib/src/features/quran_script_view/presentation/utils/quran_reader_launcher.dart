import "dart:io";

import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/indopak_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/usecases/mushaf_usecases.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/indopak_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/kfgqpc_v4_layout_screen.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/screens/quran_script_view.dart";
import "package:flutter/foundation.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";

/// Opens either the preferred Mushaf view (13-Line Indo-Pak or downloaded
/// 15-Line Uthmani) or [QuranScriptView] at the requested position.
Future<void> openQuranReader(
  BuildContext context, {
  required String startKey,
  required String endKey,
  String? toScrollKey,
  int? initialPage,
}) async {
  final bool preferMushaf =
      Hive.isBoxOpen("user") &&
      Hive.box("user").get(
            AyahByAyahInScrollInfoCubit.preferMushafViewKey,
            defaultValue: false,
          ) ==
          true;

  if (preferMushaf) {
    final mushafType = MushafTypePreference.getPreferredMushafType();
    if (mushafType == MushafType.indopak) {
      bool isIndoPakDownloaded = false;
      try {
        if (getIt.isRegistered<IndoPakMushafDataSource>()) {
          isIndoPakDownloaded = await getIt<IndoPakMushafDataSource>()
              .isMushafDownloaded();
        }
      } catch (_) {}

      if (isIndoPakDownloaded && context.mounted) {
        int targetPage = MushafPageHelper.getPageForAyahKey(
          toScrollKey ?? startKey,
          MushafType.indopak,
        );
        if (initialPage != null &&
            getIt.isRegistered<IndoPakMushafDataSource>()) {
          final savedPage = await getIt<IndoPakMushafDataSource>()
              .getLastReadPage();
          final savedDetails = IndopakMushafMetadata.getPageDetails(savedPage);
          final startSurah = int.tryParse(startKey.split(":").first) ?? 1;
          if (savedDetails.surahNumber == startSurah) {
            targetPage = savedPage;
          }
        }
        if (!context.mounted) return;
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => IndopakMushafScreen(initialPage: targetPage),
          ),
        );
        return;
      }
    }

    if (!kIsWeb && !Platform.isLinux) {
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
