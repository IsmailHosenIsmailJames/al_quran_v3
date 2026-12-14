import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:material_ui/material_ui.dart";

/// Top navigation AppBar for the Mushaf reader view.
class MushafAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int currentPage;
  final bool isUiVisible;
  final VoidCallback onJumpPressed;
  final VoidCallback onDeletePressed;
  final VoidCallback onToggleFullscreen;
  final ValueChanged<bool>? onSwitchToScriptView;
  final String currentThemeMode;
  final ValueChanged<String>? onThemeSelected;
  final MushafType mushafType;
  final ValueChanged<MushafType>? onSwitchMushafType;
  final VoidCallback? onOpenMushafList;
  final bool? isDualPageSpread;
  final VoidCallback? onToggleDualPageSpread;
  final bool? isVerticalScroll;
  final VoidCallback? onToggleVerticalScroll;
  final double? zoomScale;
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final VoidCallback? onZoomReset;

  const MushafAppBar({
    super.key,
    required this.currentPage,
    required this.isUiVisible,
    required this.onJumpPressed,
    required this.onDeletePressed,
    required this.onToggleFullscreen,
    this.onSwitchToScriptView,
    this.currentThemeMode = "auto",
    this.onThemeSelected,
    this.mushafType = MushafType.uthmani,
    this.onSwitchMushafType,
    this.onOpenMushafList,
    this.isDualPageSpread,
    this.onToggleDualPageSpread,
    this.isVerticalScroll,
    this.onToggleVerticalScroll,
    this.zoomScale,
    this.onZoomIn,
    this.onZoomOut,
    this.onZoomReset,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 4);

  String _localizedOrAscii(BuildContext context, int value) {
    try {
      return localizedNumber(context, value);
    } catch (_) {
      return value.toString();
    }
  }

  String _surahTitle(BuildContext context, MushafPageDetails details) {
    try {
      return getSurahName(context, details.surahNumber);
    } catch (_) {
      return details.surahEnglishName;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final isDark = Theme.brightnessOf(context) == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final totalPages = MushafPageHelper.totalPagesFor(mushafType);
    final pageDetails = MushafPageHelper.getPageDetailsFor(
      currentPage,
      mushafType,
    );
    final screenWidth = MediaQuery.sizeOf(context).width;
    final bool isDesktop = screenWidth >= 760;
    final bool isWideDesktop = screenWidth >= 980;

    return AnimatedCrossFade(
      firstChild: Container(
        decoration: BoxDecoration(
          color: (isDark ? const Color(0xFF1A1A1A) : Colors.white).withValues(
            alpha: 0.95,
          ),
          border: Border(
            bottom: BorderSide(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.grey.shade200,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: SizedBox(
                height: kToolbarHeight + 4,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 12.0 : 4.0,
                  ),
                  child: Row(
                    children: [
                  IconButton(
                    icon: const Icon(FluentIcons.chevron_left_24_filled),
                    tooltip: l10n.back,
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: onJumpPressed,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6.0,
                          vertical: 2.0,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    _surahTitle(context, pageDetails),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white
                                          : Colors.grey.shade900,
                                    ),
                                  ),
                                ),
                                const Gap(6),
                                Text(
                                  pageDetails.surahArabicName,
                                  textDirection: TextDirection.rtl,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: themeState.primary,
                                  ),
                                ),
                              ],
                            ),
                            const Gap(1),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    "${l10n.juz} ${_localizedOrAscii(context, pageDetails.juzNumber)} • ${l10n.page} ${_localizedOrAscii(context, currentPage)}/${_localizedOrAscii(context, totalPages)}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.grey.shade400
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                                const Gap(2),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 14,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (onSwitchToScriptView != null || onSwitchMushafType != null)
                    PopupMenuButton<String>(
                      tooltip: l10n.mushaf,
                      icon: Icon(
                        FluentIcons.book_open_24_filled,
                        size: 20,
                        color: themeState.primary,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (mode) {
                        if (mode == "ayah_by_ayah") {
                          onSwitchToScriptView?.call(true);
                        } else if (mode == "reading_mode") {
                          onSwitchToScriptView?.call(false);
                        } else if (mode == "mushaf_uthmani" &&
                            mushafType != MushafType.uthmani) {
                          onSwitchMushafType?.call(MushafType.uthmani);
                        } else if (mode == "mushaf_indopak" &&
                            mushafType != MushafType.indopak) {
                          onSwitchMushafType?.call(MushafType.indopak);
                        } else if (mode == "mushaf_hafizi" &&
                            mushafType != MushafType.hafizi) {
                          onSwitchMushafType?.call(MushafType.hafizi);
                        } else if (mode == "mushaf_madinah" &&
                            mushafType != MushafType.madinah) {
                          onSwitchMushafType?.call(MushafType.madinah);
                        } else if (mode == "toggle_scroll_axis") {
                          onToggleVerticalScroll?.call();
                        }
                      },
                      itemBuilder: (context) => [
                        if (onSwitchToScriptView != null) ...[
                          const PopupMenuItem<String>(
                            value: "ayah_by_ayah",
                            child: Row(
                              children: [
                                Icon(Icons.view_headline_rounded, size: 18),
                                Gap(10),
                                Expanded(child: Text("Ayah by Ayah")),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: "reading_mode",
                            child: Row(
                              children: [
                                Icon(FluentIcons.book_24_regular, size: 18),
                                Gap(10),
                                Expanded(child: Text("Reading Mode")),
                              ],
                            ),
                          ),
                          const PopupMenuDivider(),
                        ],
                        PopupMenuItem<String>(
                          value: "mushaf_uthmani",
                          child: Row(
                            children: [
                              Icon(
                                mushafType == MushafType.uthmani
                                    ? FluentIcons.book_open_24_filled
                                    : FluentIcons.book_open_24_regular,
                                size: 18,
                                color: mushafType == MushafType.uthmani
                                    ? themeState.primary
                                    : null,
                              ),
                              const Gap(10),
                              Expanded(
                                child: Text(
                                  "${l10n.mushaf} (15-Line)",
                                  style: TextStyle(
                                    fontWeight: mushafType == MushafType.uthmani
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: mushafType == MushafType.uthmani
                                        ? themeState.primary
                                        : null,
                                  ),
                                ),
                              ),
                              if (mushafType == MushafType.uthmani)
                                Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: themeState.primary,
                                ),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: "mushaf_indopak",
                          child: Row(
                            children: [
                              Icon(
                                mushafType == MushafType.indopak
                                    ? FluentIcons.book_open_24_filled
                                    : FluentIcons.book_open_24_regular,
                                size: 18,
                                color: mushafType == MushafType.indopak
                                    ? themeState.primary
                                    : null,
                              ),
                              const Gap(10),
                              Expanded(
                                child: Text(
                                  "Indopak 13 Line",
                                  style: TextStyle(
                                    fontWeight: mushafType == MushafType.indopak
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: mushafType == MushafType.indopak
                                        ? themeState.primary
                                        : null,
                                  ),
                                ),
                              ),
                              if (mushafType == MushafType.indopak)
                                Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: themeState.primary,
                                ),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: "mushaf_hafizi",
                          child: Row(
                            children: [
                              Icon(
                                mushafType == MushafType.hafizi
                                    ? FluentIcons.book_open_24_filled
                                    : FluentIcons.book_open_24_regular,
                                size: 18,
                                color: mushafType == MushafType.hafizi
                                    ? themeState.primary
                                    : null,
                              ),
                              const Gap(10),
                              Expanded(
                                child: Text(
                                  "Indopak 15 Line",
                                  style: TextStyle(
                                    fontWeight: mushafType == MushafType.hafizi
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: mushafType == MushafType.hafizi
                                        ? themeState.primary
                                        : null,
                                  ),
                                ),
                              ),
                              if (mushafType == MushafType.hafizi)
                                Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: themeState.primary,
                                ),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: "mushaf_madinah",
                          child: Row(
                            children: [
                              Icon(
                                mushafType == MushafType.madinah
                                    ? FluentIcons.book_open_24_filled
                                    : FluentIcons.book_open_24_regular,
                                size: 18,
                                color: mushafType == MushafType.madinah
                                    ? themeState.primary
                                    : null,
                              ),
                              const Gap(10),
                              Expanded(
                                child: Text(
                                  "Madinah Mushaf",
                                  style: TextStyle(
                                    fontWeight: mushafType == MushafType.madinah
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: mushafType == MushafType.madinah
                                        ? themeState.primary
                                        : null,
                                  ),
                                ),
                              ),
                              if (mushafType == MushafType.madinah)
                                Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: themeState.primary,
                                ),
                            ],
                          ),
                        ),
                        if (onToggleVerticalScroll != null) ...[
                          const PopupMenuDivider(),
                          PopupMenuItem<String>(
                            value: "toggle_scroll_axis",
                            child: Row(
                              children: [
                                Icon(
                                  isVerticalScroll == true
                                      ? Icons.swap_horiz_rounded
                                      : Icons.swap_vert_rounded,
                                  size: 18,
                                  color: themeState.primary,
                                ),
                                const Gap(10),
                                Expanded(
                                  child: Text(
                                    isVerticalScroll == true
                                        ? "Horizontal Pages"
                                        : "Vertical Scroll",
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  if (isDesktop && onToggleVerticalScroll != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Tooltip(
                        message: isVerticalScroll == true
                            ? "Switch to Horizontal Pages"
                            : "Switch to Vertical Scroll",
                        child: IconButton(
                          icon: Icon(
                            isVerticalScroll == true
                                ? Icons.swap_vert_rounded
                                : Icons.swap_horiz_rounded,
                            size: 20,
                            color: isVerticalScroll == true
                                ? themeState.primary
                                : null,
                          ),
                          onPressed: onToggleVerticalScroll,
                        ),
                      ),
                    ),
                  if (isWideDesktop &&
                      isVerticalScroll != true &&
                      onToggleDualPageSpread != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Tooltip(
                        message: isDualPageSpread == true
                            ? "Single Page View"
                            : "2-Page Book Spread",
                        child: IconButton(
                          icon: Icon(
                            isDualPageSpread == true
                                ? FluentIcons.book_open_24_filled
                                : FluentIcons.document_one_page_24_regular,
                            size: 20,
                            color: isDualPageSpread == true
                                ? themeState.primary
                                : null,
                          ),
                          onPressed: onToggleDualPageSpread,
                        ),
                      ),
                    ),
                  if (isDesktop && (onZoomIn != null || onZoomOut != null))
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 30,
                              minHeight: 30,
                            ),
                            padding: EdgeInsets.zero,
                            tooltip: "Zoom Out (-)",
                            icon: const Icon(
                              FluentIcons.zoom_out_20_regular,
                              size: 16,
                            ),
                            onPressed: onZoomOut,
                          ),
                          InkWell(
                            onTap: onZoomReset,
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: Text(
                                "${((zoomScale ?? 1.0) * 100).round()}%",
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.grey.shade200
                                      : Colors.grey.shade800,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 30,
                              minHeight: 30,
                            ),
                            padding: EdgeInsets.zero,
                            tooltip: "Zoom In (+)",
                            icon: const Icon(
                              FluentIcons.zoom_in_20_regular,
                              size: 16,
                            ),
                            onPressed: onZoomIn,
                          ),
                        ],
                      ),
                    ),
                  IconButton(
                    icon: const Icon(
                      FluentIcons.full_screen_maximize_24_regular,
                      size: 19,
                    ),
                    tooltip: l10n.fullscreen,
                    onPressed: onToggleFullscreen,
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded, size: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (val) {
                      if (val == "delete") {
                        onDeletePressed();
                      } else if (val == "jump") {
                        onJumpPressed();
                      } else if (val == "toggle_scroll_axis") {
                        onToggleVerticalScroll?.call();
                      } else if (val == "mushaf_list") {
                        onOpenMushafList?.call();
                      } else if (val.startsWith("theme:") &&
                          onThemeSelected != null) {
                        onThemeSelected!(val.substring("theme:".length));
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: "jump",
                        child: Row(
                          children: [
                            Icon(
                              FluentIcons.navigation_24_regular,
                              size: 18,
                              color: themeState.primary,
                            ),
                            const Gap(10),
                            Expanded(
                              child: Text(
                                l10n.goToPage,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onToggleVerticalScroll != null)
                        PopupMenuItem<String>(
                          value: "toggle_scroll_axis",
                          child: Row(
                            children: [
                              Icon(
                                isVerticalScroll == true
                                    ? Icons.swap_horiz_rounded
                                    : Icons.swap_vert_rounded,
                                size: 18,
                                color: themeState.primary,
                              ),
                              const Gap(10),
                              Expanded(
                                child: Text(
                                  isVerticalScroll == true
                                      ? "Scroll: Vertical (Switch to Horizontal)"
                                      : "Scroll: Horizontal (Switch to Vertical)",
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (onThemeSelected != null) ...[
                        const PopupMenuDivider(),
                        ...<({String id, String label, Color swatch})>[
                          (
                            id: "auto",
                            label: "Paper: Auto",
                            swatch: isDark
                                ? const Color(0xFF121212)
                                : const Color(0xFFFAF6EC),
                          ),
                          (
                            id: "paper",
                            label: "Paper: Warm",
                            swatch: const Color(0xFFFAF6EC),
                          ),
                          (
                            id: "sepia",
                            label: "Paper: Sepia",
                            swatch: const Color(0xFFF3E8D2),
                          ),
                          (
                            id: "white",
                            label: "Paper: White",
                            swatch: const Color(0xFFFFFFFF),
                          ),
                          (
                            id: "dark",
                            label: "Paper: Dark",
                            swatch: const Color(0xFF121212),
                          ),
                        ].map(
                          (item) => PopupMenuItem<String>(
                            value: "theme:${item.id}",
                            child: Row(
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: item.swatch,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                                ),
                                const Gap(10),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    style: TextStyle(
                                      fontWeight: currentThemeMode == item.id
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: currentThemeMode == item.id
                                          ? themeState.primary
                                          : null,
                                    ),
                                  ),
                                ),
                                if (currentThemeMode == item.id)
                                  Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: themeState.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const PopupMenuDivider(),
                      ],
                      if (onOpenMushafList != null)
                        PopupMenuItem<String>(
                          value: "mushaf_list",
                          child: Row(
                            children: [
                              Icon(
                                FluentIcons.library_24_regular,
                                size: 18,
                                color: themeState.primary,
                              ),
                              const Gap(10),
                              const Expanded(child: Text("Mushaf Library")),
                            ],
                          ),
                        ),
                      PopupMenuItem(
                        value: "delete",
                        child: Row(
                          children: [
                            const Icon(
                              FluentIcons.delete_24_regular,
                              size: 18,
                              color: Colors.red,
                            ),
                            const Gap(10),
                            Expanded(
                              child: Text(
                                l10n.deleteMushafData,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  ),
      secondChild: const SizedBox.shrink(),
      crossFadeState: isUiVisible
          ? CrossFadeState.showFirst
          : CrossFadeState.showSecond,
      duration: const Duration(milliseconds: 200),
    );
  }
}
