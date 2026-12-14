import "dart:async";

import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_surah.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/words/show_popup_of_word.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:material_ui/material_ui.dart";

void showPopupWordFunction({
  required BuildContext context,
  required List<String> wordKeys,
  required int initWordIndex,
  required List wordByWordList,
  bool autoPlayWord = true,
}) {
  if (wordKeys.isEmpty) return;
  final int safeIndex = initWordIndex.clamp(0, wordKeys.length - 1);
  if (autoPlayWord) {
    unawaited(AudioPlayerManager.playWord(wordKeys[safeIndex]));
  }
  final surahMeta = metaDataSurah[wordKeys.first.split(":").first];
  if (surahMeta == null) return;
  final SurahInfoModel surahInfoModel = SurahInfoModel.fromMap(surahMeta);
  showModalBottomSheet(
    context: context,
    builder: (context) => ShowPopupOfWord(
      wordKeys: wordKeys,
      initWordIndex: safeIndex,
      surahInfoModel: surahInfoModel,
      wordByWord: wordByWordList,
    ),
  );
}
