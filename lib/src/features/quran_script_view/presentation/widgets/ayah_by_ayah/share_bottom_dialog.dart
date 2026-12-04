import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/models/resources_model.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/theme/values/values.dart";
import "package:al_quran_v3/src/features/quran_resources/data/services/ayah_widget_service.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_script_function.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_tafsir_function.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/script_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/tajweed_text_preser.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/ayah_by_ayah/get_ayah_card_for_share_as_image.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:al_quran_v3/src/features/tafsir/data/utils/get_tafsir_from_db.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";
import "package:screenshot/screenshot.dart";
import "package:share_plus/share_plus.dart";

String _formatShareText({
  required String surahName,
  required String ayahKey,
  required String plainArabic,
  required String translationLabel,
  required String translationSingleString,
  String? tafsirLabel,
  String? tafsirText,
}) {
  final buffer = StringBuffer()
    ..write("$surahName - $ayahKey\n\n")
    ..write("$plainArabic\n\n")
    ..write("$translationLabel:\n$translationSingleString");
  if (tafsirLabel != null) {
    buffer.write("\n$tafsirLabel:\n$tafsirText");
  }
  return buffer.toString();
}

Future<ResourcesModel?> _pickTafsirBook(
  BuildContext context,
  AppLocalizations l10n,
) async {
  final List<ResourcesModel> downloadedTafsir =
      QuranTafsirFunction.getDownloadedTafsirBooks();
  ResourcesModel? selected;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        insetPadding: const EdgeInsets.all(10),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.selectTafsirBook,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const Divider(),
              for (int index = 0; index < downloadedTafsir.length; index++)
                TextButton(
                  onPressed: () {
                    selected = downloadedTafsir[index];
                    Navigator.pop(dialogContext);
                  },
                  child: Text("${index + 1}. ${downloadedTafsir[index].name}"),
                ),
            ],
          ),
        ),
      );
    },
  );
  return selected;
}

void showShareBottomDialog(
  BuildContext context,
  String ayahKey,
  SurahInfoModel surahInfoModel,
  QuranScriptType quranScriptType,
  List<String> translation,
  List<Map> footNote,
  List<ResourcesModel?> booksInfo,
) {
  final StringBuffer translationBuffer = StringBuffer();
  for (int index = 0; index < translation.length; index++) {
    translationBuffer.write(
      "\n${translation[index]}\n${booksInfo[index] != null ? "-(${booksInfo[index]?.name ?? ""})\n\n" : ""}",
    );
    if (footNote[index].isNotEmpty) {
      footNote[index].forEach((key, value) {
        translationBuffer.write("$key - $value\n");
      });
    }
  }
  final String translationSingleString = translationBuffer.toString();

  final ThemeState themeState = context.read<ThemeCubit>().state;
  final AppLocalizations l10n = AppLocalizations.of(context);
  final quranViewState = context.read<QuranViewCubit>().state;

  final List quranScriptWord = QuranScriptFunction.getWordListOfAyah(
    quranViewState.quranScriptType,
    ayahKey.split(":").first,
    ayahKey.split(":").last,
    circleJojom: quranViewState.circleJojom,
  );
  final String plainArabic = getPlainTextAyahFromTajweedWords(
    List<String>.from(quranScriptWord),
  );
  final String surahName = getSurahName(context, surahInfoModel.id);

  showModalBottomSheet(
    useSafeArea: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(roundedRadius + 5),
        topRight: Radius.circular(roundedRadius + 5),
      ),
    ),
    context: context,
    builder: (sheetContext) {
      final ButtonStyle textButtonStyle = TextButton.styleFrom(
        shape: const RoundedRectangleBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        alignment: Alignment.centerLeft,
      );
      final Color textColor =
          Theme.brightnessOf(sheetContext) == Brightness.dark
          ? Colors.grey.shade100
          : Colors.grey.shade800;

      Future<void> shareOrCopyWithTafsir({required bool copyOnly}) async {
        final selected = await _pickTafsirBook(sheetContext, l10n);
        if (selected == null) return;
        final tafsirRaw = (await QuranTafsirFunction.getTafsirForBook(
          selected,
          ayahKey,
        ))?.tafsir;
        final String? tafsirString = getStringFromTafsirFromDb(
          tafsirRaw,
          returnAyahKeyIfLinked: !copyOnly,
        );
        final String payload = _formatShareText(
          surahName: surahName,
          ayahKey: ayahKey,
          plainArabic: plainArabic,
          translationLabel: l10n.translation,
          translationSingleString: translationSingleString,
          tafsirLabel: l10n.tafsir,
          tafsirText: tafsirString ?? l10n.notFound,
        );

        if (copyOnly) {
          await Clipboard.setData(ClipboardData(text: payload));
          await Fluttertoast.showToast(msg: l10n.copiedWithTafsir);
        } else {
          await SharePlus.instance.share(ShareParams(text: payload));
        }
        if (sheetContext.mounted) {
          Navigator.pop(sheetContext);
        }
      }

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(roundedRadius + 5),
                topRight: Radius.circular(roundedRadius + 5),
              ),
              color: themeState.primaryShade100,
            ),
            child: Stack(
              children: [
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(FluentIcons.share_24_regular),
                      const Gap(20),
                      Text(
                        l10n.shareButton,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ],
            ),
          ),
          const Gap(10),
          SizedBox(
            width: MediaQuery.of(sheetContext).size.width,
            child: TextButton.icon(
              style: textButtonStyle,
              onPressed: () async {
                final parts = ayahKey.split(":");
                final surah = int.tryParse(parts.first) ?? 1;
                final ayah = int.tryParse(parts.last) ?? 1;
                final userBox = Hive.box("user");
                await userBox.put("widget_ayah_mode", "pinned");
                await userBox.put("widget_pinned_surah", surah);
                await userBox.put("widget_pinned_ayah", ayah);
                await AyahWidgetService.updateWidgets(
                  customSurah: surah,
                  customAyah: ayah,
                );
                Fluttertoast.showToast(msg: l10n.ayahPinnedToWidgets);
                if (sheetContext.mounted) {
                  Navigator.pop(sheetContext);
                }
              },
              icon: Icon(FluentIcons.pin_24_filled, color: themeState.primary),
              label: Text(
                l10n.pinToWidgets,
                style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const Gap(5),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  style: textButtonStyle,
                  onPressed: () async {
                    await SharePlus.instance.share(
                      ShareParams(
                        text: _formatShareText(
                          surahName: surahName,
                          ayahKey: ayahKey,
                          plainArabic: plainArabic,
                          translationLabel: l10n.translation,
                          translationSingleString: translationSingleString,
                        ),
                      ),
                    );
                  },
                  icon: Icon(
                    FluentIcons.text_field_24_regular,
                    color: textColor,
                  ),
                  label: Text(
                    l10n.shareAsText,
                    style: TextStyle(color: textColor),
                  ),
                ),
              ),
              IconButton(
                color: themeState.primary,
                style: IconButton.styleFrom(
                  backgroundColor: themeState.primaryShade200,
                ),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(
                      text: _formatShareText(
                        surahName: surahName,
                        ayahKey: ayahKey,
                        plainArabic: plainArabic,
                        translationLabel: l10n.translation,
                        translationSingleString: translationSingleString,
                      ),
                    ),
                  );
                  await Fluttertoast.showToast(msg: l10n.copiedWithTafsir);
                  if (sheetContext.mounted) {
                    Navigator.pop(sheetContext);
                  }
                },
                icon: const Icon(FluentIcons.copy_24_regular),
              ),
              const Gap(10),
            ],
          ),
          SizedBox(
            width: MediaQuery.of(sheetContext).size.width,
            child: TextButton.icon(
              style: textButtonStyle,
              onPressed: () async {
                final scriptTextStyle = TextStyle(
                  fontSize: quranViewState.fontSize,
                  height: quranViewState.lineHeight,
                );
                final brightness = Theme.brightnessOf(sheetContext);
                final bool useTajweed =
                    quranViewState.quranScriptType == QuranScriptType.uthmani
                    ? quranViewState.useTajweedOnUthmani
                    : quranViewState.useTajweedOnIndopak;
                final imageBinary = await screenshotController
                    .captureFromLongWidget(
                      InheritedTheme.captureAll(
                        sheetContext,
                        BlocProvider.value(
                          value: sheetContext.read<QuranViewCubit>(),
                          child: Material(
                            child: getAyahCardForShareAsImage(
                              sheetContext,
                              Hive.box("user").get(
                                "show_mac_os_window_like_icon",
                                defaultValue: true,
                              ),
                              ayahKey,
                              surahInfoModel,
                              quranScriptType,
                              plainArabic,
                              translation,
                              footNote,
                              booksInfo,
                              scriptTextStyle,
                              brightness,
                              themeState,
                              useTajweed,
                            ),
                          ),
                        ),
                      ),
                      constraints: const BoxConstraints(
                        minHeight: 500,
                        maxHeight: 3000,
                        minWidth: 300,
                        maxWidth: 500,
                      ),
                      context: sheetContext,
                      pixelRatio: getPixelRatioForImage(
                        plainArabic + translationSingleString,
                      ),
                      delay: const Duration(milliseconds: 200),
                    );
                screenshotController = ScreenshotController();
                await SharePlus.instance.share(
                  ShareParams(
                    files: [XFile.fromData(imageBinary, mimeType: "image/png")],
                    fileNameOverrides: ["$surahName - $ayahKey.png"],
                    downloadFallbackEnabled: false,
                    mailToFallbackEnabled: false,
                  ),
                );
                if (sheetContext.mounted) {
                  Navigator.pop(sheetContext);
                }
              },
              icon: Icon(FluentIcons.image_24_regular, color: textColor),
              label: Text(
                l10n.shareAsImage,
                style: TextStyle(color: textColor),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  style: textButtonStyle,
                  onPressed: () => shareOrCopyWithTafsir(copyOnly: false),
                  icon: Icon(FluentIcons.book_24_regular, color: textColor),
                  label: Text(
                    l10n.shareWithTafsir,
                    style: TextStyle(color: textColor),
                  ),
                ),
              ),
              IconButton(
                color: themeState.primary,
                style: IconButton.styleFrom(
                  backgroundColor: themeState.primaryShade200,
                ),
                onPressed: () => shareOrCopyWithTafsir(copyOnly: true),
                icon: const Icon(FluentIcons.copy_24_regular),
              ),
              const Gap(10),
            ],
          ),
          const Gap(20),
        ],
      );
    },
  );
}

double? getPixelRatioForImage(String text) {
  final double ratio = text.split(" ").length / 50;
  if (ratio < 5) return 5;
  return ratio;
}
