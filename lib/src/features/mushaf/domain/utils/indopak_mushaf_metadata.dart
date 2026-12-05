import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_juz.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_surah.dart";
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

  /// Get Juz number (1..30) for a given Indo-Pak page (1..847).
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

  /// Get starting Indo-Pak page for [surahNumber] (1..114).
  static int getSurahStartPage(int surahNumber) {
    final idx = (surahNumber - 1).clamp(0, surahStartPages.length - 1);
    return surahStartPages[idx];
  }

  /// Get ending Indo-Pak page for [surahNumber] (1..114).
  static int getSurahEndPage(int surahNumber) {
    final safeSurah = surahNumber.clamp(1, 114);
    final startPage = getSurahStartPage(safeSurah);
    if (safeSurah == 114) return totalPages;
    final nextStart = getSurahStartPage(safeSurah + 1);
    if (nextStart == startPage) return startPage;
    return (nextStart - 1).clamp(startPage, totalPages);
  }

  /// Get details for a specific Indo-Pak Mushaf page (1..847).
  static MushafPageDetails getPageDetails(int page) {
    final safePage = page.clamp(1, totalPages);

    // Find the first Surah starting on this page, or the ongoing Surah that
    // started on an earlier page.
    int surahNumber = 1;
    final exactMatchIdx = surahStartPages.indexOf(safePage);
    if (exactMatchIdx != -1) {
      surahNumber = exactMatchIdx + 1;
    } else {
      for (int i = surahStartPages.length - 1; i >= 0; i--) {
        if (surahStartPages[i] <= safePage) {
          surahNumber = i + 1;
          break;
        }
      }
    }

    final surahIndex = (surahNumber - 1).clamp(0, 113);
    final surahArabic = surahIndex < canonicalSurahArabicNames.length
        ? canonicalSurahArabicNames[surahIndex]
        : "سورة $surahNumber";
    final surahEnglish = surahIndex < canonicalSurahTransliterations.length
        ? canonicalSurahTransliterations[surahIndex]
        : "Surah $surahNumber";

    final meta = metaDataSurah[surahNumber.toString()];
    final int versesCount = (meta?["vc"] as int?) ?? 7;
    final int startPage = getSurahStartPage(surahNumber);
    final int endPage = getSurahEndPage(surahNumber);
    final int span = (endPage - startPage + 1).clamp(1, totalPages);

    int startAyah = 1;
    int endAyah = versesCount;
    if (safePage > startPage && span > 1) {
      final relStart = (safePage - startPage) / span;
      final relEnd = (safePage - startPage + 1) / span;
      startAyah = (1 + (relStart * versesCount).floor()).clamp(1, versesCount);
      endAyah = (1 + (relEnd * versesCount).floor()).clamp(
        startAyah,
        versesCount,
      );
    } else if (span > 1) {
      endAyah = (versesCount / span).ceil().clamp(1, versesCount);
    }

    return MushafPageDetails(
      pageNumber: safePage,
      surahNumber: surahNumber,
      surahArabicName: surahArabic,
      surahEnglishName: surahEnglish,
      juzNumber: getJuzForPage(safePage),
      startAyah: startAyah,
      endAyah: endAyah,
    );
  }

  /// Resolves the closest Indo-Pak Mushaf page (1..847) for an [ayahKey] (`surah:ayah`).
  static int getPageForAyahKey(String ayahKey) {
    final parts = ayahKey.split(":");
    final int surah = (int.tryParse(parts.first) ?? 1).clamp(1, 114);
    final int ayah = parts.length > 1 ? (int.tryParse(parts[1]) ?? 1) : 1;

    final int startPage = getSurahStartPage(surah);
    if (ayah <= 1) return startPage;

    // Check exact Juz start verse match first.
    for (int j = 1; j <= 30; j++) {
      final fvk = metaDataJuz[j.toString()]?["fvk"]?.toString();
      if (fvk == "$surah:$ayah") {
        return juzStartPages[j - 1];
      }
    }

    final int endPage = getSurahEndPage(surah);
    if (endPage <= startPage) return startPage;

    final meta = metaDataSurah[surah.toString()];
    final int versesCount = (meta?["vc"] as int?) ?? 1;
    if (versesCount <= 1) return startPage;

    // Constrain interpolation by Juz page bounds when this Surah spans Juzs.
    int lowBound = startPage;
    int highBound = endPage;
    for (int j = 1; j <= 30; j++) {
      final juzMeta = metaDataJuz[j.toString()];
      final vm = juzMeta?["vm"] as Map?;
      final range = vm?[surah.toString()]?.toString();
      if (range != null && range.contains("-")) {
        final rParts = range.split("-");
        final rStart = int.tryParse(rParts.first) ?? 0;
        final rEnd = int.tryParse(rParts.last) ?? 0;
        final jStart = juzStartPages[j - 1];
        final jEnd = j < 30 ? (juzStartPages[j] - 1) : totalPages;
        if (ayah >= rStart && ayah <= rEnd) {
          lowBound = lowBound > jStart ? lowBound : jStart;
          highBound = highBound < jEnd ? highBound : jEnd;
          final localSpan = (rEnd - rStart).clamp(1, versesCount);
          final frac = ((ayah - rStart) / localSpan).clamp(0.0, 1.0);
          return (lowBound + (frac * (highBound - lowBound)).round()).clamp(
            lowBound,
            highBound,
          );
        }
      }
    }

    final frac = ((ayah - 1) / (versesCount - 1)).clamp(0.0, 1.0);
    return (startPage + (frac * (endPage - startPage)).round()).clamp(
      startPage,
      endPage,
    );
  }

  /// Retrieve full list of all 114 Surahs with Indo-Pak start/end pages.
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

      list.add(
        MushafSurahItem(
          surahNumber: i,
          arabicName: arabicName,
          englishName: englishName,
          revelationType: meta?["rp"] ?? "makkah",
          versesCount: meta?["vc"] ?? 0,
          startPage: getSurahStartPage(i),
          endPage: getSurahEndPage(i),
        ),
      );
    }

    return list;
  }

  /// Retrieve full list of all 30 Juzs with Indo-Pak start pages.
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
}
