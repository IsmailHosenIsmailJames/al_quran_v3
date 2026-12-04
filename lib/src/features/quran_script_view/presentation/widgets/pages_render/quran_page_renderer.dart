import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_script_function.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/script_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/tajweed_text_preser.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/script_view/active_word_highlight_builder.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/script_view/ayah_end_marker.dart";
import "package:dartx/dartx.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:material_ui/material_ui.dart";

class QuranPagesRenderer extends StatefulWidget {
  final bool isUthmani;
  final List<String> ayahsKey;
  final TextStyle baseTextStyle;
  final bool enableWordByWordHighlight;
  final bool tajweedColorEnable;

  const QuranPagesRenderer({
    super.key,
    required this.ayahsKey,
    required this.baseTextStyle,
    required this.isUthmani,
    required this.enableWordByWordHighlight,
    required this.tajweedColorEnable,
  });

  @override
  State<QuranPagesRenderer> createState() => _QuranPagesRendererState();
}

class _QuranPagesRendererState extends State<QuranPagesRenderer> {
  final TapGestureRecognizerPool _recognizerPool = TapGestureRecognizerPool();

  @override
  void dispose() {
    _recognizerPool.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeState themeState = context.watch<ThemeCubit>().state;
    final quranViewState = context.watch<QuranViewCubit>().state;
    final bool isDark = Theme.brightnessOf(context) == Brightness.dark;
    final String effectiveFontFamily =
        widget.baseTextStyle.fontFamily ??
        (widget.isUthmani
            ? quranViewState.uthmaniFontName
            : quranViewState.indopakFontName);

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: ActiveWordHighlightBuilder(
        ayahKeys: widget.ayahsKey,
        trackActiveAyah: true,
        enableWordHighlight: widget.enableWordByWordHighlight,
        builder: (context, activeAyahKey, activeWordKey) {
          _recognizerPool.reset();

          return Text.rich(
            TextSpan(
              children: widget.ayahsKey.map((ayahKey) {
                final parts = ayahKey.split(":");
                final String surahStr = parts.first;
                final String ayahStr = parts.last;
                final int surahNumber = surahStr.toInt();
                final int ayahNumber = ayahStr.toInt();

                final List<String> words = QuranScriptFunction.getWordListOfAyah(
                  widget.isUthmani
                      ? QuranScriptType.uthmani
                      : QuranScriptType.indopak,
                  surahStr,
                  ayahStr,
                  circleJojom: quranViewState.circleJojom,
                );

                final bool isAyahHighlighted = activeAyahKey == ayahKey;
                final Color? ayahHighlightBg = isAyahHighlighted
                    ? (isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.08))
                    : null;
                final double effectiveFontSize =
                    widget.baseTextStyle.fontSize ?? 24;

                final List<InlineSpan> spans = [];
                bool hasEndMarker = false;

                for (int index = 0; index < words.length; index++) {
                  final String rawWord = words[index];
                  if (isAyahEndToken(rawWord)) {
                    hasEndMarker = true;
                    spans.add(
                      buildAyahEndMarkerSpan(
                        ayahNumber: ayahNumber,
                        fontSize: effectiveFontSize,
                        textColor: widget.baseTextStyle.color,
                        accentColor: themeState.primary,
                        backgroundColor: ayahHighlightBg,
                      ),
                    );
                    continue;
                  }

                  final bool isWordHighlighted =
                      widget.enableWordByWordHighlight &&
                      activeWordKey == "$ayahKey:${index + 1}";

                  spans.add(
                    parseTajweedWord(
                      wordIndex: index,
                      baseStyle: TextStyle(
                        fontSize: effectiveFontSize,
                        fontFamily: effectiveFontFamily,
                        height: widget.baseTextStyle.height,
                        backgroundColor: isWordHighlighted
                            ? themeState.primaryShade300
                            : null,
                      ),
                      surahNumber: surahNumber,
                      ayahNumber: ayahNumber,
                      skipWordTap: false,
                      words: words,
                      context: context,
                      tajweedColorEnable: widget.tajweedColorEnable,
                      recognizer: words.length > 1
                          ? _recognizerPool.obtain(
                              () => openWordPopupForAyah(
                                context: context,
                                surahNumber: surahNumber,
                                ayahNumber: ayahNumber,
                                wordCount: words.length,
                                tappedIndex: index,
                              ),
                            )
                          : null,
                    ),
                  );
                }

                if (!hasEndMarker && words.isNotEmpty) {
                  spans.add(
                    buildAyahEndMarkerSpan(
                      ayahNumber: ayahNumber,
                      fontSize: effectiveFontSize,
                      textColor: widget.baseTextStyle.color,
                      accentColor: themeState.primary,
                      backgroundColor: ayahHighlightBg,
                    ),
                  );
                }

                return TextSpan(
                  style: TextStyle(backgroundColor: ayahHighlightBg),
                  children: spans,
                );
              }).toList(),
            ),
            style: TextStyle(
              fontSize: widget.baseTextStyle.fontSize ?? 24,
              fontFamily: effectiveFontFamily,
              fontWeight: widget.baseTextStyle.fontWeight,
              height: widget.baseTextStyle.height,
              letterSpacing: 0,
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          );
        },
      ),
    );
  }
}
