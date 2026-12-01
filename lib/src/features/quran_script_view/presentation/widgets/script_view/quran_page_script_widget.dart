import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_script_function.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/script_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/tajweed_text_preser.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/script_view/active_word_highlight_builder.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/script_view/ayah_end_marker.dart";
import "package:flutter/gestures.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:material_ui/material_ui.dart";

class QuranScriptScriptView extends StatefulWidget {
  final bool isUthmani;
  final ScriptInfo scriptInfo;
  final ThemeState themeState;
  final bool tajweedColorEnable;
  final bool? showBottomsheetOnTap;

  const QuranScriptScriptView({
    super.key,
    required this.scriptInfo,
    required this.isUthmani,
    required this.themeState,
    required this.tajweedColorEnable,
    this.showBottomsheetOnTap,
  });

  @override
  State<QuranScriptScriptView> createState() => _QuranScriptScriptViewState();
}

class _QuranScriptScriptViewState extends State<QuranScriptScriptView> {
  final TapGestureRecognizerPool _recognizerPool = TapGestureRecognizerPool();

  @override
  void dispose() {
    _recognizerPool.dispose();
    super.dispose();
  }

  GestureRecognizer? _recognizerForWord({
    required bool skipTap,
    required int index,
    required List<String> words,
    required bool isTruncated,
  }) {
    if (skipTap ||
        (!isTruncated && words.length <= 1) ||
        isAyahEndToken(words[index])) {
      return null;
    }
    return _recognizerPool.obtain(
      () => openWordPopupForAyah(
        context: context,
        surahNumber: widget.scriptInfo.surahNumber,
        ayahNumber: widget.scriptInfo.ayahNumber,
        wordCount: words.length,
        tappedIndex: index,
      ),
    );
  }

  Widget _buildAyahRichText({
    required List<String> words,
    required TextStyle quranStyle,
    required bool skipTap,
    required bool isTruncated,
    String? activeWordKey,
    required String ayahKey,
  }) {
    _recognizerPool.reset();
    final double effectiveFontSize = quranStyle.fontSize ?? 24;
    final List<InlineSpan> spans = [];
    bool hasEndMarker = false;

    for (int index = 0; index < words.length; index++) {
      final String rawWord = words[index];
      if (!isTruncated && isAyahEndToken(rawWord)) {
        hasEndMarker = true;
        spans.add(
          buildAyahEndMarkerSpan(
            ayahNumber: widget.scriptInfo.ayahNumber,
            fontSize: effectiveFontSize,
            textColor: widget.scriptInfo.textStyle?.color,
            accentColor: widget.themeState.primary,
          ),
        );
        continue;
      }

      final bool willHighlight =
          activeWordKey != null && activeWordKey == "$ayahKey:${index + 1}";

      spans.add(
        parseTajweedWord(
          wordIndex: index,
          words: words,
          baseStyle: quranStyle.copyWith(
            backgroundColor: willHighlight
                ? widget.themeState.primaryShade200
                : null,
          ),
          context: context,
          surahNumber: widget.scriptInfo.surahNumber,
          ayahNumber: widget.scriptInfo.ayahNumber,
          skipWordTap: skipTap,
          tajweedColorEnable: widget.tajweedColorEnable,
          recognizer: _recognizerForWord(
            skipTap: skipTap,
            index: index,
            words: words,
            isTruncated: isTruncated,
          ),
        ),
      );
    }

    if (!isTruncated && !hasEndMarker && words.isNotEmpty) {
      spans.add(
        buildAyahEndMarkerSpan(
          ayahNumber: widget.scriptInfo.ayahNumber,
          fontSize: effectiveFontSize,
          textColor: widget.scriptInfo.textStyle?.color,
          accentColor: widget.themeState.primary,
        ),
      );
    }

    return Text.rich(
      style: quranStyle,
      textDirection: TextDirection.rtl,
      textAlign: widget.scriptInfo.textAlign,
      TextSpan(children: spans),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quranViewState = context.watch<QuranViewCubit>().state;
    final List<String> fullWords = QuranScriptFunction.getWordListOfAyah(
      widget.isUthmani ? QuranScriptType.uthmani : QuranScriptType.indopak,
      widget.scriptInfo.surahNumber.toString(),
      widget.scriptInfo.ayahNumber.toString(),
      circleJojom: quranViewState.circleJojom,
    );
    final bool isTruncated =
        widget.scriptInfo.limitWord != null &&
        widget.scriptInfo.limitWord! < fullWords.length;
    final List<String> words = isTruncated
        ? fullWords.sublist(0, widget.scriptInfo.limitWord!)
        : fullWords;

    final TextStyle quranStyle = TextStyle(
      fontSize: widget.scriptInfo.textStyle?.fontSize ?? 24,
      height: widget.scriptInfo.textStyle?.height ?? 2,
      fontFamily: widget.isUthmani
          ? quranViewState.uthmaniFontName
          : quranViewState.indopakFontName,
      letterSpacing: 0,
    );

    final bool skipTap = widget.showBottomsheetOnTap != null
        ? !widget.showBottomsheetOnTap!
        : (widget.scriptInfo.skipWordTap ?? false);

    if (widget.scriptInfo.wordIndex != null) {
      _recognizerPool.reset();
      final int wIdx = widget.scriptInfo.wordIndex is int
          ? widget.scriptInfo.wordIndex as int
          : (int.tryParse(widget.scriptInfo.wordIndex.toString()) ?? 0);
      return Text.rich(
        style: quranStyle,
        textDirection: TextDirection.rtl,
        textAlign: widget.scriptInfo.textAlign,
        parseTajweedWord(
          wordIndex: wIdx,
          words: words,
          baseStyle: quranStyle,
          context: context,
          surahNumber: widget.scriptInfo.surahNumber,
          ayahNumber: widget.scriptInfo.ayahNumber,
          skipWordTap: skipTap,
          tajweedColorEnable: widget.tajweedColorEnable,
          recognizer: (wIdx >= 0 && wIdx < words.length)
              ? _recognizerForWord(
                  skipTap: skipTap,
                  index: wIdx,
                  words: words,
                  isTruncated: isTruncated,
                )
              : null,
        ),
      );
    }

    final String ayahKey =
        "${widget.scriptInfo.surahNumber}:${widget.scriptInfo.ayahNumber}";

    if (widget.scriptInfo.forImage == true ||
        widget.scriptInfo.showWordHighlights == false ||
        !quranViewState.enableWordByWordHighlight) {
      return _buildAyahRichText(
        words: words,
        quranStyle: quranStyle,
        skipTap: skipTap,
        isTruncated: isTruncated,
        ayahKey: ayahKey,
      );
    }

    return ActiveWordHighlightBuilder(
      ayahKey: ayahKey,
      trackActiveAyah: false,
      enableWordHighlight: quranViewState.enableWordByWordHighlight,
      builder: (context, activeAyahKey, activeWordKey) {
        return _buildAyahRichText(
          words: words,
          quranStyle: quranStyle,
          skipTap: skipTap,
          isTruncated: isTruncated,
          activeWordKey: activeWordKey,
          ayahKey: ayahKey,
        );
      },
    );
  }
}
