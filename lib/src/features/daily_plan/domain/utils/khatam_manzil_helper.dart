/// Metadata and helpers for the classic Sunnah 7-Manzil Quran division
/// used for completing a 7-day Khatam with reflection and measured recitation.
class ManzilInfo {
  final int number;
  final int startSurah;
  final int startAyah;
  final int endSurah;
  final int endAyah;
  final int startPage;
  final int endPage;
  final String startSurahName;
  final String endSurahName;

  const ManzilInfo({
    required this.number,
    required this.startSurah,
    required this.startAyah,
    required this.endSurah,
    required this.endAyah,
    required this.startPage,
    required this.endPage,
    required this.startSurahName,
    required this.endSurahName,
  });

  String get startKey => "$startSurah:$startAyah";
  String get endKey => "$endSurah:$endAyah";
  int get pageCount => (endPage - startPage + 1).clamp(1, 604);
}

class KhatamManzilHelper {
  KhatamManzilHelper._();

  static const int totalManzils = 7;

  /// Minimum recommended Khatam duration in days based on prophetic guidance
  /// (Sahih al-Bukhari 5052, Sahih Muslim 1159, Sunan Abi Dawud 1390 & 1394).
  static const int minRecommendedKhatamDays = 3;

  static const List<ManzilInfo> manzils = [
    ManzilInfo(
      number: 1,
      startSurah: 1,
      startAyah: 1,
      endSurah: 4,
      endAyah: 176,
      startPage: 1,
      endPage: 106,
      startSurahName: "Al-Fatihah",
      endSurahName: "An-Nisa",
    ),
    ManzilInfo(
      number: 2,
      startSurah: 5,
      startAyah: 1,
      endSurah: 9,
      endAyah: 129,
      startPage: 106,
      endPage: 207,
      startSurahName: "Al-Ma'idah",
      endSurahName: "At-Tawbah",
    ),
    ManzilInfo(
      number: 3,
      startSurah: 10,
      startAyah: 1,
      endSurah: 16,
      endAyah: 128,
      startPage: 208,
      endPage: 281,
      startSurahName: "Yunus",
      endSurahName: "An-Nahl",
    ),
    ManzilInfo(
      number: 4,
      startSurah: 17,
      startAyah: 1,
      endSurah: 25,
      endAyah: 77,
      startPage: 282,
      endPage: 366,
      startSurahName: "Al-Isra",
      endSurahName: "Al-Furqan",
    ),
    ManzilInfo(
      number: 5,
      startSurah: 26,
      startAyah: 1,
      endSurah: 36,
      endAyah: 83,
      startPage: 367,
      endPage: 445,
      startSurahName: "Ash-Shu'ara",
      endSurahName: "Ya-Sin",
    ),
    ManzilInfo(
      number: 6,
      startSurah: 37,
      startAyah: 1,
      endSurah: 49,
      endAyah: 18,
      startPage: 446,
      endPage: 517,
      startSurahName: "As-Saffat",
      endSurahName: "Al-Hujurat",
    ),
    ManzilInfo(
      number: 7,
      startSurah: 50,
      startAyah: 1,
      endSurah: 114,
      endAyah: 6,
      startPage: 518,
      endPage: 604,
      startSurahName: "Qaf",
      endSurahName: "An-Nas",
    ),
  ];

  static ManzilInfo getManzilForDay(int dayNumber) {
    final idx = (dayNumber - 1).clamp(0, manzils.length - 1);
    return manzils[idx];
  }

  static ManzilInfo getManzilForPage(int page) {
    final safePage = page.clamp(1, 604);
    for (final m in manzils) {
      if (safePage <= m.endPage) {
        return m;
      }
    }
    return manzils.last;
  }
}
