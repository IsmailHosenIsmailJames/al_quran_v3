import "package:al_quran_v3/src/core/resources/quran_resources/quran_ayah_count.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";

List getListOfAyahKey({
  required String startAyahKey,
  required String endAyahKey,
}) {
  final List ayahKeysList = [];
  final int startSurahNumber = int.parse(startAyahKey.split(":")[0]);
  final int startAyahNumber = int.parse(startAyahKey.split(":")[1]);
  final int endSurahNumber = int.parse(endAyahKey.split(":")[0]);
  final int endAyahNumber = int.parse(endAyahKey.split(":")[1]);

  for (int surah = startSurahNumber; surah <= endSurahNumber; surah++) {
    int startAyah = 1;
    if (surah == startSurahNumber) startAyah = startAyahNumber;
    int endAyah = quranAyahCount[surah - 1];
    if (surah == endSurahNumber) {
      endAyah = endAyahNumber;
    }
    for (int ayah = startAyah; ayah <= endAyah; ayah++) {
      if (ayah == 1) {
        ayahKeysList.add(surah);
      }
      ayahKeysList.add("$surah:$ayah");
    }
  }
  return ayahKeysList;
}

List<String> getListOfAyahKeyExperimental({
  required String startAyahKey,
  required String endAyahKey,
}) {
  final List<String> ayahKeysList = [];
  final int startSurahNumber = int.parse(startAyahKey.split(":")[0]);
  final int startAyahNumber = int.parse(startAyahKey.split(":")[1]);
  final int endSurahNumber = int.parse(endAyahKey.split(":")[0]);
  final int endAyahNumber = int.parse(endAyahKey.split(":")[1]);

  for (int surah = startSurahNumber; surah <= endSurahNumber; surah++) {
    int startAyah = 1;
    if (surah == startSurahNumber) startAyah = startAyahNumber;
    int endAyah = quranAyahCount[surah - 1];
    if (surah == endSurahNumber) {
      endAyah = endAyahNumber;
    }
    for (int ayah = startAyah; ayah <= endAyah; ayah++) {
      ayahKeysList.add("$surah:$ayah");
    }
  }
  return ayahKeysList;
}

/// Groups a flat list of Ayah keys into Mushaf page chunks, splitting cleanly
/// on page boundaries and at the end of each Surah.
List<List<String>> groupAyahKeysByPage(List<String> ayahsList) {
  if (ayahsList.isEmpty) return [];

  final List<List<String>> pages = [];
  List<String> currentGroup = [];
  int lastPage = -1;

  for (final String ayahKey in ayahsList) {
    final int page = getPageNumber(ayahKey) ?? 0;
    if (currentGroup.isEmpty) {
      lastPage = page;
    } else if (page != lastPage) {
      pages.add(currentGroup);
      currentGroup = [];
      lastPage = page;
    }

    currentGroup.add(ayahKey);

    final int surahNum = int.tryParse(ayahKey.split(":").first) ?? 1;
    final int endAyah =
        (surahNum >= 1 && surahNum <= quranAyahCount.length)
        ? quranAyahCount[surahNum - 1]
        : 0;
    if (ayahKey == "$surahNum:$endAyah") {
      pages.add(currentGroup);
      currentGroup = [];
    }
  }

  if (currentGroup.isNotEmpty) {
    pages.add(currentGroup);
  }

  return pages;
}
