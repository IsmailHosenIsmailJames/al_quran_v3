import "package:al_quran_v3/src/features/mushaf/data/datasources/image_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class HafiziMushafDataSource extends ImageMushafDataSource {
  static const int totalPages = 610;

  HafiziMushafDataSource() : super(config: ImageMushafConfig.hafizi15Line);

  static String pageFilePath(String basePath, int page) {
    return ImageMushafDataSource.buildPageFilePath(
      basePath: basePath,
      page: page,
      totalPages: totalPages,
    );
  }
}
