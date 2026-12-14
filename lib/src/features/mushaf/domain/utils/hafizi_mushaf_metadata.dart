import "package:al_quran_v3/src/features/mushaf/domain/utils/image_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";

/// Verified page, Surah, and Juz metadata for the 15-Line Hafizi Mushaf (610 pages).
class HafiziMushafMetadata {
  HafiziMushafMetadata._();

  static const int totalPages = 610;

  /// Starting 1-indexed page (1..610) for each Juz (1..30).
  static const List<int> juzStartPages = [
    1,
    22,
    42,
    62,
    82,
    102,
    122,
    142,
    162,
    182,
    202,
    222,
    242,
    262,
    282,
    302,
    322,
    342,
    362,
    382,
    402,
    422,
    442,
    462,
    482,
    502,
    522,
    542,
    562,
    586,
  ];

  /// Starting 1-indexed page (1..610) for each Surah (1..114).
  static const List<int> surahStartPages = [
    1,
    2,
    50,
    77,
    106,
    128,
    151,
    177,
    187,
    208,
    221,
    235,
    249,
    255,
    261,
    267,
    282,
    293,
    305,
    312,
    322,
    331,
    342,
    350,
    359,
    366,
    376,
    385,
    396,
    404,
    411,
    415,
    418,
    428,
    434,
    440,
    445,
    452,
    458,
    467,
    477,
    483,
    489,
    495,
    498,
    502,
    506,
    511,
    515,
    518,
    520,
    523,
    526,
    528,
    531,
    534,
    537,
    542,
    545,
    549,
    551,
    553,
    554,
    556,
    558,
    560,
    562,
    564,
    567,
    569,
    571,
    573,
    576,
    578,
    580,
    582,
    584,
    586,
    587,
    589,
    590,
    591,
    592,
    594,
    595,
    596,
    597,
    597,
    598,
    600,
    600,
    601,
    602,
    602,
    603,
    603,
    604,
    604,
    605,
    605,
    606,
    606,
    607,
    607,
    607,
    608,
    608,
    608,
    608,
    609,
    609,
    609,
    610,
    610,
  ];

  static const ImageMushafMetadata _resolver = ImageMushafMetadata(
    totalPages: totalPages,
    juzStartPages: juzStartPages,
    surahStartPages: surahStartPages,
  );

  static int getJuzForPage(int page) => _resolver.getJuzForPage(page);

  static int getSurahStartPage(int surahNumber) =>
      _resolver.getSurahStartPage(surahNumber);

  static int getSurahEndPage(int surahNumber) =>
      _resolver.getSurahEndPage(surahNumber);

  static MushafPageDetails getPageDetails(int page) =>
      _resolver.getPageDetails(page);

  static int getPageForAyahKey(String ayahKey) =>
      _resolver.getPageForAyahKey(ayahKey);

  static List<MushafSurahItem> getAllSurahs() => _resolver.getAllSurahs();

  static List<MushafJuzItem> getAllJuzs() => _resolver.getAllJuzs();
}
