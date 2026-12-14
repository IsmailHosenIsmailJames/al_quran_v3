import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/hafizi_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/image_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/indopak_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/madinah_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/usecases/mushaf_usecases.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/hafizi_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/kfgqpc_v4_layout_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/madinah_mushaf_screen.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/screens/quran_script_view.dart";
import "package:flutter/foundation.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";

/// Opens either the preferred Mushaf view (13-Line Indo-Pak, 15-Line Hafizi,
/// or downloaded 15-Line Uthmani) or [QuranScriptView] at the requested position.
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
    if (mushafType == MushafType.indopak ||
        mushafType == MushafType.hafizi ||
        mushafType == MushafType.madinah) {
      final ImageMushafDataSource? imageDs = switch (mushafType) {
        MushafType.hafizi =>
          getIt.isRegistered<HafiziMushafDataSource>()
              ? getIt<HafiziMushafDataSource>()
              : null,
        MushafType.madinah =>
          getIt.isRegistered<MadinahMushafDataSource>()
              ? getIt<MadinahMushafDataSource>()
              : null,
        MushafType.indopak =>
          getIt.isRegistered<IndoPakMushafDataSource>()
              ? getIt<IndoPakMushafDataSource>()
              : null,
        MushafType.uthmani => null,
      };

      bool isImageMushafDownloaded = false;
      try {
        if (imageDs != null) {
          isImageMushafDownloaded = await imageDs.isMushafDownloaded();
        }
      } catch (_) {}

      if (isImageMushafDownloaded && imageDs != null && context.mounted) {
        int targetPage = MushafPageHelper.getPageForAyahKey(
          toScrollKey ?? startKey,
          mushafType,
        );
        if (initialPage != null) {
          final savedPage = await imageDs.getLastReadPage();
          final savedDetails = MushafPageHelper.getPageDetailsFor(
            savedPage,
            mushafType,
          );
          final startSurah = int.tryParse(startKey.split(":").first) ?? 1;
          if (savedDetails.surahNumber == startSurah) {
            targetPage = savedPage;
          }
        }
        if (!context.mounted) return;
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => switch (mushafType) {
              MushafType.hafizi => HafiziMushafScreen(initialPage: targetPage),
              MushafType.madinah => MadinahMushafScreen(
                initialPage: targetPage,
              ),
              MushafType.indopak ||
              MushafType.uthmani => IndopakMushafScreen(
                initialPage: targetPage,
              ),
            },
          ),
        );
        return;
      }
    }

    if (!kIsWeb) {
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
