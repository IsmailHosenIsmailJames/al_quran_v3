import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_state.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/screens/quran_script_settings.dart";
import "package:al_quran_v3/src/features/surah_info/presentation/widgets/surah_info_header_builder.dart";
import "package:dartx/dartx.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";

enum ReaderViewMode {
  ayahByAyah,
  readingMode,
  uthmaniMushaf,
  indopakMushaf,
  hafiziMushaf,
  madinahMushaf,
}

class QuranReaderAppBarTitle extends StatelessWidget {
  const QuranReaderAppBarTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      AyahByAyahInScrollInfoCubit,
      AyahByAyahInScrollInfoState
    >(
      buildWhen: (previous, current) =>
          previous.surahInfoModel != current.surahInfoModel,
      builder: (context, state) {
        return Text(
          state.surahInfoModel == null
              ? ""
              : AppLocalizations.of(
                  context,
                ).surahName(getSurahName(context, state.surahInfoModel!.id)),
          style: const TextStyle(fontSize: 18),
        );
      },
    );
  }
}

class QuranReaderSurahInfoButton extends StatelessWidget {
  final ThemeState themeState;

  const QuranReaderSurahInfoButton({super.key, required this.themeState});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      AyahByAyahInScrollInfoCubit,
      AyahByAyahInScrollInfoState
    >(
      buildWhen: (prev, curr) => prev.surahInfoModel != curr.surahInfoModel,
      builder: (context, state) {
        final surahInfo = state.surahInfoModel;
        if (surahInfo == null) return const SizedBox.shrink();
        return IconButton(
          tooltip: "Surah Info",
          icon: Icon(
            FluentIcons.info_24_regular,
            size: 20,
            color: themeState.primary,
          ),
          onPressed: () =>
              SurahInfoHeaderBuilder.openSurahInfo(context, surahInfo),
        );
      },
    );
  }
}

class QuranReaderAyahDropdown extends StatelessWidget {
  final ThemeState themeState;
  final List<String> ayahsList;
  final List<List<String>> pagesList;
  final ValueChanged<dynamic> onSelect;

  const QuranReaderAyahDropdown({
    super.key,
    required this.themeState,
    required this.ayahsList,
    required this.pagesList,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      AyahByAyahInScrollInfoCubit,
      AyahByAyahInScrollInfoState
    >(
      builder: (context, state) {
        return PopupMenuButton<dynamic>(
          style: IconButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            backgroundColor: themeState.primaryShade100,
          ),
          tooltip: state.isAyahByAyah ? "Select Ayah" : "Select Page",
          icon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                state.isAyahByAyah
                    ? FluentIcons.text_number_list_ltr_24_regular
                    : FluentIcons.book_open_24_regular,
                size: 19,
                color: themeState.primary,
              ),
              const Gap(2),
              Icon(
                FluentIcons.chevron_down_12_filled,
                size: 10,
                color: themeState.primary,
              ),
            ],
          ),
          onSelected: (dynamic value) {
            onSelect(value);
            context.read<AyahByAyahInScrollInfoCubit>().setData(
              dropdownAyahKey: value,
            );
          },
          itemBuilder: (BuildContext context) {
            if (state.isAyahByAyah) {
              return ayahsList.map((String key) {
                final parts = key.split(":");
                return PopupMenuItem<dynamic>(
                  value: key,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${localizedNumber(context, parts.first.toInt())}:${localizedNumber(context, parts.last.toInt())}",
                      ),
                      if (key == state.dropdownAyahKey)
                        Icon(
                          Icons.radio_button_checked,
                          size: 14,
                          color: themeState.primary,
                        ),
                    ],
                  ),
                );
              }).toList();
            }
            final pageWord = AppLocalizations.of(context).page;
            return pagesList.map((List<String> key) {
              return PopupMenuItem<dynamic>(
                value: key,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "$pageWord ${localizedNumber(context, getPageNumber(key.first) ?? 0)}",
                    ),
                    if (key == state.dropdownAyahKey)
                      Icon(
                        Icons.radio_button_checked,
                        size: 14,
                        color: themeState.primary,
                      ),
                  ],
                ),
              );
            }).toList();
          },
        );
      },
    );
  }
}

class QuranReaderViewModeButton extends StatelessWidget {
  final ThemeState themeState;
  final ValueChanged<MushafType> onOpenMushaf;

  const QuranReaderViewModeButton({
    super.key,
    required this.themeState,
    required this.onOpenMushaf,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      AyahByAyahInScrollInfoCubit,
      AyahByAyahInScrollInfoState
    >(
      buildWhen: (prev, curr) => prev.isAyahByAyah != curr.isAyahByAyah,
      builder: (context, state) {
        final l10n = AppLocalizations.of(context);
        return PopupMenuButton<ReaderViewMode>(
          style: IconButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: themeState.primaryShade100,
          ),
          tooltip: state.isAyahByAyah ? "Ayah by Ayah" : "Reading Mode",
          icon: Icon(
            state.isAyahByAyah
                ? Icons.view_headline_rounded
                : FluentIcons.book_24_regular,
            size: 20,
            color: themeState.primary,
          ),
          onSelected: (mode) {
            final cubit = context.read<AyahByAyahInScrollInfoCubit>();
            switch (mode) {
              case ReaderViewMode.ayahByAyah:
                cubit.setPreferMushafView(false);
                if (!state.isAyahByAyah) cubit.setData(isAyahByAyah: true);
                break;
              case ReaderViewMode.readingMode:
                cubit.setPreferMushafView(false);
                if (state.isAyahByAyah) cubit.setData(isAyahByAyah: false);
                break;
              case ReaderViewMode.uthmaniMushaf:
                cubit.setPreferMushafView(true);
                onOpenMushaf(MushafType.uthmani);
                break;
              case ReaderViewMode.indopakMushaf:
                cubit.setPreferMushafView(true);
                onOpenMushaf(MushafType.indopak);
                break;
              case ReaderViewMode.hafiziMushaf:
                cubit.setPreferMushafView(true);
                onOpenMushaf(MushafType.hafizi);
                break;
              case ReaderViewMode.madinahMushaf:
                cubit.setPreferMushafView(true);
                onOpenMushaf(MushafType.madinah);
                break;
            }
          },
          itemBuilder: (context) => [
            _buildMenuItem(
              value: ReaderViewMode.ayahByAyah,
              icon: Icons.view_headline_rounded,
              label: "Ayah by Ayah",
              selected: state.isAyahByAyah,
              primary: themeState.primary,
            ),
            _buildMenuItem(
              value: ReaderViewMode.readingMode,
              icon: FluentIcons.book_24_regular,
              label: "Reading Mode",
              selected: !state.isAyahByAyah,
              primary: themeState.primary,
            ),
            const PopupMenuDivider(),
            PopupMenuItem<ReaderViewMode>(
              value: ReaderViewMode.uthmaniMushaf,
              child: Row(
                children: [
                  Icon(
                    FluentIcons.book_open_24_filled,
                    size: 18,
                    color: themeState.primary,
                  ),
                  const Gap(10),
                  Expanded(
                    child: Text(
                      "${l10n.mushaf} (${l10n.quranScriptUthmani} • 15-Line)",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Icon(Icons.open_in_new_rounded, size: 15),
                ],
              ),
            ),
            PopupMenuItem<ReaderViewMode>(
              value: ReaderViewMode.indopakMushaf,
              child: Row(
                children: [
                  Icon(
                    FluentIcons.book_open_24_filled,
                    size: 18,
                    color: themeState.primary,
                  ),
                  const Gap(10),
                  const Expanded(
                    child: Text(
                      "Indopak 13 Line",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Icon(Icons.open_in_new_rounded, size: 15),
                ],
              ),
            ),
            PopupMenuItem<ReaderViewMode>(
              value: ReaderViewMode.hafiziMushaf,
              child: Row(
                children: [
                  Icon(
                    FluentIcons.book_open_24_filled,
                    size: 18,
                    color: themeState.primary,
                  ),
                  const Gap(10),
                  const Expanded(
                    child: Text(
                      "Indopak 15 Line",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Icon(Icons.open_in_new_rounded, size: 15),
                ],
              ),
            ),
            PopupMenuItem<ReaderViewMode>(
              value: ReaderViewMode.madinahMushaf,
              child: Row(
                children: [
                  Icon(
                    FluentIcons.book_open_24_filled,
                    size: 18,
                    color: themeState.primary,
                  ),
                  const Gap(10),
                  const Expanded(
                    child: Text(
                      "Madinah Mushaf",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Icon(Icons.open_in_new_rounded, size: 15),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  PopupMenuItem<ReaderViewMode> _buildMenuItem({
    required ReaderViewMode value,
    required IconData icon,
    required String label,
    required bool selected,
    required Color primary,
  }) {
    return PopupMenuItem<ReaderViewMode>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: selected ? primary : null),
          const Gap(10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? primary : null,
              ),
            ),
          ),
          if (selected) Icon(Icons.check_rounded, size: 16, color: primary),
        ],
      ),
    );
  }
}

class QuranReaderSettingsButton extends StatelessWidget {
  final ThemeState themeState;
  final int Function() getCurrentPage;

  const QuranReaderSettingsButton({
    super.key,
    required this.themeState,
    required this.getCurrentPage,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        padding: EdgeInsets.zero,
        backgroundColor: themeState.primaryShade100,
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => QuranScriptSettings(
              asPage: true,
              currentPage: getCurrentPage(),
            ),
          ),
        );
      },
      tooltip: "Quran Script Settings",
      icon: Icon(Icons.settings_outlined, size: 20, color: themeState.primary),
    );
  }
}
