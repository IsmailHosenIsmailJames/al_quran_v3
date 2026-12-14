import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/image_mushaf_screen.dart";
import "package:material_ui/material_ui.dart";

/// Main entry point for the offline 15-Line Hafizi Mushaf feature (610 pages).
class HafiziMushafScreen extends StatelessWidget {
  final int? initialPage;
  final bool autoDownload;

  const HafiziMushafScreen({
    super.key,
    this.initialPage,
    this.autoDownload = false,
  });

  @override
  Widget build(BuildContext context) {
    return ImageMushafScreen(
      config: ImageMushafConfig.hafizi15Line,
      initialPage: initialPage,
      autoDownload: autoDownload,
    );
  }
}
