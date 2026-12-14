import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/image_mushaf_screen.dart";
import "package:material_ui/material_ui.dart";

export "package:al_quran_v3/src/features/mushaf/presentation/screens/image_mushaf_screen.dart"
    show IndoPakPaperTheme;

/// Main entry point for the offline 13-Line Indo-Pak Mushaf feature (847 pages).
class IndopakMushafScreen extends StatelessWidget {
  final int? initialPage;
  final bool autoDownload;

  const IndopakMushafScreen({
    super.key,
    this.initialPage,
    this.autoDownload = false,
  });

  @override
  Widget build(BuildContext context) {
    return ImageMushafScreen(
      config: ImageMushafConfig.indoPak13Line,
      initialPage: initialPage,
      autoDownload: autoDownload,
    );
  }
}
