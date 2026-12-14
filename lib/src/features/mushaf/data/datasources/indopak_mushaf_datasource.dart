import "package:al_quran_v3/src/features/mushaf/data/datasources/image_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:injectable/injectable.dart";

typedef IndoPakDownloadCancelledException =
    ImageMushafDownloadCancelledException;

@lazySingleton
class IndoPakMushafDataSource extends ImageMushafDataSource {
  static const int totalPages = 847;
  static const String baseRemoteUrl =
      "https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev/mushaf/indopak";
  static const String offlineZipUrl = "$baseRemoteUrl/indopak_13line.zip";
  static const String previewImageUrl = "$baseRemoteUrl/preview_v2.webp";
  static const String folderName = "mushaf_indopak";
  static const String readyMarkerFile = ".indopak_ready";

  IndoPakMushafDataSource() : super(config: ImageMushafConfig.indoPak13Line);

  static String pageFilePath(String basePath, int page) {
    return ImageMushafDataSource.buildPageFilePath(
      basePath: basePath,
      page: page,
      totalPages: totalPages,
    );
  }
}
