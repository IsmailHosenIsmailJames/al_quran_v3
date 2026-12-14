import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/image_mushaf_screen.dart";
import "package:material_ui/material_ui.dart";

/// Main entry point for the offline Color Madinah Mushaf feature (604 pages).
class MadinahMushafScreen extends StatelessWidget {
  final int? initialPage;
  final bool autoDownload;

  const MadinahMushafScreen({
    super.key,
    this.initialPage,
    this.autoDownload = false,
  });

  @override
  Widget build(BuildContext context) {
    return ImageMushafScreen(
      config: ImageMushafConfig.madinahColor,
      initialPage: initialPage,
      autoDownload: autoDownload,
    );
  }
}
