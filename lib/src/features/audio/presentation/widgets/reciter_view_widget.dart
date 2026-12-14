import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/features/audio/data/models/ayahkey_management_model.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_loop_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/screens/audio_download_screen.dart";
import "package:al_quran_v3/src/features/audio/presentation/screens/audio_settings.dart";
import "package:al_quran_v3/src/features/audio/presentation/widgets/popup_ayah_range_selector.dart";
import "package:al_quran_v3/src/features/audio/presentation/widgets/reciter_overview.dart";
import "package:dartx/dartx.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";

Widget getReciterViewWidget(
  BuildContext context,
  AyahKeyManagement ayahKeyState,
  int currentIndex, {
  bool showSettingsIconButton = true,
  bool showDownloadIconButton = kIsWeb ? false : true,
  bool showRangeButton = true,
}) {
  final themeState = context.watch<ThemeCubit>().state;
  final l10n = AppLocalizations.of(context);
  final isDark = Theme.of(context).brightness == Brightness.dark;

  final List<Widget> actionButtons = [
    if (showSettingsIconButton)
      _buildReciterActionCircleButton(
        tooltip: l10n.audioSettings,
        icon: Icon(
          FluentIcons.settings_20_regular,
          size: 18,
          color: themeState.primary,
        ),
        themeState: themeState,
        isDark: isDark,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AudioSettings(needAppBar: true),
            ),
          );
        },
      ),
    if (showDownloadIconButton)
      _buildReciterActionCircleButton(
        tooltip: l10n.download,
        icon: Icon(
          FluentIcons.arrow_download_20_regular,
          size: 18,
          color: themeState.primary,
        ),
        themeState: themeState,
        isDark: isDark,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AudioDownloadScreen(),
            ),
          );
        },
      ),
    if (showRangeButton)
      BlocBuilder<AudioLoopCubit, AudioLoopState>(
        builder: (context, loopState) {
          return _buildReciterActionCircleButton(
            tooltip: "Ayah Range & Memorization",
            highlighted: loopState.isRangeActive,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.playlist_play_rounded,
                  size: 20,
                  color: loopState.isRangeActive
                      ? Colors.white
                      : themeState.primary,
                ),
                if (loopState.isRangeActive)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.amberAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            themeState: themeState,
            isDark: isDark,
            onPressed: () {
              final surahNumber = ayahKeyState.current.split(":")[0].toInt();
              final ayahNumber = ayahKeyState.current.split(":")[1].toInt();
              popupAyahRangeSelector(
                context,
                initialSurah: surahNumber,
                initialStartAyah: ayahNumber,
              );
            },
          );
        },
      ),
  ];

  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        child: BlocBuilder<ReciterCubit, ReciterInfoModel>(
          builder: (context, reciter) {
            return getReciterWidget(
              context: context,
              audioTabScreenState: reciter,
              ayahKeyState: ayahKeyState,
              currentIndex: currentIndex,
            );
          },
        ),
      ),
      if (actionButtons.isNotEmpty) ...[
        const Gap(8),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < actionButtons.length; i++) ...[
              if (i > 0) const Gap(5),
              actionButtons[i],
            ],
          ],
        ),
      ],
    ],
  );
}

Widget _buildReciterActionCircleButton({
  required String tooltip,
  required Widget icon,
  required ThemeState themeState,
  required bool isDark,
  required VoidCallback onPressed,
  bool highlighted = false,
}) {
  return Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
      color: highlighted
          ? themeState.primary
          : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
      shape: BoxShape.circle,
      border: Border.all(
        color: highlighted
            ? themeState.primary
            : (isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.grey.shade200),
      ),
      boxShadow: [
        if (!isDark)
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
      ],
    ),
    child: IconButton(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 34, height: 34),
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
      icon: icon,
    ),
  );
}
