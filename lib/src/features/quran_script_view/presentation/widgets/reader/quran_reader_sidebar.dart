import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_state.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:al_quran_v3/src/features/surah_list/domain/utils/filter_surah.dart";
import "package:dartx/dartx.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:scrollable_positioned_list/scrollable_positioned_list.dart";

/// Desktop/tablet sidebar showing searchable Surahs alongside quick Ayah/Page
/// navigation controls.
class QuranReaderSidebar extends StatefulWidget {
  final ThemeState themeState;
  final List<String> ayahsList;
  final List<List<String>> pagesList;
  final ItemScrollController itemScrollControllerAyahList;
  final ItemPositionsListener itemPositionsListenerAyahList;
  final ItemScrollController itemScrollControllerPagesList;
  final ItemPositionsListener itemPositionsListenerPagesList;
  final ValueChanged<dynamic> onScrollToTarget;
  final void Function(int surahId, String? targetAyahKey) onOpenSurah;

  const QuranReaderSidebar({
    super.key,
    required this.themeState,
    required this.ayahsList,
    required this.pagesList,
    required this.itemScrollControllerAyahList,
    required this.itemPositionsListenerAyahList,
    required this.itemScrollControllerPagesList,
    required this.itemPositionsListenerPagesList,
    required this.onScrollToTarget,
    required this.onOpenSurah,
  });

  @override
  State<QuranReaderSidebar> createState() => _QuranReaderSidebarState();
}

class _QuranReaderSidebarState extends State<QuranReaderSidebar> {
  final TextEditingController _surahSearchController = TextEditingController();
  String _surahSearchQuery = "";

  @override
  void dispose() {
    _surahSearchController.dispose();
    super.dispose();
  }

  ButtonStyle _sidebarButtonStyle(bool isCurrent) {
    return OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      minimumSize: const Size(0, 36),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide(
        color: isCurrent ? widget.themeState.primary : widget.themeState.mutedGray,
        width: isCurrent ? 1.5 : 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.brightnessOf(context) == Brightness.dark;
    final themeState = widget.themeState;

    return SizedBox(
      width: 290,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(5, 6, 5, 4),
            child: SizedBox(
              height: 36,
              child: TextField(
                controller: _surahSearchController,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: l10n.searchForASurah,
                  hintStyle: TextStyle(
                    fontSize: 12.5,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                  ),
                  prefixIcon: const Icon(
                    FluentIcons.search_16_regular,
                    size: 16,
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 28),
                  suffixIcon: _surahSearchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 14),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            _surahSearchController.clear();
                            setState(() => _surahSearchQuery = "");
                          },
                        )
                      : null,
                  suffixIconConstraints: const BoxConstraints(minWidth: 24),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: themeState.primaryShade200),
                  ),
                ),
                onChanged: (val) => setState(() => _surahSearchQuery = val),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                // Surah Picker Column
                Container(
                  width: 175,
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    border: Border.all(color: themeState.primaryShade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _buildSurahList(context, l10n, themeState),
                ),
                // Ayah / Page Picker Column
                Container(
                  width: 95,
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    border: Border.all(color: themeState.primaryShade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _buildAyahOrPageList(context, themeState),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSurahList(
    BuildContext context,
    AppLocalizations l10n,
    ThemeState themeState,
  ) {
    return BlocBuilder<
      AyahByAyahInScrollInfoCubit,
      AyahByAyahInScrollInfoState
    >(
      buildWhen: (prev, curr) =>
          prev.surahInfoModel?.id != curr.surahInfoModel?.id,
      builder: (context, ayahState) {
        String surahQuery = _surahSearchQuery.trim();
        String? targetAyahQuery;
        if (surahQuery.contains(":")) {
          final parts = surahQuery.split(":");
          surahQuery = parts[0].trim();
          if (parts.length > 1 && parts[1].trim().isNotEmpty) {
            targetAyahQuery = parts[1].trim();
          }
        }

        final List<SurahInfoModel> filteredSurahs = getFilteredSurah(
          context,
          surahQuery,
        );

        if (filteredSurahs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    FluentIcons.search_info_20_regular,
                    size: 24,
                    color: Colors.grey.shade400,
                  ),
                  const Gap(6),
                  Text(
                    l10n.noResultsFound,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(4),
          itemCount: filteredSurahs.length,
          itemBuilder: (context, i) {
            final surah = filteredSurahs[i];
            final int surahId = surah.id;
            final bool isCurrent = surahId == ayahState.surahInfoModel?.id;
            final int? ayahNum = targetAyahQuery != null
                ? int.tryParse(targetAyahQuery)
                : null;
            final String targetAyahKey =
                (ayahNum != null &&
                    ayahNum > 0 &&
                    ayahNum <= surah.versesCount)
                ? "$surahId:$ayahNum"
                : "$surahId:1";
            final String transliteratedName = (surahId >= 1 && surahId <= 114)
                ? canonicalSurahTransliterations[surahId - 1]
                : "";

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: OutlinedButton(
                style: _sidebarButtonStyle(isCurrent),
                onPressed: () {
                  if (isCurrent && ayahNum != null) {
                    widget.onScrollToTarget(targetAyahKey);
                    return;
                  }
                  widget.onOpenSurah(
                    surahId,
                    targetAyahQuery != null ? targetAyahKey : null,
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "$surahId. ",
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isCurrent
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isCurrent
                            ? themeState.primary
                            : Colors.grey.shade600,
                      ),
                    ),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            getSurahName(context, surahId),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isCurrent ? themeState.primary : null,
                            ),
                          ),
                          if (_surahSearchQuery.isNotEmpty)
                            Text(
                              targetAyahQuery != null
                                  ? "$transliteratedName ($targetAyahKey)"
                                  : transliteratedName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: isCurrent
                                    ? themeState.primary.withValues(alpha: 0.8)
                                    : Colors.grey.shade500,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (isCurrent) ...[
                      const Gap(3),
                      Icon(
                        Icons.radio_button_checked,
                        size: 11,
                        color: themeState.primary,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAyahOrPageList(BuildContext context, ThemeState themeState) {
    return BlocBuilder<
      AyahByAyahInScrollInfoCubit,
      AyahByAyahInScrollInfoState
    >(
      builder: (context, ayahState) {
        if (ayahState.isAyahByAyah) {
          return ScrollablePositionedList.builder(
            itemScrollController: widget.itemScrollControllerAyahList,
            itemPositionsListener: widget.itemPositionsListenerAyahList,
            padding: const EdgeInsets.all(4),
            itemCount: widget.ayahsList.length,
            itemBuilder: (context, index) {
              final String key = widget.ayahsList[index];
              final parts = key.split(":");
              final String label =
                  "${localizedNumber(context, parts.first.toInt())}:${localizedNumber(context, parts.last.toInt())}";
              return _SidebarIndexButton(
                label: label,
                isCurrent: ayahState.dropdownAyahKey == key,
                style: _sidebarButtonStyle(ayahState.dropdownAyahKey == key),
                primaryColor: themeState.primary,
                onTap: () => _selectTarget(context, key),
              );
            },
          );
        }

        return ScrollablePositionedList.builder(
          itemScrollController: widget.itemScrollControllerPagesList,
          itemPositionsListener: widget.itemPositionsListenerPagesList,
          padding: const EdgeInsets.all(4),
          itemCount: widget.pagesList.length,
          itemBuilder: (context, index) {
            final List<String> pageKeys = widget.pagesList[index];
            final String label = localizedNumber(
              context,
              getPageNumber(pageKeys.first) ?? 0,
            );
            return _SidebarIndexButton(
              label: label,
              isCurrent: ayahState.dropdownAyahKey == pageKeys,
              style: _sidebarButtonStyle(ayahState.dropdownAyahKey == pageKeys),
              primaryColor: themeState.primary,
              onTap: () => _selectTarget(context, pageKeys),
            );
          },
        );
      },
    );
  }

  void _selectTarget(BuildContext context, dynamic target) {
    widget.onScrollToTarget(target);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AyahByAyahInScrollInfoCubit>().setData(
          dropdownAyahKey: target,
        );
      }
    });
  }
}

class _SidebarIndexButton extends StatelessWidget {
  final String label;
  final bool isCurrent;
  final ButtonStyle style;
  final Color primaryColor;
  final VoidCallback onTap;

  const _SidebarIndexButton({
    required this.label,
    required this.isCurrent,
    required this.style,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: OutlinedButton(
        style: style,
        onPressed: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                color: isCurrent ? primaryColor : null,
              ),
            ),
            if (isCurrent) ...[
              const Gap(4),
              Icon(Icons.radio_button_checked, size: 11, color: primaryColor),
            ],
          ],
        ),
      ),
    );
  }
}
