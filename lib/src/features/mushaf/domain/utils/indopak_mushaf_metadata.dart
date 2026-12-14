import "package:al_quran_v3/src/features/mushaf/domain/utils/image_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";

/// Verified page, Surah, and Juz metadata for the 13-Line Indo-Pak Taj Company Mushaf (847 pages).
class IndopakMushafMetadata {
  IndopakMushafMetadata._();

  static const int totalPages = 847;

  /// Starting 1-indexed page (1..847) for each Juz (1..30).
  static const List<int> juzStartPages = [
    1,
    28,
    56,
    84,
    112,
    140,
    168,
    196,
    224,
    252,
    280,
    308,
    336,
    364,
    392,
    420,
    448,
    476,
    504,
    532,
    558,
    586,
    612,
    640,
    666,
    696,
    726,
    756,
    786,
    818,
  ];

  /// Starting 1-indexed page (1..847) for each Surah (1..114).
  static const List<int> surahStartPages = [
    1,
    2,
    67,
    105,
    146,
    176,
    208,
    245,
    259,
    287,
    307,
    327,
    345,
    354,
    363,
    371,
    392,
    407,
    424,
    434,
    448,
    461,
    476,
    486,
    500,
    510,
    524,
    536,
    551,
    561,
    570,
    576,
    580,
    594,
    602,
    610,
    617,
    627,
    634,
    646,
    658,
    667,
    676,
    685,
    690,
    696,
    703,
    709,
    715,
    720,
    724,
    728,
    731,
    735,
    739,
    744,
    749,
    756,
    760,
    765,
    769,
    772,
    774,
    776,
    779,
    782,
    786,
    789,
    793,
    796,
    799,
    802,
    805,
    807,
    810,
    812,
    815,
    818,
    819,
    821,
    823,
    824,
    825,
    827,
    828,
    829,
    830,
    831,
    832,
    834,
    835,
    836,
    837,
    837,
    838,
    838,
    839,
    839,
    840,
    841,
    842,
    842,
    843,
    843,
    843,
    844,
    844,
    845,
    845,
    845,
    846,
    846,
    846,
    847,
  ];

  static const ImageMushafMetadata _resolver = ImageMushafMetadata(
    totalPages: totalPages,
    juzStartPages: juzStartPages,
    surahStartPages: surahStartPages,
  );

  /// Get Juz number (1..30) for a given Indo-Pak page (1..847).
  static int getJuzForPage(int page) => _resolver.getJuzForPage(page);

  /// Get starting Indo-Pak page for [surahNumber] (1..114).
  static int getSurahStartPage(int surahNumber) =>
      _resolver.getSurahStartPage(surahNumber);

  /// Get ending Indo-Pak page for [surahNumber] (1..114).
  static int getSurahEndPage(int surahNumber) =>
      _resolver.getSurahEndPage(surahNumber);

  /// Get details for a specific Indo-Pak Mushaf page (1..847).
  static MushafPageDetails getPageDetails(int page) =>
      _resolver.getPageDetails(page);

  /// Resolves the closest Indo-Pak Mushaf page (1..847) for an [ayahKey] (`surah:ayah`).
  static int getPageForAyahKey(String ayahKey) =>
      _resolver.getPageForAyahKey(ayahKey);

  /// Retrieve full list of all 114 Surahs with Indo-Pak start/end pages.
  static List<MushafSurahItem> getAllSurahs() => _resolver.getAllSurahs();

  /// Retrieve full list of all 30 Juzs with Indo-Pak start pages.
  static List<MushafJuzItem> getAllJuzs() => _resolver.getAllJuzs();
}
