import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_juz.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/quran_pages_info.dart";
import "package:al_quran_v3/src/core/utils/basic_functions.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/hafizi_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/indopak_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";

/// Data model representing Surah navigation info in the Mushaf.
class MushafSurahItem {
  final int surahNumber;
  final String arabicName;
  final String englishName;
  final String revelationType;
  final int versesCount;
  final int startPage;
  final int endPage;

  const MushafSurahItem({
    required this.surahNumber,
    required this.arabicName,
    required this.englishName,
    required this.revelationType,
    required this.versesCount,
    required this.startPage,
    required this.endPage,
  });
}

/// Data model representing Juz navigation info in the Mushaf.
class MushafJuzItem {
  final int juzNumber;
  final int startPage;
  final String firstVerseKey;
  final String lastVerseKey;
  final int versesCount;
  final String startSurahName;

  const MushafJuzItem({
    required this.juzNumber,
    required this.startPage,
    required this.firstVerseKey,
    required this.lastVerseKey,
    required this.versesCount,
    required this.startSurahName,
  });
}

/// Information about a specific Mushaf page.
class MushafPageDetails {
  final int pageNumber;
  final int surahNumber;
  final String surahArabicName;
  final String surahEnglishName;
  final int juzNumber;
  final int startAyah;
  final int endAyah;

  const MushafPageDetails({
    required this.pageNumber,
    required this.surahNumber,
    required this.surahArabicName,
    required this.surahEnglishName,
    required this.juzNumber,
    required this.startAyah,
    required this.endAyah,
  });
}

/// Utility helper for resolving Surah, Juz, and page metadata for KFGQPC 604-page Mushaf.
class MushafPageHelper {
  MushafPageHelper._();

  static const int totalPages = 604;

  /// Standard Madani 604-page Mushaf starting page for each Juz (1..30).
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
    582,
  ];

  /// Get Juz number (1 to 30) for a given page number (1 to 604).
  static int getJuzForPage(int page) {
    if (page < 1) return 1;
    if (page > totalPages) return 30;

    for (int i = juzStartPages.length - 1; i >= 0; i--) {
      if (page >= juzStartPages[i]) {
        return i + 1;
      }
    }
    return 1;
  }

  /// Get detailed info for a specific Mushaf page (1 to 604).
  static MushafPageDetails getPageDetails(int page) {
    final safePage = page.clamp(1, totalPages);
    final pageIndex = safePage - 1;

    int surahNumber = 1;
    int startAyah = 1;
    int endAyah = 7;

    if (pageIndex < quranPagesInfo.length) {
      final info = quranPagesInfo[pageIndex];
      surahNumber = info["sn"] ?? 1;
      startAyah = info["s"] ?? 1;
      endAyah = info["e"] ?? 7;
    }

    final surahIndex = (surahNumber - 1).clamp(0, 113);
    final surahArabic = surahIndex < canonicalSurahArabicNames.length
        ? canonicalSurahArabicNames[surahIndex]
        : "سورة $surahNumber";
    final surahEnglish = surahIndex < canonicalSurahTransliterations.length
        ? canonicalSurahTransliterations[surahIndex]
        : "Surah $surahNumber";

    final juzNumber = getJuzForPage(safePage);

    return MushafPageDetails(
      pageNumber: safePage,
      surahNumber: surahNumber,
      surahArabicName: surahArabic,
      surahEnglishName: surahEnglish,
      juzNumber: juzNumber,
      startAyah: startAyah,
      endAyah: endAyah,
    );
  }

  /// Retrieve full list of all 114 Surahs with start pages and details.
  static List<MushafSurahItem> getAllSurahs() {
    final List<MushafSurahItem> list = [];

    for (int i = 1; i <= 114; i++) {
      final meta = metaDataSurah[i.toString()];
      final surahIndex = i - 1;

      final arabicName = surahIndex < canonicalSurahArabicNames.length
          ? canonicalSurahArabicNames[surahIndex]
          : "سورة $i";
      final englishName = surahIndex < canonicalSurahTransliterations.length
          ? canonicalSurahTransliterations[surahIndex]
          : "Surah $i";

      int startPage = 1;
      int endPage = 1;

      if (meta != null && meta["pr"] != null) {
        final prParts = (meta["pr"] as String).split("-");
        startPage = int.tryParse(prParts.first) ?? 1;
        endPage = int.tryParse(prParts.last) ?? startPage;
      }

      list.add(
        MushafSurahItem(
          surahNumber: i,
          arabicName: arabicName,
          englishName: englishName,
          revelationType: meta?["rp"] ?? "makkah",
          versesCount: meta?["vc"] ?? 0,
          startPage: startPage,
          endPage: endPage,
        ),
      );
    }

    return list;
  }

  /// Retrieve full list of all 30 Juzs with start pages and details.
  static List<MushafJuzItem> getAllJuzs() {
    final List<MushafJuzItem> list = [];

    for (int i = 1; i <= 30; i++) {
      final meta = metaDataJuz[i.toString()];
      final startPage = juzStartPages[i - 1];

      final fvk = meta?["fvk"] as String? ?? "$i:1";
      final lvk = meta?["lvk"] as String? ?? "$i:1";
      final vc = meta?["vc"] as int? ?? 0;

      final startSurahNum = int.tryParse(fvk.split(":").first) ?? 1;
      final startSurahIndex = (startSurahNum - 1).clamp(0, 113);
      final startSurahName =
          startSurahIndex < canonicalSurahTransliterations.length
          ? canonicalSurahTransliterations[startSurahIndex]
          : "Surah $startSurahNum";

      list.add(
        MushafJuzItem(
          juzNumber: i,
          startPage: startPage,
          firstVerseKey: fvk,
          lastVerseKey: lvk,
          versesCount: vc,
          startSurahName: startSurahName,
        ),
      );
    }

    return list;
  }

  /// Computes the opening Surah number entering each page in `quran_pages.json`.
  ///
  /// For every page `i`, the opening Surah is the active Surah left at the end
  /// of page `i - 1`, ensuring multi-Surah pages tag their initial lines with
  /// the preceding Surah until a mid-page `surah_name` banner switches context.
  static List<int> computePageOpeningSurahNumbers(List<dynamic> pagesJson) {
    final List<int> result = List<int>.filled(pagesJson.length, 1);
    int activeSurah = 1;

    for (int p = 0; p < pagesJson.length; p++) {
      result[p] = activeSurah;
      final dynamic pageObj = pagesJson[p];
      if (pageObj is! Map) continue;
      final dynamic lines = pageObj["lines"];
      if (lines is! List) continue;
      for (final dynamic line in lines) {
        if (line is Map && line["line_type"] == "surah_name") {
          final dynamic sn = line["surah_number"];
          final int? parsed = sn is int ? sn : int.tryParse(sn?.toString() ?? "");
          if (parsed != null && parsed >= 1 && parsed <= 114) {
            activeSurah = parsed;
          }
        }
      }
    }

    return result;
  }

  /// Total pages for the given [type] (604 Uthmani/Madinah, 847 Indo-Pak, 610 Hafizi).
  static int totalPagesFor(MushafType type) {
    switch (type) {
      case MushafType.indopak:
        return IndopakMushafMetadata.totalPages;
      case MushafType.hafizi:
        return HafiziMushafMetadata.totalPages;
      case MushafType.madinah:
      case MushafType.uthmani:
        return totalPages;
    }
  }

  /// Juz number (1..30) for [page] in the given [type].
  static int getJuzForPageFor(int page, MushafType type) {
    switch (type) {
      case MushafType.indopak:
        return IndopakMushafMetadata.getJuzForPage(page);
      case MushafType.hafizi:
        return HafiziMushafMetadata.getJuzForPage(page);
      case MushafType.madinah:
      case MushafType.uthmani:
        return getJuzForPage(page);
    }
  }

  /// Page details for [page] in the given [type].
  static MushafPageDetails getPageDetailsFor(int page, MushafType type) {
    switch (type) {
      case MushafType.indopak:
        return IndopakMushafMetadata.getPageDetails(page);
      case MushafType.hafizi:
        return HafiziMushafMetadata.getPageDetails(page);
      case MushafType.madinah:
      case MushafType.uthmani:
        return getPageDetails(page);
    }
  }

  /// All 114 Surahs with start/end pages for [type].
  static List<MushafSurahItem> getAllSurahsFor(MushafType type) {
    switch (type) {
      case MushafType.indopak:
        return IndopakMushafMetadata.getAllSurahs();
      case MushafType.hafizi:
        return HafiziMushafMetadata.getAllSurahs();
      case MushafType.madinah:
      case MushafType.uthmani:
        return getAllSurahs();
    }
  }

  /// All 30 Juzs with start pages for [type].
  static List<MushafJuzItem> getAllJuzsFor(MushafType type) {
    switch (type) {
      case MushafType.indopak:
        return IndopakMushafMetadata.getAllJuzs();
      case MushafType.hafizi:
        return HafiziMushafMetadata.getAllJuzs();
      case MushafType.madinah:
      case MushafType.uthmani:
        return getAllJuzs();
    }
  }

  /// Resolves the page number for [ayahKey] (`surah:ayah`) in [type].
  static int getPageForAyahKey(String ayahKey, MushafType type) {
    switch (type) {
      case MushafType.indopak:
        return IndopakMushafMetadata.getPageForAyahKey(ayahKey);
      case MushafType.hafizi:
        return HafiziMushafMetadata.getPageForAyahKey(ayahKey);
      case MushafType.madinah:
      case MushafType.uthmani:
        return (getPageNumber(ayahKey) ?? 1).clamp(1, totalPages);
    }
  }

  /// Maps a page in [from] Mushaf layout to the closest equivalent page in [to].
  static int convertPageBetweenTypes(
    int page, {
    required MushafType from,
    required MushafType to,
  }) {
    if (from == to) return page.clamp(1, totalPagesFor(to));
    if ((from == MushafType.uthmani && to == MushafType.madinah) ||
        (from == MushafType.madinah && to == MushafType.uthmani)) {
      return page.clamp(1, totalPages);
    }
    final details = getPageDetailsFor(page, from);
    final String ayahKey =
        (from == MushafType.uthmani || from == MushafType.madinah)
        ? (convertAyahNumberToKey(details.startAyah) ??
              "${details.surahNumber}:1")
        : "${details.surahNumber}:${details.startAyah}";
    return getPageForAyahKey(ayahKey, to);
  }
}
