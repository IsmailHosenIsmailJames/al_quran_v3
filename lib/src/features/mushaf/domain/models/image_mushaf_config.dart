import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";

/// Declarative configuration for an archive-based offline Mushaf (e.g. the
/// 13-Line Indo-Pak Mushaf or future image/page Mushaf editions).
class ImageMushafConfig {
  final String id;
  final MushafType mushafType;
  final String baseRemoteUrl;
  final String offlineZipUrl;
  final String? fallbackZipUrl;
  final String previewImageUrl;
  final String folderName;
  final String zipFileName;
  final String readyMarkerFile;
  final String lastPagePrefsKey;
  final int totalPages;
  final String pagesSubdir;
  final String pageFileExtension;
  final String downloadTitle;
  final String readyNotificationBody;
  final String packageSizeLabel;
  final bool preserveOriginalColors;

  const ImageMushafConfig({
    required this.id,
    required this.mushafType,
    required this.baseRemoteUrl,
    required this.offlineZipUrl,
    this.fallbackZipUrl,
    required this.previewImageUrl,
    required this.folderName,
    required this.zipFileName,
    required this.readyMarkerFile,
    required this.lastPagePrefsKey,
    required this.totalPages,
    this.pagesSubdir = "pages",
    this.pageFileExtension = "webp",
    required this.downloadTitle,
    required this.readyNotificationBody,
    required this.packageSizeLabel,
    this.preserveOriginalColors = false,
  });

  static const String _indoPakBaseUrl =
      "https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev/mushaf/indopak";

  static const String _hafiziBaseUrl =
      "https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev/mushaf/hafizi";

  static const ImageMushafConfig indoPak13Line = ImageMushafConfig(
    id: "indopak",
    mushafType: MushafType.indopak,
    baseRemoteUrl: _indoPakBaseUrl,
    offlineZipUrl: "$_indoPakBaseUrl/indopak_13line.zip",
    previewImageUrl: "$_indoPakBaseUrl/preview_v2.webp",
    folderName: "mushaf_indopak",
    zipFileName: "indopak_13line.zip",
    readyMarkerFile: ".indopak_ready",
    lastPagePrefsKey: "indopak_mushaf_last_page",
    totalPages: 847,
    downloadTitle: "Indopak 13 Line",
    readyNotificationBody: "Indopak 13 Line Mushaf is ready for offline reading.",
    packageSizeLabel: "~42 MB",
  );

  static const ImageMushafConfig hafizi15Line = ImageMushafConfig(
    id: "hafizi",
    mushafType: MushafType.hafizi,
    baseRemoteUrl: _hafiziBaseUrl,
    offlineZipUrl: "$_hafiziBaseUrl/hafizi_15line.zip",
    previewImageUrl: "$_hafiziBaseUrl/preview_v2.webp",
    folderName: "mushaf_hafizi",
    zipFileName: "hafizi_15line.zip",
    readyMarkerFile: ".hafizi_ready",
    lastPagePrefsKey: "hafizi_mushaf_last_page",
    totalPages: 610,
    downloadTitle: "Indopak 15 Line",
    readyNotificationBody:
        "Indopak 15 Line Mushaf is ready for offline reading.",
    packageSizeLabel: "~60 MB",
  );

  static const String _madinahBaseUrl =
      "https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev/mushaf/madinah";

  static const ImageMushafConfig madinahColor = ImageMushafConfig(
    id: "madinah",
    mushafType: MushafType.madinah,
    baseRemoteUrl: _madinahBaseUrl,
    offlineZipUrl: "$_madinahBaseUrl/madinah_mushaf.zip",
    previewImageUrl: "$_madinahBaseUrl/preview.webp",
    folderName: "mushaf_madinah",
    zipFileName: "madinah_mushaf.zip",
    readyMarkerFile: ".madinah_ready",
    lastPagePrefsKey: "madinah_mushaf_last_page",
    totalPages: 604,
    downloadTitle: "Madinah Mushaf",
    readyNotificationBody: "Madinah Mushaf is ready for offline reading.",
    packageSizeLabel: "~115 MB",
    preserveOriginalColors: true,
  );

  static ImageMushafConfig? forType(MushafType type) {
    switch (type) {
      case MushafType.indopak:
        return indoPak13Line;
      case MushafType.hafizi:
        return hafizi15Line;
      case MushafType.madinah:
        return madinahColor;
      case MushafType.uthmani:
        return null;
    }
  }
}
