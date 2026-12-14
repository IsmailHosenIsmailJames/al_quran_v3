import "dart:async";

import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_state.dart";
import "package:flutter/rendering.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";
import "package:scrollable_positioned_list/scrollable_positioned_list.dart";

/// Persisted reading scroll axis preference shared across all Mushaf readers.
///
/// Vertical scrolling is enabled by default so users can read continuously and
/// use Auto-Scroll out of the box, while keeping an option to switch back to
/// horizontal page-swipe / 2-page spread mode.
class MushafScrollModePreference {
  MushafScrollModePreference._();

  static const String hiveKey = "mushaf_scroll_vertical";

  static bool isVertical() {
    if (Hive.isBoxOpen("user")) {
      return Hive.box("user").get(hiveKey, defaultValue: true) == true;
    }
    return true;
  }

  static Future<void> setVertical(bool vertical) async {
    if (Hive.isBoxOpen("user")) {
      await Hive.box("user").put(hiveKey, vertical);
    }
  }
}

/// Reusable driver that connects a Mushaf vertical [ScrollablePositionedList]
/// to the app-wide [AutoScrollCubit] and [AutoScrollFloatingHud].
///
/// Designed so Indo-Pak, Madani 15-Line Native, and any future vertical image
/// Mushaf share identical continuous auto-scroll pacing, pause-on-touch,
/// FAB reveal/hide behavior, and top-visible-page tracking without duplication.
class MushafVerticalAutoScrollDriver {
  static const int stepDurationMs = 200;
  static const double basePixelsPerSecond = 36.0;

  Timer? _autoScrollTimer;
  bool isFabVisible = true;

  /// Reads [AutoScrollCubit] safely if provided in the widget tree.
  static AutoScrollCubit? maybeReadCubit(BuildContext context) {
    try {
      return context.read<AutoScrollCubit>();
    } catch (_) {
      return null;
    }
  }

  /// Starts or continues smooth downward auto-scrolling on the attached list.
  void startContinuousScroll({
    required bool Function() isMounted,
    required AutoScrollCubit cubit,
    required ItemScrollController itemController,
    required ScrollOffsetController offsetController,
    required ItemPositionsListener positionsListener,
    required int totalPages,
  }) {
    _autoScrollTimer?.cancel();
    if (!isMounted()) return;

    final AutoScrollState state = cubit.state;
    if (!state.isActive || !state.isPlaying) return;

    final positions = positionsListener.itemPositions.value;
    if (positions.isNotEmpty) {
      final lastVisible = positions.reduce((a, b) => a.index > b.index ? a : b);
      if (lastVisible.index >= totalPages - 1 &&
          lastVisible.itemTrailingEdge <= 1.0) {
        cubit.pause();
        return;
      }
    }

    final double stepOffset =
        (basePixelsPerSecond * state.speed) * (stepDurationMs / 1000.0);

    if (itemController.isAttached) {
      try {
        offsetController.animateScroll(
          offset: stepOffset,
          duration: const Duration(milliseconds: stepDurationMs),
          curve: Curves.linear,
        );
      } catch (_) {}
    }

    _autoScrollTimer = Timer(const Duration(milliseconds: stepDurationMs), () {
      if (!isMounted()) return;
      startContinuousScroll(
        isMounted: isMounted,
        cubit: cubit,
        itemController: itemController,
        offsetController: offsetController,
        positionsListener: positionsListener,
        totalPages: totalPages,
      );
    });
  }

  /// Cancels active auto-scroll ticks and halts any in-flight offset glide.
  void stopContinuousScroll({
    ItemScrollController? itemController,
    ScrollOffsetController? offsetController,
  }) {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;

    if (itemController != null &&
        offsetController != null &&
        itemController.isAttached) {
      try {
        offsetController.animateScroll(
          offset: 0,
          duration: const Duration(milliseconds: 1),
          curve: Curves.linear,
        );
      } catch (_) {}
    }
  }

  /// Handles scroll notifications for touch-to-pause and FAB auto-hide/show.
  bool handleScrollNotification({
    required ScrollNotification notification,
    required AutoScrollCubit? autoScrollCubit,
    required ValueChanged<bool> onFabVisibilityChanged,
  }) {
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      autoScrollCubit?.pauseByTouch();
    }

    final isAutoScrollActive = autoScrollCubit?.state.isActive ?? false;
    if (!isAutoScrollActive) {
      if (notification is UserScrollNotification) {
        if (notification.direction == ScrollDirection.reverse && isFabVisible) {
          isFabVisible = false;
          onFabVisibilityChanged(false);
        } else if (notification.direction == ScrollDirection.forward &&
            !isFabVisible) {
          isFabVisible = true;
          onFabVisibilityChanged(true);
        }
      } else if (notification is ScrollUpdateNotification &&
          notification.dragDetails != null &&
          notification.scrollDelta != null) {
        final delta = notification.scrollDelta!;
        if (delta > 8.0 && isFabVisible) {
          isFabVisible = false;
          onFabVisibilityChanged(false);
        } else if (delta < -8.0 && !isFabVisible) {
          isFabVisible = true;
          onFabVisibilityChanged(true);
        }
      }
    }
    return false;
  }

  /// Computes the primary 1-based page number currently occupying the
  /// viewport's upper-middle reading focal line (`anchor = 0.35`).
  static int? computePrimaryVisiblePage(
    Iterable<ItemPosition> positions, {
    required int totalPages,
  }) {
    if (positions.isEmpty) return null;
    const double anchor = 0.35;
    ItemPosition? bestCovering;
    ItemPosition? closest;
    double bestDistance = double.infinity;

    for (final pos in positions) {
      if (pos.index < 0 || pos.index >= totalPages) continue;
      if (pos.itemLeadingEdge <= anchor && pos.itemTrailingEdge >= anchor) {
        bestCovering = pos;
        break;
      }
      final mid = (pos.itemLeadingEdge + pos.itemTrailingEdge) / 2.0;
      final dist = (mid - anchor).abs();
      if (dist < bestDistance) {
        bestDistance = dist;
        closest = pos;
      }
    }

    final chosen = bestCovering ?? closest;
    if (chosen == null) return null;
    return (chosen.index + 1).clamp(1, totalPages);
  }

  void dispose() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
  }
}
