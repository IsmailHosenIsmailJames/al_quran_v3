import "dart:async";

import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/word_by_word_function.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/tajweed_rules.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/utils/show_popup_word_function.dart";
import "package:flutter/gestures.dart";
import "package:material_ui/material_ui.dart";

class _WordToken {
  final String text;
  final String? ruleClass;
  const _WordToken(this.text, [this.ruleClass]);
}

const Map<String, Color> _lightTajweedColors = {
  GhunnahRule.key: GhunnahRule.lightColor,
  IdghamShafawiRule.key: IdghamShafawiRule.lightColor,
  IqlabRule.key: IqlabRule.lightColor,
  IkhafaShafawiRule.key: IkhafaShafawiRule.lightColor,
  QalqalahRule.key: QalqalahRule.lightColor,
  IdghamGhunnahRule.key: IdghamGhunnahRule.lightColor,
  IdghamWoGhunnahRule.key: IdghamWoGhunnahRule.lightColor,
  IkhafaRule.key: IkhafaRule.lightColor,
  MaddTabiiRule.key: MaddTabiiRule.lightColor,
  MaddLazimRule.key: MaddLazimRule.lightColor,
  MaddLeenRule.key: MaddLeenRule.lightColor,
  MaddWajibMuttasilRule.key: MaddWajibMuttasilRule.lightColor,
  MaddJaizMunfasilRule.key: MaddJaizMunfasilRule.lightColor,
  HamWaslRule.key: HamWaslRule.lightColor,
  LaamShamsiyahRule.key: LaamShamsiyahRule.lightColor,
  SlntRule.key: SlntRule.lightColor,
  IdghamMutajanisaynRule.key: IdghamMutajanisaynRule.lightColor,
  IdghamMutaqaribaynRule.key: IdghamMutaqaribaynRule.lightColor,
  CustomAlefMaksoraRule.key: CustomAlefMaksoraRule.lightColor,
};

const Map<String, Color> _darkTajweedColors = {
  GhunnahRule.key: GhunnahRule.darkColor,
  IdghamShafawiRule.key: IdghamShafawiRule.darkColor,
  IqlabRule.key: IqlabRule.darkColor,
  IkhafaShafawiRule.key: IkhafaShafawiRule.darkColor,
  QalqalahRule.key: QalqalahRule.darkColor,
  IdghamGhunnahRule.key: IdghamGhunnahRule.darkColor,
  IdghamWoGhunnahRule.key: IdghamWoGhunnahRule.darkColor,
  IkhafaRule.key: IkhafaRule.darkColor,
  MaddTabiiRule.key: MaddTabiiRule.darkColor,
  MaddLazimRule.key: MaddLazimRule.darkColor,
  MaddLeenRule.key: MaddLeenRule.darkColor,
  MaddWajibMuttasilRule.key: MaddWajibMuttasilRule.darkColor,
  MaddJaizMunfasilRule.key: MaddJaizMunfasilRule.darkColor,
  HamWaslRule.key: HamWaslRule.darkColor,
  LaamShamsiyahRule.key: LaamShamsiyahRule.darkColor,
  SlntRule.key: SlntRule.darkColor,
  IdghamMutajanisaynRule.key: IdghamMutajanisaynRule.darkColor,
  IdghamMutaqaribaynRule.key: IdghamMutaqaribaynRule.darkColor,
  CustomAlefMaksoraRule.key: CustomAlefMaksoraRule.darkColor,
};

/// Tracks [TapGestureRecognizer] instances across rebuilds and disposes them cleanly.
class TapGestureRecognizerPool {
  final List<TapGestureRecognizer> _recognizers = [];

  void reset() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  TapGestureRecognizer obtain(VoidCallback onTap) {
    final recognizer = TapGestureRecognizer()..onTap = onTap;
    _recognizers.add(recognizer);
    return recognizer;
  }

  void dispose() => reset();
}

Future<void> openWordPopupForAyah({
  required BuildContext context,
  required int surahNumber,
  required int ayahNumber,
  required int wordCount,
  required int tappedIndex,
}) async {
  if (wordCount <= 1) return;
  final List<String> wordsKey = List.generate(
    wordCount - 1,
    (index) => "$surahNumber:$ayahNumber:${index + 1}",
  );
  final int safeIndex = tappedIndex.clamp(0, wordsKey.length - 1);
  unawaited(AudioPlayerManager.playWord(wordsKey[safeIndex]));

  final wordByWordList =
      await WordByWordFunction.getAyahWordByWordData(
        "$surahNumber:$ayahNumber",
      ) ??
      [];
  if (!context.mounted) return;
  showPopupWordFunction(
    context: context,
    wordKeys: wordsKey,
    initWordIndex: safeIndex,
    wordByWordList: wordByWordList,
    autoPlayWord: false,
  );
}

// In-memory cache for parsed tokens of tajweed words to avoid repeated scanning
final Map<String, List<_WordToken>> _tokenCache = {};
final Map<String, String> _plainTextWordCache = {};

String? _extractRuleClass(String tagContent) {
  final int classIdx = tagContent.indexOf("class");
  if (classIdx == -1) return null;
  final int eqIdx = tagContent.indexOf("=", classIdx + 5);
  if (eqIdx == -1) return null;

  int i = eqIdx + 1;
  while (i < tagContent.length && tagContent[i] == " ") {
    i++;
  }
  if (i >= tagContent.length) return null;

  final String first = tagContent[i];
  if (first == '"' || first == "'") {
    final int endQuote = tagContent.indexOf(first, i + 1);
    return endQuote == -1
        ? tagContent.substring(i + 1)
        : tagContent.substring(i + 1, endQuote);
  }

  int end = i;
  while (end < tagContent.length &&
      tagContent[end] != " " &&
      tagContent[end] != ">") {
    end++;
  }
  return tagContent.substring(i, end);
}

List<_WordToken> _tokenizeTajweedWord(String rawWord) {
  final cached = _tokenCache[rawWord];
  if (cached != null) return cached;

  final String input = "$rawWord ";
  if (!input.contains("<")) {
    final tokens = [_WordToken(input)];
    _tokenCache[rawWord] = tokens;
    return tokens;
  }

  final List<_WordToken> tokens = [];
  final List<String?> ruleStack = [];
  int cursor = 0;

  while (cursor < input.length) {
    final int lt = input.indexOf("<", cursor);
    if (lt == -1) {
      final tail = input.substring(cursor);
      if (tail.isNotEmpty) {
        tokens.add(_WordToken(tail, ruleStack.isEmpty ? null : ruleStack.last));
      }
      break;
    }

    if (lt > cursor) {
      tokens.add(
        _WordToken(
          input.substring(cursor, lt),
          ruleStack.isEmpty ? null : ruleStack.last,
        ),
      );
    }

    final int gt = input.indexOf(">", lt + 1);
    if (gt == -1) {
      tokens.add(
        _WordToken(
          input.substring(lt),
          ruleStack.isEmpty ? null : ruleStack.last,
        ),
      );
      break;
    }

    final String tagBody = input.substring(lt + 1, gt).trim();
    if (tagBody.startsWith("/")) {
      if (tagBody.substring(1).trim().toLowerCase().startsWith("rule") &&
          ruleStack.isNotEmpty) {
        ruleStack.removeLast();
      }
    } else if (tagBody.toLowerCase().startsWith("rule")) {
      final String? ruleClass = _extractRuleClass(tagBody);
      if (!tagBody.endsWith("/")) {
        ruleStack.add(ruleClass ?? (ruleStack.isEmpty ? null : ruleStack.last));
      }
    }

    cursor = gt + 1;
  }

  _tokenCache[rawWord] = tokens;
  return tokens;
}

final RegExp _ayahEndDigitsPattern = RegExp(
  r"^[\u0660-\u0669\u06F0-\u06F90-9]+$",
);

/// Returns true when [rawWord] (after stripping any Tajweed tags) is an
/// end-of-ayah numeral token such as `١`, `٧٠`, or `<rule ...>١٣٠</rule>`.
bool isAyahEndToken(String rawWord) {
  final plain = getPlainTextAyahFromTajweedWords([rawWord]);
  return plain.isNotEmpty && _ayahEndDigitsPattern.hasMatch(plain);
}

TextSpan parseTajweedWord({
  required TextStyle baseStyle,
  required BuildContext context,
  required List<String> words,
  required int surahNumber,
  required int ayahNumber,
  required bool skipWordTap,
  required bool tajweedColorEnable,
  required dynamic wordIndex,
  GestureRecognizer? recognizer,
}) {
  final bool isLight = Theme.brightnessOf(context) == Brightness.light;
  final Map<String, Color> currentThemeColors = isLight
      ? _lightTajweedColors
      : _darkTajweedColors;

  final defaultColor =
      baseStyle.color ??
      Theme.of(context).textTheme.bodyMedium?.color ??
      (isLight ? Colors.black : Colors.white);

  final TextStyle processingStyle = baseStyle.copyWith(color: defaultColor);
  final int wIndex = wordIndex is int
      ? wordIndex
      : (int.tryParse(wordIndex.toString()) ?? 0);
  if (words.isEmpty || wIndex < 0 || wIndex >= words.length) {
    return const TextSpan();
  }
  final bool isLastWord = wIndex == words.length - 1;
  final String rawWord = words[wIndex];
  final bool isEndToken = isAyahEndToken(rawWord);

  GestureRecognizer? effectiveRecognizer;
  if (!skipWordTap && !isLastWord && words.length > 1) {
    effectiveRecognizer =
        recognizer ??
        (TapGestureRecognizer()
          ..onTap = () => openWordPopupForAyah(
            context: context,
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            wordCount: words.length,
            tappedIndex: wIndex,
          ));
  }

  if (!tajweedColorEnable) {
    return TextSpan(
      text: "${getPlainTextAyahFromTajweedWords([rawWord])} ",
      style: processingStyle.copyWith(
        fontFamily: isEndToken ? "QPC_Hafs" : null,
      ),
      recognizer: effectiveRecognizer,
    );
  }

  final tokens = _tokenizeTajweedWord(rawWord);
  final List<TextSpan> spans = tokens.map((token) {
    final Color color = token.ruleClass != null
        ? (currentThemeColors[token.ruleClass] ?? defaultColor)
        : defaultColor;
    return TextSpan(
      text: token.text,
      style: processingStyle.copyWith(
        color: color,
        fontFamily: isEndToken ? "QPC_Hafs" : null,
      ),
      recognizer: effectiveRecognizer,
    );
  }).toList();

  return TextSpan(children: spans, style: processingStyle);
}

String getPlainTextAyahFromTajweedWords(List<String> tajweedWords) {
  final List<String> plainWords = [];
  for (final String wordWithTajweed in tajweedWords) {
    final cached = _plainTextWordCache[wordWithTajweed];
    if (cached != null) {
      plainWords.add(cached);
      continue;
    }

    final tokens = _tokenizeTajweedWord(wordWithTajweed);
    final text = tokens.map((t) => t.text).join("").trim();
    _plainTextWordCache[wordWithTajweed] = text;
    plainWords.add(text);
  }

  return plainWords.join(" ").trim();
}
