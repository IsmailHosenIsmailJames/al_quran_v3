import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/theme/values/values.dart";
import "package:al_quran_v3/src/core/theme/widgets/theme_icon_button.dart";
import "package:al_quran_v3/src/core/utils/navigator_key.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:al_quran_v3/src/features/audio/data/models/ayahkey_management_model.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_loop_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_ui_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/ayah_key_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/screens/audio_settings.dart";
import "package:al_quran_v3/src/features/audio/presentation/widgets/reciter_overview.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/hafizi_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/kfgqpc_v4_layout_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/madinah_mushaf_screen.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/script_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_state.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_state.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/ayah_by_ayah/ayah_by_ayah_card.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/preview/script_selection_segment_button.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";

import "downloaded_translations_settings.dart";

class QuranScriptSettings extends StatelessWidget {
  final bool asPage;
  final bool showAudioSpeedController;
  final int? currentPage;

  const QuranScriptSettings({
    super.key,
    this.asPage = false,
    this.showAudioSpeedController = true,
    this.currentPage,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeState = context.watch<ThemeCubit>().state;

    Widget bodyWidget = BlocBuilder<QuranViewCubit, QuranViewState>(
      builder: (context, quranViewState) {
        final cubit = context.read<QuranViewCubit>();

        final scriptCard = _buildScriptStyleCard(
          context,
          appLocalizations,
          themeState,
          isDark,
        );
        final typographyCard = _buildTypographyCard(
          context,
          appLocalizations,
          themeState,
          isDark,
          quranViewState,
          cubit,
        );
        final displayCard = _buildDisplayTogglesCard(
          context,
          appLocalizations,
          themeState,
          isDark,
          quranViewState,
          cubit,
        );
        final audioCard = _buildAudioReciterCard(
          context,
          appLocalizations,
          themeState,
          isDark,
          quranViewState,
          cubit,
        );
        final autoScrollCard = _buildAutoScrollCard(
          context,
          themeState,
          isDark,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 840;

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [scriptCard, const Gap(14), typographyCard],
                    ),
                  ),
                  const Gap(16),
                  Expanded(
                    child: Column(
                      children: [
                        displayCard,
                        const Gap(14),
                        audioCard,
                        const Gap(14),
                        autoScrollCard,
                      ],
                    ),
                  ),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                scriptCard,
                const Gap(14),
                typographyCard,
                const Gap(14),
                displayCard,
                const Gap(14),
                audioCard,
                const Gap(14),
                autoScrollCard,
              ],
            );
          },
        );
      },
    );

    return asPage
        ? Scaffold(
            backgroundColor: isDark
                ? const Color(0xFF121212)
                : const Color(0xFFF8F9FA),
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(
                appLocalizations.quranScriptSettings,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              actions: [themeIconButton(context)],
            ),
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 840;
                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 24 : 16,
                      vertical: 14,
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isWide ? 1080 : 680,
                        ),
                        child: bodyWidget,
                      ),
                    ),
                  );
                },
              ),
            ),
          )
        : bodyWidget;
  }

  Widget _buildScriptStyleCard(
    BuildContext context,
    AppLocalizations appLocalizations,
    ThemeState themeState,
    bool isDark,
  ) {
    return _buildSectionContainer(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            icon: FluentIcons.book_letter_24_regular,
            title: appLocalizations.quranStyle,
            themePrimary: themeState.primary,
            isDark: isDark,
          ),
          const Gap(12),
          getScriptSelectionSegmentedButtons(context),
          const Gap(10),
          _buildCompactMushafCard(
            context: context,
            appLocalizations: appLocalizations,
            themeState: themeState,
            isDark: isDark,
          ),
          const Gap(12),
          // Live Ayah Preview
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.grey.shade200,
              ),
            ),
            child: getAyahByAyahCard(
              ayahKey: "1:2",
              context: context,
              translationListWithInfo: [],
              showTopOptions: false,
              showOnlyAyah: true,
              removeBorder: true,
              keepMargin: false,
              isCenter: true,
              wordByWord: [],
            ),
          ),
        ],
      ),
    );
  }

  List<({MushafType type, String title, String subtitle})> _mushafOptions(
    AppLocalizations appLocalizations,
  ) => [
    (
      type: MushafType.uthmani,
      title:
          "${appLocalizations.mushaf} (${appLocalizations.quranScriptUthmani})",
      subtitle: appLocalizations.madani15Line,
    ),
    (
      type: MushafType.indopak,
      title: "Indopak 13 Line",
      subtitle: "847 Pages",
    ),
    (
      type: MushafType.hafizi,
      title: "Indopak 15 Line",
      subtitle: "610 Pages",
    ),
    (
      type: MushafType.madinah,
      title: "Madinah Mushaf",
      subtitle: "604 Pages • Classic",
    ),
  ];

  void _openMushaf(BuildContext context, MushafType mushafType) {
    try {
      context.read<AyahByAyahInScrollInfoCubit>().setPreferMushafView(true);
    } catch (_) {
      if (Hive.isBoxOpen("user")) {
        Hive.box("user").put(
          AyahByAyahInScrollInfoCubit.preferMushafViewKey,
          true,
        );
      }
    }
    MushafTypePreference.setPreferredMushafType(mushafType);

    final currentAyah = context.read<QuranViewCubit>().state.ayahKey;
    final int targetPage = mushafType == MushafType.uthmani
        ? (currentPage ?? getPageNumber(currentAyah) ?? 1)
        : (currentPage != null
              ? MushafPageHelper.convertPageBetweenTypes(
                  currentPage!,
                  from: MushafType.uthmani,
                  to: mushafType,
                )
              : MushafPageHelper.getPageForAyahKey(currentAyah, mushafType));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          switch (mushafType) {
            case MushafType.indopak:
              return IndopakMushafScreen(
                initialPage: targetPage,
                autoDownload: true,
              );
            case MushafType.hafizi:
              return HafiziMushafScreen(
                initialPage: targetPage,
                autoDownload: true,
              );
            case MushafType.madinah:
              return MadinahMushafScreen(
                initialPage: targetPage,
                autoDownload: true,
              );
            case MushafType.uthmani:
              return KfgqpcV4LayoutScreen(
                initialPage: targetPage,
                autoDownload: true,
              );
          }
        },
      ),
    );
  }

  Future<void> _showMushafPickerSheet({
    required BuildContext context,
    required AppLocalizations appLocalizations,
    required ThemeState themeState,
    required bool isDark,
  }) async {
    final options = _mushafOptions(appLocalizations);
    final preferred = MushafTypePreference.getPreferredMushafType();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        final maxHeight = MediaQuery.of(sheetCtx).size.height * 0.65;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Gap(10),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                  child: Row(
                    children: [
                      Icon(
                        FluentIcons.book_open_24_filled,
                        size: 20,
                        color: themeState.primary,
                      ),
                      const Gap(10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Select Mushaf Layout",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : Colors.grey.shade900,
                              ),
                            ),
                            Text(
                              "${options.length} editions available",
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetCtx),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(14),
                    itemCount: options.length,
                    separatorBuilder: (_, _) => const Gap(8),
                    itemBuilder: (_, idx) {
                      final opt = options[idx];
                      final isSelected = opt.type == preferred;
                      return _buildMushafLauncherCard(
                        context: context,
                        appLocalizations: appLocalizations,
                        themeState: themeState,
                        isDark: isDark,
                        mushafType: opt.type,
                        title: opt.title,
                        subtitle: opt.subtitle,
                        forceHighlight: isSelected,
                        onSelectedBeforePush: () => Navigator.pop(sheetCtx),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompactMushafCard({
    required BuildContext context,
    required AppLocalizations appLocalizations,
    required ThemeState themeState,
    required bool isDark,
  }) {
    if (!Hive.isBoxOpen("user")) {
      return _buildCompactMushafCardBody(
        context: context,
        appLocalizations: appLocalizations,
        themeState: themeState,
        isDark: isDark,
      );
    }
    return ValueListenableBuilder(
      valueListenable: Hive.box("user").listenable(
        keys: const [
          MushafTypePreference.selectedMushafTypeKey,
          "selected_quran_script_type",
        ],
      ),
      builder: (_, _, _) => _buildCompactMushafCardBody(
        context: context,
        appLocalizations: appLocalizations,
        themeState: themeState,
        isDark: isDark,
      ),
    );
  }

  Widget _buildCompactMushafCardBody({
    required BuildContext context,
    required AppLocalizations appLocalizations,
    required ThemeState themeState,
    required bool isDark,
  }) {
    final options = _mushafOptions(appLocalizations);
    final preferred = MushafTypePreference.getPreferredMushafType();
    final activeOption = options.firstWhere(
      (o) => o.type == preferred,
      orElse: () => options.first,
    );

    return Container(
      decoration: BoxDecoration(
        color: themeState.primary.withValues(alpha: isDark ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: themeState.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(12),
              ),
              onTap: () => _openMushaf(context, activeOption.type),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      FluentIcons.book_open_24_filled,
                      size: 18,
                      color: themeState.primary,
                    ),
                    const Gap(10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeOption.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.white
                                  : Colors.grey.shade900,
                            ),
                          ),
                          Text(
                            "${activeOption.subtitle} • Open",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            height: 28,
            width: 1,
            color: themeState.primary.withValues(alpha: 0.25),
          ),
          InkWell(
            key: const Key("mushaf_layouts_picker_button"),
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(12),
            ),
            onTap: () => _showMushafPickerSheet(
              context: context,
              appLocalizations: appLocalizations,
              themeState: themeState,
              isDark: isDark,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Layouts (${options.length})",
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: themeState.primary,
                    ),
                  ),
                  const Gap(2),
                  Icon(
                    Icons.unfold_more_rounded,
                    size: 16,
                    color: themeState.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMushafLauncherCard({
    required BuildContext context,
    required AppLocalizations appLocalizations,
    required ThemeState themeState,
    required bool isDark,
    required MushafType mushafType,
    required String title,
    required String subtitle,
    bool? forceHighlight,
    VoidCallback? onSelectedBeforePush,
  }) {
    final bool preferMushaf =
        Hive.isBoxOpen("user") &&
        Hive.box("user").get(
              AyahByAyahInScrollInfoCubit.preferMushafViewKey,
              defaultValue: false,
            ) ==
            true;
    final bool isPreferredType =
        forceHighlight ??
        (preferMushaf &&
            MushafTypePreference.getPreferredMushafType() == mushafType);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        onSelectedBeforePush?.call();
        _openMushaf(context, mushafType);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: themeState.primary.withValues(alpha: isDark ? 0.12 : 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: themeState.primary.withValues(
              alpha: isPreferredType ? 0.55 : 0.25,
            ),
            width: isPreferredType ? 1.4 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              FluentIcons.book_open_24_filled,
              size: 18,
              color: themeState.primary,
            ),
            const Gap(10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : Colors.grey.shade900,
                          ),
                        ),
                      ),
                      if (isPreferredType) ...[
                        const Gap(6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: themeState.primary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "Default",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: themeState.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: themeState.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypographyCard(
    BuildContext context,
    AppLocalizations appLocalizations,
    ThemeState themeState,
    bool isDark,
    QuranViewState quranViewState,
    QuranViewCubit cubit,
  ) {
    return _buildSectionContainer(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            icon: FluentIcons.text_font_24_regular,
            title: "Typography & Font Settings",
            themePrimary: themeState.primary,
            isDark: isDark,
          ),
          const Gap(14),
          const QuranFontSelectionWidget(),
          const Gap(16),

          // Quran Font Size
          _buildStepperSlider(
            context,
            label: appLocalizations.quranFontSize,
            value: quranViewState.fontSize,
            displayValue:
                "${localizedNumber(context, quranViewState.fontSize.toStringAsFixed(0))} pt",
            min: 10,
            max: 60,
            divisions: 50,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (val) =>
                cubit.changeFontSize(double.parse(val.toStringAsFixed(1))),
          ),

          const Gap(16),

          // Quran Line Height
          _buildStepperSlider(
            context,
            label: appLocalizations.quranLineHeight,
            value: quranViewState.lineHeight,
            displayValue:
                "${localizedNumber(context, quranViewState.lineHeight.toStringAsFixed(1))}x",
            min: 0.8,
            max: 4.0,
            divisions: 32,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (val) =>
                cubit.changeLineHeight(double.parse(val.toStringAsFixed(1))),
          ),

          const Gap(16),

          // Translation Font Size
          _buildStepperSlider(
            context,
            label: appLocalizations.translationAndTafsirFontSize,
            value: quranViewState.translationFontSize,
            displayValue:
                "${localizedNumber(context, quranViewState.translationFontSize.toStringAsFixed(0))} pt",
            min: 8,
            max: 50,
            divisions: 42,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (val) => cubit.changeTranslationFontSize(
              double.parse(val.toStringAsFixed(1)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisplayTogglesCard(
    BuildContext context,
    AppLocalizations appLocalizations,
    ThemeState themeState,
    bool isDark,
    QuranViewState quranViewState,
    QuranViewCubit cubit,
  ) {
    return _buildSectionContainer(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            icon: FluentIcons.eye_24_regular,
            title: "Display & Content Options",
            themePrimary: themeState.primary,
            isDark: isDark,
          ),
          const Gap(10),

          _buildSwitchRow(
            title: appLocalizations.quranAyah,
            value: !quranViewState.hideQuranAyah,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (v) => cubit.setViewOptions(hideQuranAyah: !v),
          ),

          const Divider(height: 1),

          _buildSwitchRow(
            title: appLocalizations.translation,
            value: !quranViewState.hideTranslation,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (v) => cubit.setViewOptions(hideTranslation: !v),
          ),

          if (!quranViewState.hideTranslation) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: DownloadedTranslationsSettings(),
            ),
            const Divider(height: 1),
          ],

          _buildSwitchRow(
            title: appLocalizations.wordByWord,
            value: !quranViewState.hideWordByWord,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (v) => cubit.setViewOptions(hideWordByWord: !v),
          ),

          const Divider(height: 1),

          _buildSwitchRow(
            title: appLocalizations.keepOpenWordByWord,
            value: quranViewState.alwaysOpenWordByWord,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (v) => cubit.setViewOptions(alwaysOpenWordByWord: v),
          ),

          const Divider(height: 1),

          _buildSwitchRow(
            title: appLocalizations.wordByWordHighlight,
            value: quranViewState.enableWordByWordHighlight,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (v) =>
                cubit.setViewOptions(enableWordByWordHighlight: v),
          ),

          const Divider(height: 1),

          _buildSwitchRow(
            title: appLocalizations.footnote,
            value: !quranViewState.hideFootnote,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (v) => cubit.setViewOptions(hideFootnote: !v),
          ),

          const Divider(height: 1),

          _buildSwitchRow(
            title: appLocalizations.circleJojomInQuranScript,
            value: quranViewState.circleJojom,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (v) => cubit.changeCircleJojom(v),
          ),

          const Divider(height: 1),

          _buildSwitchRow(
            title: appLocalizations.topToolbar,
            value: !quranViewState.hideToolbar,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (v) => cubit.setViewOptions(hideToolbar: !v),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioReciterCard(
    BuildContext context,
    AppLocalizations appLocalizations,
    ThemeState themeState,
    bool isDark,
    QuranViewState quranViewState,
    QuranViewCubit cubit,
  ) {
    return _buildSectionContainer(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            icon: FluentIcons.headphones_24_regular,
            title: appLocalizations.selectReciter,
            themePrimary: themeState.primary,
            isDark: isDark,
          ),
          const Gap(12),
          BlocBuilder<ReciterCubit, ReciterInfoModel>(
            builder: (context, reciter) {
              return BlocBuilder<AyahKeyCubit, AyahKeyManagement>(
                builder: (context, ayahState) {
                  return buildReciterOverViewWidget(
                    context,
                    reciter,
                    ayahState,
                  );
                },
              );
            },
          ),
          if (showAudioSpeedController) ...[
            const Gap(16),
            const PlayBackSpeedWidget(),
          ],
          const Gap(12),
          _buildSwitchRow(
            title: appLocalizations.scrollWithRecitation,
            subtitle: appLocalizations.scrollWithRecitationDesc,
            value: quranViewState.scrollWithRecitation,
            themePrimary: themeState.primary,
            isDark: isDark,
            onChanged: (v) => cubit.setViewOptions(scrollWithRecitation: v),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoScrollCard(
    BuildContext context,
    ThemeState themeState,
    bool isDark,
  ) {
    return _buildSectionContainer(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            icon: Icons.motion_photos_auto_rounded,
            title: "Auto-Scroll Reading",
            themePrimary: themeState.primary,
            isDark: isDark,
          ),
          const Gap(8),
          Text(
            "Hands-free reading speed calibrated to word count for fluent recitation.",
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          const Gap(14),
          BlocBuilder<AutoScrollCubit, AutoScrollState>(
            builder: (context, autoScrollState) {
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      "Default Reading Speed",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                  const Gap(8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_rounded, size: 16),
                          visualDensity: VisualDensity.compact,
                          onPressed: () =>
                              context.read<AutoScrollCubit>().decreaseSpeed(),
                        ),
                        Text(
                          "${autoScrollState.speed.toStringAsFixed(autoScrollState.speed % 1 == 0 ? 0 : (autoScrollState.speed == 0.75 || autoScrollState.speed == 1.25 ? 2 : 1))}x",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: themeState.primary,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_rounded, size: 16),
                          visualDensity: VisualDensity.compact,
                          onPressed: () =>
                              context.read<AutoScrollCubit>().increaseSpeed(),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionContainer({required Widget child, required bool isDark}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.grey.shade200,
        ),
      ),
      child: child,
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Color themePrimary,
    required bool isDark,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: themePrimary.withValues(alpha: isDark ? 0.2 : 0.1),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: themePrimary),
        ),
        const Gap(10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildStepperSlider(
    BuildContext context, {
    required String label,
    required double value,
    required String displayValue,
    required double min,
    required double max,
    required int divisions,
    required Color themePrimary,
    required bool isDark,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Gap(8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: themePrimary.withValues(alpha: isDark ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                displayValue,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: themePrimary,
                ),
              ),
            ),
          ],
        ),
        const Gap(6),
        Row(
          children: [
            IconButton.filledTonal(
              onPressed: value > min
                  ? () => onChanged(
                      (value - (max - min) / divisions).clamp(min, max),
                    )
                  : null,
              style: IconButton.styleFrom(
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade100,
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(FluentIcons.subtract_16_regular, size: 16),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: themePrimary,
                  thumbColor: themePrimary,
                  inactiveTrackColor: themePrimary.withValues(
                    alpha: isDark ? 0.2 : 0.15,
                  ),
                  trackHeight: 3,
                ),
                child: Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  divisions: divisions,
                  onChanged: onChanged,
                ),
              ),
            ),
            IconButton.filledTonal(
              onPressed: value < max
                  ? () => onChanged(
                      (value + (max - min) / divisions).clamp(min, max),
                    )
                  : null,
              style: IconButton.styleFrom(
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade100,
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(FluentIcons.add_16_regular, size: 16),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSwitchRow({
    required String title,
    String? subtitle,
    required bool value,
    required Color themePrimary,
    required bool isDark,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const Gap(2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: themePrimary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget buildReciterOverViewWidget(
    BuildContext context,
    ReciterInfoModel reciter,
    AyahKeyManagement ayahState,
  ) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocBuilder<ReciterCubit, ReciterInfoModel>(
      builder: (context, state) {
        final playlistIdx = ayahState.ayahList.indexOf(ayahState.current);
        final currentIndex = playlistIdx >= 0 ? playlistIdx : 0;

        Widget toReturn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            getReciterWidget(
              context: context,
              audioTabScreenState: state,
              ayahKeyState: ayahState,
              currentIndex: currentIndex,
              onReciterChanged: (reciterInfoModel) async {
                final reciterCubit = context.read<ReciterCubit>();
                final audioUiCubit = context.read<AudioUiCubit>();
                final loopCubit = context.read<AudioLoopCubit>();
                final bool wasPlaying =
                    AudioPlayerManager.hasActivePlayer &&
                    AudioPlayerManager.audioPlayer.playing;

                Navigator.pop(context);

                final bool isSuccess = await reciterCubit.changeReciter(
                  reciterInfoModel,
                );

                if (!isSuccess &&
                    reciterInfoModel.hasWordSegmentsForMode(
                      ReciterCubit.currentPlaybackMode,
                    )) {
                  Fluttertoast.showToast(
                    msg:
                        "Reciter changed (word-by-word sync unavailable offline)",
                  );
                } else {
                  Fluttertoast.showToast(msg: l10n.success);
                }

                final effectiveCtx = navigatorKey.currentContext;
                if (effectiveCtx == null || !effectiveCtx.mounted) return;
                if (wasPlaying) {
                  final audioUiState = audioUiCubit.state;
                  final loopState = loopCubit.state;
                  if (ayahState.ayahList.length > 1 ||
                      loopState.isRangeActive) {
                    await AudioPlayerManager.playMultipleAyahAsPlaylist(
                      startAyahKey: ayahState.ayahList.first,
                      endAyahKey: ayahState.ayahList.last,
                      initialIndex: currentIndex,
                      isInsideQuran: audioUiState.isInsideQuranPlayer,
                      preserveRange: loopState.isRangeActive,
                      reciterInfoModel: reciterCubit.state,
                    );
                  } else {
                    await AudioPlayerManager.playSingleAyah(
                      ayahKey: ayahState.current,
                      reciterInfoModel: reciterCubit.state,
                      isInsideQuran: audioUiState.isInsideQuranPlayer,
                      preserveRange: loopState.isRangeActive,
                    );
                  }
                }
              },
            ),
            if (!state.hasWordSegments)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  "Ayah highlight active (word-by-word timing unavailable for this reciter)",
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ),
          ],
        );
        if (state.isDownloading) {
          return Container(
                decoration: BoxDecoration(
                  color: context.read<ThemeCubit>().state.primaryShade300,
                  borderRadius: BorderRadius.circular(roundedRadius),
                ),
                child: toReturn,
              )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(duration: 1200.ms, color: const Color(0x80000000))
              .animate()
              .fadeIn(duration: 1200.ms, curve: Curves.easeOutQuad);
        }
        return toReturn;
      },
    );
  }
}

class CircleJojomQuranViewOption extends StatelessWidget {
  const CircleJojomQuranViewOption({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranViewCubit, QuranViewState>(
      builder: (context, quranViewState) {
        return SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(AppLocalizations.of(context).circleJojomInQuranScript),
          value: quranViewState.circleJojom,
          activeTrackColor: context.watch<ThemeCubit>().state.primary,
          onChanged: (value) {
            context.read<QuranViewCubit>().changeCircleJojom(value);
          },
        );
      },
    );
  }
}

class QuranFontSelectionWidget extends StatelessWidget {
  final TextStyle? titleStyle;
  const QuranFontSelectionWidget({super.key, this.titleStyle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<QuranViewCubit, QuranViewState>(
      builder: (context, state) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              state.quranScriptType == QuranScriptType.uthmani
                  ? l10n.uthmaniFont
                  : l10n.indopakFont,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  titleStyle ??
                  const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ),
          const Gap(10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.grey.shade300,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: state.quranScriptType == QuranScriptType.uthmani
                      ? state.uthmaniFontName
                      : state.indopakFontName,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                  dropdownColor: isDark
                      ? const Color(0xFF1E1E1E)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.grey.shade900,
                  ),
                  items: state.quranScriptType == QuranScriptType.uthmani
                      ? const [
                          DropdownMenuItem(
                            value: "QPC_Hafs",
                            child: Text("QPC Hafs"),
                          ),
                          DropdownMenuItem(
                            value: "me_quran_volt_newmet",
                            child: Text("Me Quran"),
                          ),
                          DropdownMenuItem(
                            value: "Amiri",
                            child: Text("Amiri"),
                          ),
                          DropdownMenuItem(
                            value: "AlQalamQuranMajeedWeb",
                            child: Text("Al Qalam Quran Majeed"),
                          ),
                          DropdownMenuItem(
                            value: "Lateef",
                            child: Text("Lateef"),
                          ),
                        ]
                      : const [
                          DropdownMenuItem(
                            value: "AlQuranNeov5x1",
                            child: Text("Al Quran Neov5x1"),
                          ),
                          DropdownMenuItem(
                            value: "IndopakNastaleeq",
                            child: Text("Indopak Nastaleeq"),
                          ),
                          DropdownMenuItem(
                            value: "noorehira",
                            child: Text("Noore Hira"),
                          ),
                          DropdownMenuItem(
                            value: "noorehuda",
                            child: Text("Noore Huda"),
                          ),
                        ],
                  onChanged: (value) {
                    if (value == null) return;
                    if (state.quranScriptType == QuranScriptType.uthmani) {
                      context.read<QuranViewCubit>().changeUthmaniFontName(
                        value,
                      );
                    } else {
                      context.read<QuranViewCubit>().changeIndopakFontName(
                        value,
                      );
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
