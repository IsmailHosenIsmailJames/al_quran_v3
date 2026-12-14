import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/features/collections/presentation/screens/collection_page.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/hafizi_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_state.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/madinah_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_state.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/hafizi_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/kfgqpc_v4_layout_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/madinah_mushaf_screen.dart";
import "package:al_quran_v3/src/features/quran_resources/presentation/screens/quran_resources_screen.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/jump_to_ayah/popup_jump_to_ayah.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";

/// A responsive 4-column quick action grid for core Quran navigation.
class QuranQuickActionsBar extends StatelessWidget {
  const QuranQuickActionsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final isDark = Theme.brightnessOf(context) == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    MushafState? mushafState;
    try {
      mushafState = context.watch<MushafCubit>().state;
    } catch (_) {
      mushafState = null;
    }
    IndoPakMushafState? indoPakState;
    try {
      indoPakState = context.watch<IndoPakMushafCubit>().state;
    } catch (_) {
      indoPakState = null;
    }
    IndoPakMushafState? hafiziState;
    try {
      hafiziState = context.watch<HafiziMushafCubit>().state;
    } catch (_) {
      hafiziState = null;
    }
    IndoPakMushafState? madinahState;
    try {
      madinahState = context.watch<MadinahMushafCubit>().state;
    } catch (_) {
      madinahState = null;
    }
    final bool isUthmaniDownloading =
        mushafState != null &&
        (mushafState.isDownloading || mushafState.isExtracting);
    final bool isIndoPakDownloading =
        indoPakState != null &&
        (indoPakState.isDownloading || indoPakState.isExtracting);
    final bool isHafiziDownloading =
        hafiziState != null &&
        (hafiziState.isDownloading || hafiziState.isExtracting);
    final bool isMadinahDownloading =
        madinahState != null &&
        (madinahState.isDownloading || madinahState.isExtracting);
    final double? activeProgress = isUthmaniDownloading
        ? mushafState.downloadProgress
        : (isIndoPakDownloading
              ? indoPakState.downloadProgress
              : (isHafiziDownloading
                    ? hafiziState.downloadProgress
                    : (isMadinahDownloading
                          ? madinahState.downloadProgress
                          : null)));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: _ActionTile(
              label: l10n.mushaf,
              icon: FluentIcons.book_open_24_filled,
              themeState: themeState,
              isDark: isDark,
              downloadProgress: activeProgress,
              onTap: () {
                final preferred = MushafTypePreference.getPreferredMushafType();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      switch (preferred) {
                        case MushafType.indopak:
                          return const IndopakMushafScreen();
                        case MushafType.hafizi:
                          return const HafiziMushafScreen();
                        case MushafType.madinah:
                          return const MadinahMushafScreen();
                        case MushafType.uthmani:
                          return const KfgqpcV4LayoutScreen();
                      }
                    },
                  ),
                );
              },
            ),
          ),
          const Gap(8),
          Expanded(
            child: _ActionTile(
              label: l10n.jumpToAyah,
              icon: FluentIcons.arrow_turn_down_right_20_filled,
              themeState: themeState,
              isDark: isDark,
              onTap: () async {
                await popupJumpToAyah(context: context, isAudioPlayer: false);
              },
            ),
          ),
          const Gap(8),
          Expanded(
            child: _ActionTile(
              label: l10n.pinned,
              icon: FluentIcons.bookmark_multiple_24_filled,
              themeState: themeState,
              isDark: isDark,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CollectionPage(
                      collectionType: CollectionType.pinned,
                    ),
                  ),
                );
              },
            ),
          ),
          const Gap(8),
          Expanded(
            child: _ActionTile(
              label: l10n.resources,
              icon: FluentIcons.arrow_download_24_filled,
              themeState: themeState,
              isDark: isDark,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const QuranResourcesScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final ThemeState themeState;
  final bool isDark;
  final VoidCallback onTap;
  final double? downloadProgress;

  const _ActionTile({
    required this.label,
    required this.icon,
    required this.themeState,
    required this.isDark,
    required this.onTap,
    this.downloadProgress,
  });

  @override
  Widget build(BuildContext context) {
    final int? percent = downloadProgress == null
        ? null
        : (downloadProgress! * 100).clamp(0, 100).round();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: downloadProgress != null
                ? themeState.primary.withValues(alpha: 0.45)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.grey.shade200),
          ),
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: themeState.primary.withValues(
                      alpha: isDark ? 0.2 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 19, color: themeState.primary),
                ),
                if (downloadProgress != null) ...[
                  Positioned.fill(
                    child: CircularProgressIndicator(
                      value: downloadProgress! > 0 ? downloadProgress : null,
                      strokeWidth: 2.2,
                      color: themeState.primary,
                      backgroundColor: themeState.primary.withValues(
                        alpha: 0.16,
                      ),
                    ),
                  ),
                  Positioned(
                    top: -4,
                    right: -12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: themeState.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "$percent%",
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const Gap(6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
