import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";

/// Desktop edge navigation buttons (RTL-aware: left turns to next page,
/// right turns to previous page) shown inside the Mushaf reader canvas.
class MushafDesktopNavButtons extends StatelessWidget {
  final bool isVisible;
  final bool canGoNext;
  final bool canGoPrev;
  final VoidCallback onNextPage;
  final VoidCallback onPrevPage;
  final Color primaryColor;
  final bool isDark;

  const MushafDesktopNavButtons({
    super.key,
    required this.isVisible,
    required this.canGoNext,
    required this.canGoPrev,
    required this.onNextPage,
    required this.onPrevPage,
    required this.primaryColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    if (!isVisible || screenWidth < 760) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: IgnorePointer(
        ignoring: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavCircleButton(
                icon: FluentIcons.chevron_left_24_filled,
                tooltip: "Next Page (Left Arrow)",
                enabled: canGoNext,
                onTap: onNextPage,
                primaryColor: primaryColor,
                isDark: isDark,
              ),
              _NavCircleButton(
                icon: FluentIcons.chevron_right_24_filled,
                tooltip: "Previous Page (Right Arrow)",
                enabled: canGoPrev,
                onTap: onPrevPage,
                primaryColor: primaryColor,
                isDark: isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;
  final Color primaryColor;
  final bool isDark;

  const _NavCircleButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
    required this.primaryColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(24),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 160),
            opacity: enabled ? 0.92 : 0.28,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: (isDark ? const Color(0xFF1E1E1E) : Colors.white)
                    .withValues(alpha: 0.9),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.08),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: 20,
                color: enabled
                    ? primaryColor
                    : (isDark ? Colors.grey.shade600 : Colors.grey.shade400),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
