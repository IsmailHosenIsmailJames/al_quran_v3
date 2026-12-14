import "dart:async";

import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_surah.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_ui_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/ayah_key_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/player_position_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/widgets/audio_controller_ui.dart";
import "package:al_quran_v3/src/features/home/presentation/cubit/quran_history_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/hafizi_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/kfgqpc_v4_layout_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/madinah_mushaf_screen.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/get_translation_with_word_by_word.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/navigation_info_model.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/script_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/surah_header_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/gen_ayahs_key.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_state.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_state.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_to_highlight.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_state.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/screens/quran_script_settings.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/auto_scroll/auto_scroll_floating_hud.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/ayah_by_ayah/ayah_by_ayah_card.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/jump_to_ayah/popup_jump_to_ayah.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/navigation/next_and_previous_navigation.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/pages_render/quran_page_renderer.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/reader/quran_page_divider.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/reader/quran_reader_app_bar_actions.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/reader/quran_reader_sidebar.dart";
import "package:al_quran_v3/src/features/surah_info/presentation/widgets/surah_info_header_builder.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:dartx/dartx_io.dart";
import "package:flutter/rendering.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:material_ui/material_ui.dart";
import "package:scrollable_positioned_list/scrollable_positioned_list.dart";

class QuranScriptView extends StatefulWidget {
  final String startKey;
  final String endKey;
  final String? toScrollKey;
  final int? currentIndex;
  final NavigationInfoModel Function(int index)? getNavigationInfo;

  const QuranScriptView({
    super.key,
    required this.startKey,
    required this.endKey,
    this.toScrollKey,
    this.currentIndex,
    this.getNavigationInfo,
  });

  @override
  State<QuranScriptView> createState() => _QuranScriptViewState();
}

class _QuranScriptViewState extends State<QuranScriptView> {
  final GlobalKey _mainContentKey = GlobalKey();
  final ItemScrollController itemScrollControllerAyahByAyah =
      ItemScrollController();
  final ItemPositionsListener itemPositionsListenerAyahByAyah =
      ItemPositionsListener.create();
  final ScrollOffsetController scrollOffsetControllerAyahByAyah =
      ScrollOffsetController();

  final ItemScrollController itemScrollControllerReadingMode =
      ItemScrollController();
  final ItemPositionsListener itemPositionsListenerReadingMode =
      ItemPositionsListener.create();
  final ScrollOffsetController scrollOffsetControllerReadingMode =
      ScrollOffsetController();

  final ItemScrollController itemScrollControllerAyahList =
      ItemScrollController();
  final ItemPositionsListener itemPositionsListenerAyahList =
      ItemPositionsListener.create();
  final ItemScrollController itemScrollControllerPagesList =
      ItemScrollController();
  final ItemPositionsListener itemPositionsListenerPagesList =
      ItemPositionsListener.create();

  StreamSubscription? _ayahKeyCubitSubscription;
  StreamSubscription? _playerPositionSubscription;
  StreamSubscription? _ayahScrollInfoSubscription;
  String? _scrolledAyahOnAudioPlay;
  int? _lastScrolledPageIndex;
  String? _lastTopAyahKey;
  int? _lastTopPageIndex;
  Timer? _historyDebounceTimer;
  Timer? _autoScrollTimer;
  bool _isAutoScrollFabVisible = true;
  AutoScrollCubit? _autoScrollCubit;
  dynamic _previousDropdownAyahKey;
  bool _isLandScape = false;
  bool _isSidebarVisible = true;
  final FocusNode _readerFocusNode = FocusNode(
    debugLabel: "QuranScriptViewFocus",
  );

  late List<String> ayahsList;
  late List<List<String>> pagesList;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _autoScrollCubit = _getAutoScrollCubit(context);
  }

  AutoScrollCubit? _getAutoScrollCubit(BuildContext context) {
    try {
      return context.read<AutoScrollCubit>();
    } catch (_) {
      try {
        if (getIt.isRegistered<AutoScrollCubit>()) {
          return getIt<AutoScrollCubit>();
        }
      } catch (_) {}
      return null;
    }
  }

  void _initAyahAndPageLists() {
    ayahsList = getListOfAyahKeyExperimental(
      startAyahKey: widget.startKey,
      endAyahKey: widget.endKey,
    );
    pagesList = groupAyahKeysByPage(ayahsList);
    prewarmAyahsTranslation(ayahsList);
  }

  int _getInitialAyahIndex() {
    final String? candidate =
        widget.toScrollKey ??
        (AudioPlayerManager.hasActivePlayer
            ? context.read<AyahKeyCubit>().state.current
            : null);
    if (candidate != null && candidate.isNotEmpty) {
      final index = ayahsList.indexOf(candidate);
      if (index != -1) return index;
    }
    return 0;
  }

  int _getInitialPageIndex() {
    final String? candidate =
        widget.toScrollKey ??
        (AudioPlayerManager.hasActivePlayer
            ? context.read<AyahKeyCubit>().state.current
            : null);
    if (candidate != null && candidate.isNotEmpty) {
      final index = pagesList.indexWhere((page) => page.contains(candidate));
      if (index != -1) return index;
    }
    return 0;
  }

  void _scrollControllerToIndex(
    ItemScrollController controller,
    int index, {
    Duration? duration,
  }) {
    if (index == -1) return;
    void perform() {
      if (!controller.isAttached) return;
      if (duration == Duration.zero) {
        controller.jumpTo(index: index, alignment: 0.15);
      } else {
        controller.scrollTo(
          index: index,
          alignment: 0.15,
          duration: duration ?? const Duration(milliseconds: 200),
        );
      }
    }

    if (controller.isAttached) {
      perform();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) perform();
      });
    }
  }

  Future<void> scrollToAyah(dynamic key, {Duration? duration}) async {
    if (key is String) {
      _scrollControllerToIndex(
        itemScrollControllerAyahByAyah,
        ayahsList.indexOf(key),
        duration: duration,
      );
    } else if (key is List<String>) {
      _scrollControllerToIndex(
        itemScrollControllerReadingMode,
        pagesList.indexOf(key),
        duration: duration,
      );
    }
  }

  void _scrollCurrentModeToAyahKey(String ayahKey, {Duration? duration}) {
    if (context.read<AyahByAyahInScrollInfoCubit>().state.isAyahByAyah) {
      scrollToAyah(ayahKey, duration: duration);
      return;
    }
    final int pageIndex = pagesList.indexWhere((p) => p.contains(ayahKey));
    if (pageIndex != -1 &&
        (duration == Duration.zero || pageIndex != _lastScrolledPageIndex)) {
      _lastScrolledPageIndex = pageIndex;
      scrollToAyah(pagesList[pageIndex], duration: duration);
    }
  }

  void _startAutoScroll() {
    final isAyahByAyah = context
        .read<AyahByAyahInScrollInfoCubit>()
        .state
        .isAyahByAyah;
    String startAyah = _lastTopAyahKey ?? widget.toScrollKey ?? widget.startKey;
    int startIndex = ayahsList.indexOf(startAyah);
    if (startIndex == -1) startIndex = 0;

    if (!isAyahByAyah && _lastTopPageIndex != null) {
      startIndex = _lastTopPageIndex!;
      if (startIndex < pagesList.length && pagesList[startIndex].isNotEmpty) {
        startAyah = pagesList[startIndex].first;
      }
    }

    if (isAyahByAyah) {
      context.read<AyahToHighlight>().changeAyah(startAyah);
    }

    context.read<AutoScrollCubit>().activate(
      initialAyahKey: startAyah,
      initialIndex: startIndex,
    );
  }

  void _startContinuousAutoScroll() {
    _autoScrollTimer?.cancel();
    if (!mounted) return;

    final autoScrollCubit = context.read<AutoScrollCubit>();
    final state = autoScrollCubit.state;
    if (!state.isActive || !state.isPlaying) return;

    final isAyahByAyah = context
        .read<AyahByAyahInScrollInfoCubit>()
        .state
        .isAyahByAyah;

    final positions =
        (isAyahByAyah
                ? itemPositionsListenerAyahByAyah
                : itemPositionsListenerReadingMode)
            .itemPositions
            .value;
    final int totalCount = isAyahByAyah ? ayahsList.length : pagesList.length;

    if (positions.isNotEmpty) {
      final lastVisible = positions.reduce((a, b) => a.index > b.index ? a : b);
      if (lastVisible.index >= totalCount &&
          lastVisible.itemTrailingEdge <= 1.0) {
        autoScrollCubit.pause();
        return;
      }
    }

    const int stepDurationMs = 200;
    const double basePixelsPerSecond = 36.0;
    final double stepOffset =
        (basePixelsPerSecond * state.speed) * (stepDurationMs / 1000.0);

    final itemController = isAyahByAyah
        ? itemScrollControllerAyahByAyah
        : itemScrollControllerReadingMode;
    final offsetController = isAyahByAyah
        ? scrollOffsetControllerAyahByAyah
        : scrollOffsetControllerReadingMode;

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
      if (mounted) _startContinuousAutoScroll();
    });
  }

  void _stopContinuousAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;

    for (final pair in [
      (itemScrollControllerAyahByAyah, scrollOffsetControllerAyahByAyah),
      (itemScrollControllerReadingMode, scrollOffsetControllerReadingMode),
    ]) {
      if (pair.$1.isAttached) {
        try {
          pair.$2.animateScroll(
            offset: 0,
            duration: const Duration(milliseconds: 1),
          );
        } catch (_) {}
      }
    }
  }

  ItemPosition? _findTopVisibleItem(ItemPositionsListener listener) {
    final positions = listener.itemPositions.value;
    ItemPosition? topItem;
    for (final p in positions) {
      if (p.itemTrailingEdge > 0.20) {
        if (topItem == null || p.itemLeadingEdge < topItem.itemLeadingEdge) {
          topItem = p;
        }
      }
    }
    return topItem;
  }

  void _scheduleHistoryUpdate({required String ayahKey, int? pageNumber}) {
    _historyDebounceTimer?.cancel();
    _historyDebounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        context.read<QuranHistoryCubit>().addHistory(
          ayahKey: ayahKey,
          pageNumber: pageNumber,
        );
      }
    });
  }

  void _onAyahByAyahScrollPositionChanged() {
    final topItem = _findTopVisibleItem(itemPositionsListenerAyahByAyah);
    if (topItem == null || topItem.index >= ayahsList.length) return;

    final String ayahKey = ayahsList[topItem.index];
    if (_lastTopAyahKey == ayahKey) return;
    _lastTopAyahKey = ayahKey;

    final int surahNumber = int.tryParse(ayahKey.split(":").first) ?? 1;
    final rawMeta = metaDataSurah["$surahNumber"];
    if (rawMeta != null) {
      context.read<AyahByAyahInScrollInfoCubit>().setData(
        surahInfoModel: SurahInfoModel.fromMap(rawMeta),
        dropdownAyahKey: ayahKey,
      );
    }

    _scheduleHistoryUpdate(ayahKey: ayahKey);

    final autoScrollCubit = _getAutoScrollCubit(context);
    if (autoScrollCubit != null && autoScrollCubit.state.isActive) {
      context.read<AyahToHighlight>().changeAyah(ayahKey);
      autoScrollCubit.updateCurrentIndex(topItem.index, ayahKey: ayahKey);
    }
  }

  void _onReadingModeScrollPositionChanged() {
    final topItem = _findTopVisibleItem(itemPositionsListenerReadingMode);
    if (topItem == null || topItem.index >= pagesList.length) return;

    final int pageIdx = topItem.index;
    if (_lastTopPageIndex == pageIdx) return;
    _lastTopPageIndex = pageIdx;

    final List<String> currentPage = pagesList[pageIdx];
    final String firstAyah = currentPage.first;
    final int surahNumber = int.tryParse(firstAyah.split(":").first) ?? 1;
    final int pageNumber = getPageNumber(firstAyah) ?? 0;

    final rawMeta = metaDataSurah["$surahNumber"];
    if (rawMeta != null) {
      context.read<AyahByAyahInScrollInfoCubit>().setData(
        surahInfoModel: SurahInfoModel.fromMap(rawMeta),
        dropdownAyahKey: currentPage,
      );
    }

    _scheduleHistoryUpdate(ayahKey: firstAyah, pageNumber: pageNumber);

    final autoScrollCubit = _getAutoScrollCubit(context);
    if (autoScrollCubit != null && autoScrollCubit.state.isActive) {
      autoScrollCubit.updateCurrentIndex(pageIdx, ayahKey: firstAyah);
    }
  }

  @override
  void dispose() {
    itemPositionsListenerAyahByAyah.itemPositions.removeListener(
      _onAyahByAyahScrollPositionChanged,
    );
    itemPositionsListenerReadingMode.itemPositions.removeListener(
      _onReadingModeScrollPositionChanged,
    );
    _historyDebounceTimer?.cancel();
    _stopContinuousAutoScroll();
    _ayahKeyCubitSubscription?.cancel();
    _playerPositionSubscription?.cancel();
    _ayahScrollInfoSubscription?.cancel();
    _readerFocusNode.dispose();
    try {
      _autoScrollCubit?.deactivate();
    } catch (_) {}
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant QuranScriptView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool rangeChanged =
        widget.startKey != oldWidget.startKey ||
        widget.endKey != oldWidget.endKey;
    if (rangeChanged) {
      _initAyahAndPageLists();
      _lastTopAyahKey = null;
      _lastTopPageIndex = null;
    }

    if (widget.toScrollKey != null &&
        (widget.toScrollKey != oldWidget.toScrollKey || rangeChanged)) {
      final target = widget.toScrollKey!;
      context.read<AyahToHighlight>().changeAyah(target);
      final int surahNumber = int.tryParse(target.split(":").first) ?? 1;
      final rawMeta = metaDataSurah["$surahNumber"];
      if (rawMeta != null) {
        context.read<AyahByAyahInScrollInfoCubit>().setData(
          surahInfoModel: SurahInfoModel.fromMap(rawMeta),
          dropdownAyahKey: target,
        );
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _scrollCurrentModeToAyahKey(target, duration: Duration.zero);
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _initAyahAndPageLists();

    itemPositionsListenerAyahByAyah.itemPositions.addListener(
      _onAyahByAyahScrollPositionChanged,
    );
    itemPositionsListenerReadingMode.itemPositions.addListener(
      _onReadingModeScrollPositionChanged,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _ayahScrollInfoSubscription = context
          .read<AyahByAyahInScrollInfoCubit>()
          .stream
          .listen((event) {
            if (!mounted || !_isLandScape) return;
            if (_previousDropdownAyahKey != event.dropdownAyahKey) {
              final dynamic key = event.dropdownAyahKey;
              if (key is String) {
                _syncSidebarScroll(
                  index: ayahsList.indexOf(key),
                  listener: itemPositionsListenerAyahList,
                  controller: itemScrollControllerAyahList,
                );
              } else if (key is List<String>) {
                _syncSidebarScroll(
                  index: pagesList.indexOf(key),
                  listener: itemPositionsListenerPagesList,
                  controller: itemScrollControllerPagesList,
                );
              }
            }
            _previousDropdownAyahKey = event.dropdownAyahKey;
          });
    });

    _ayahKeyCubitSubscription = context.read<AyahKeyCubit>().stream.listen((
      event,
    ) {
      if (!mounted) return;
      final audioUiState = context.read<AudioUiCubit>().state;
      final bool isInsidePlayer =
          audioUiState.showUi && audioUiState.isInsideQuranPlayer;
      final bool isPreamble =
          context.read<PlayerPositionCubit>().state.isPreambleActive;
      if (isInsidePlayer) {
        if (isPreamble) {
          context.read<AyahToHighlight>().clear();
        } else {
          context.read<AyahToHighlight>().changeAyah(event.current);
        }
      }

      if (!context.read<QuranViewCubit>().state.scrollWithRecitation ||
          !isInsidePlayer ||
          isPreamble) {
        return;
      }

      if (_scrolledAyahOnAudioPlay == event.current) return;
      _scrollCurrentModeToAyahKey(event.current);
      _scrolledAyahOnAudioPlay = event.current;
    });

    _playerPositionSubscription = context
        .read<PlayerPositionCubit>()
        .stream
        .distinct((prev, curr) => prev.isPreambleActive == curr.isPreambleActive)
        .listen((posState) {
          if (!mounted || !AudioPlayerManager.hasActivePlayer) return;
          final audioUiState = context.read<AudioUiCubit>().state;
          final bool isInsidePlayer =
              audioUiState.showUi && audioUiState.isInsideQuranPlayer;
          if (!isInsidePlayer) return;

          if (posState.isPreambleActive) {
            context.read<AyahToHighlight>().clear();
            return;
          }

          final currentAyah = context.read<AyahKeyCubit>().state.current;
          if (currentAyah.isEmpty) return;
          context.read<AyahToHighlight>().changeAyah(currentAyah);

          if (context.read<QuranViewCubit>().state.scrollWithRecitation &&
              _scrolledAyahOnAudioPlay != currentAyah) {
            _scrollCurrentModeToAyahKey(currentAyah);
            _scrolledAyahOnAudioPlay = currentAyah;
          }
        });

    final String initialAyah = widget.toScrollKey ?? widget.startKey;
    final int initialSurahNumber =
        int.tryParse(initialAyah.split(":").first) ?? 1;
    final rawMeta = metaDataSurah["$initialSurahNumber"];
    if (rawMeta != null) {
      context.read<AyahByAyahInScrollInfoCubit>().setData(
        surahInfoModel: SurahInfoModel.fromMap(rawMeta),
        dropdownAyahKey: initialAyah,
      );
    }

    if (widget.toScrollKey != null) {
      context.read<AyahToHighlight>().changeAyah(widget.toScrollKey!);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final String? targetAyah = widget.toScrollKey;
      if (targetAyah != null) {
        context.read<AyahToHighlight>().changeAyah(targetAyah);
        _scrollCurrentModeToAyahKey(targetAyah, duration: Duration.zero);
      } else if (AudioPlayerManager.hasActivePlayer) {
        final currentPlayingAyah = context.read<AyahKeyCubit>().state.current;
        if (currentPlayingAyah.isNotEmpty &&
            ayahsList.contains(currentPlayingAyah)) {
          _scrollCurrentModeToAyahKey(
            currentPlayingAyah,
            duration: Duration.zero,
          );
        }
      }
    });
  }

  void _syncSidebarScroll({
    required int index,
    required ItemPositionsListener listener,
    required ItemScrollController controller,
  }) {
    if (index == -1 || !controller.isAttached) return;
    if (!isItemVisible(listener, index)) {
      controller.scrollTo(
        index: index,
        duration: const Duration(milliseconds: 200),
        alignment: 0.5,
      );
    }
  }

  bool _isTypingInTextField() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx == null) return false;
    return ctx.widget is EditableText ||
        ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  void _scrollReaderByOffset(
    double offset, {
    Duration duration = const Duration(milliseconds: 80),
  }) {
    final bool isAyahByAyah = context
        .read<AyahByAyahInScrollInfoCubit>()
        .state
        .isAyahByAyah;
    if (_autoScrollCubit?.state.isPlaying == true) {
      _autoScrollCubit?.pauseByTouch();
    }

    final itemController = isAyahByAyah
        ? itemScrollControllerAyahByAyah
        : itemScrollControllerReadingMode;
    final offsetController = isAyahByAyah
        ? scrollOffsetControllerAyahByAyah
        : scrollOffsetControllerReadingMode;

    if (itemController.isAttached) {
      try {
        offsetController.animateScroll(
          offset: offset,
          duration: duration,
          curve: Curves.easeOut,
        );
      } catch (_) {}
    }
  }

  void _jumpToBoundary({required bool toEnd}) {
    final bool isAyahByAyah = context
        .read<AyahByAyahInScrollInfoCubit>()
        .state
        .isAyahByAyah;
    if (isAyahByAyah) {
      if (ayahsList.isEmpty) return;
      _scrollControllerToIndex(
        itemScrollControllerAyahByAyah,
        toEnd ? ayahsList.length - 1 : 0,
      );
    } else {
      if (pagesList.isEmpty) return;
      _scrollControllerToIndex(
        itemScrollControllerReadingMode,
        toEnd ? pagesList.length - 1 : 0,
      );
    }
  }

  KeyEventResult _handleKeyEvent(
    BuildContext context,
    bool isWide,
    KeyEvent event,
  ) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (_isTypingInTextField()) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    final bool hasModifier =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isAltPressed;

    if (key == LogicalKeyboardKey.arrowDown) {
      _scrollReaderByOffset(120.0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _scrollReaderByOffset(-120.0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageDown) {
      _scrollReaderByOffset(
        MediaQuery.sizeOf(context).height * 0.8,
        duration: const Duration(milliseconds: 180),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageUp) {
      _scrollReaderByOffset(
        -MediaQuery.sizeOf(context).height * 0.8,
        duration: const Duration(milliseconds: 180),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space && !hasModifier) {
      final double pageStep = MediaQuery.sizeOf(context).height * 0.8;
      _scrollReaderByOffset(
        HardwareKeyboard.instance.isShiftPressed ? -pageStep : pageStep,
        duration: const Duration(milliseconds: 180),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home && !hasModifier) {
      _jumpToBoundary(toEnd: false);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end && !hasModifier) {
      _jumpToBoundary(toEnd: true);
      return KeyEventResult.handled;
    }

    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    void toggleSidebar() {
      if (isWide) setState(() => _isSidebarVisible = !_isSidebarVisible);
    }

    void openJumpDialog() {
      popupJumpToAyah(
        context: context,
        isAudioPlayer: false,
        onSelectAyah: (ayahKey) => scrollToAyah(ayahKey),
      );
    }

    if (key == LogicalKeyboardKey.bracketLeft && !hasModifier) {
      toggleSidebar();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyB &&
        (HardwareKeyboard.instance.isControlPressed ||
            HardwareKeyboard.instance.isMetaPressed)) {
      toggleSidebar();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyV && !hasModifier) {
      context.read<AyahByAyahInScrollInfoCubit>().toggleView();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyS && !hasModifier) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => QuranScriptSettings(
            asPage: true,
            currentPage: _getCurrentMushafPage(context),
          ),
        ),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyJ &&
        (HardwareKeyboard.instance.isControlPressed ||
            HardwareKeyboard.instance.isMetaPressed)) {
      openJumpDialog();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  bool _handleScrollNotification(
    ScrollNotification notification,
    AutoScrollCubit? autoScrollCubit,
  ) {
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      autoScrollCubit?.pauseByTouch();
    }

    final isAutoScrollActive = autoScrollCubit?.state.isActive ?? false;
    if (!isAutoScrollActive) {
      if (notification is UserScrollNotification) {
        if (notification.direction == ScrollDirection.reverse &&
            _isAutoScrollFabVisible) {
          setState(() => _isAutoScrollFabVisible = false);
        } else if (notification.direction == ScrollDirection.forward &&
            !_isAutoScrollFabVisible) {
          setState(() => _isAutoScrollFabVisible = true);
        }
      } else if (notification is ScrollUpdateNotification &&
          notification.dragDetails != null &&
          notification.scrollDelta != null) {
        final delta = notification.scrollDelta!;
        if (delta > 8.0 && _isAutoScrollFabVisible) {
          setState(() => _isAutoScrollFabVisible = false);
        } else if (delta < -8.0 && !_isAutoScrollFabVisible) {
          setState(() => _isAutoScrollFabVisible = true);
        }
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeState themeState = context.watch<ThemeCubit>().state;
    final autoScrollCubit = _getAutoScrollCubit(context);
    final double width = MediaQuery.of(context).size.width;
    final bool isWide = width >= 768;
    _isLandScape = isWide && _isSidebarVisible;

    final mainContent = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (!_readerFocusNode.hasFocus) {
          _readerFocusNode.requestFocus();
        }
      },
      child: Stack(
        key: _mainContentKey,
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (n) =>
                _handleScrollNotification(n, autoScrollCubit),
            child: _buildReaderList(),
          ),
          const SafeArea(
            child: Align(
              alignment: Alignment.bottomRight,
              child: AudioControllerUi(),
            ),
          ),
          AutoScrollFloatingHud(
            isFabVisible: _isAutoScrollFabVisible,
            onTrigger: () {
              setState(() => _isAutoScrollFabVisible = true);
              _startAutoScroll();
            },
            onDismiss: () {
              setState(() => _isAutoScrollFabVisible = true);
              _stopContinuousAutoScroll();
            },
          ),
        ],
      ),
    );

    final scaffoldContent = Focus(
      focusNode: _readerFocusNode,
      autofocus: true,
      onKeyEvent: (node, event) => _handleKeyEvent(context, isWide, event),
      child: Scaffold(
        extendBodyBehindAppBar: false,
        appBar: AppBar(
          leadingWidth: isWide ? 96 : null,
          leading: isWide
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BackButton(),
                    Tooltip(
                      message: _isSidebarVisible
                          ? "Hide sidebar (Ctrl+B)"
                          : "Show sidebar (Ctrl+B)",
                      child: IconButton(
                        icon: Icon(
                          _isSidebarVisible
                              ? Icons.menu_open_rounded
                              : Icons.menu_rounded,
                        ),
                        onPressed: () => setState(
                          () => _isSidebarVisible = !_isSidebarVisible,
                        ),
                      ),
                    ),
                  ],
                )
              : null,
          title: const QuranReaderAppBarTitle(),
          actions: [
            QuranReaderSurahInfoButton(themeState: themeState),
            QuranReaderAyahDropdown(
              themeState: themeState,
              ayahsList: ayahsList,
              pagesList: pagesList,
              onSelect: scrollToAyah,
            ),
            QuranReaderViewModeButton(
              themeState: themeState,
              onOpenMushaf: (type) => _openInMushaf(context, type),
            ),
            QuranReaderSettingsButton(
              themeState: themeState,
              getCurrentPage: () => _getCurrentMushafPage(context),
            ),
          ],
        ),
        body: _isLandScape
            ? Row(
                children: [
                  SafeArea(
                    right: false,
                    bottom: false,
                    top: false,
                    left: true,
                    child: QuranReaderSidebar(
                      themeState: themeState,
                      ayahsList: ayahsList,
                      pagesList: pagesList,
                      itemScrollControllerAyahList:
                          itemScrollControllerAyahList,
                      itemPositionsListenerAyahList:
                          itemPositionsListenerAyahList,
                      itemScrollControllerPagesList:
                          itemScrollControllerPagesList,
                      itemPositionsListenerPagesList:
                          itemPositionsListenerPagesList,
                      onScrollToTarget: scrollToAyah,
                      onOpenSurah: (surahId, targetAyahKey) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => QuranScriptView(
                              startKey: "$surahId:1",
                              endKey: getEndAyahKeyFromSurahNumber(surahId),
                              toScrollKey: targetAyahKey,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const VerticalDivider(width: 1, thickness: 1),
                  Expanded(child: mainContent),
                ],
              )
            : mainContent,
      ),
    );

    if (autoScrollCubit == null) {
      return scaffoldContent;
    }

    return BlocListener<AutoScrollCubit, AutoScrollState>(
      bloc: autoScrollCubit,
      listenWhen: (previous, current) =>
          previous.isPlaying != current.isPlaying ||
          previous.speed != current.speed ||
          previous.isActive != current.isActive,
      listener: (context, autoScrollState) {
        if (autoScrollState.isActive && autoScrollState.isPlaying) {
          _startContinuousAutoScroll();
        } else {
          _stopContinuousAutoScroll();
        }

        if (!autoScrollState.isActive) {
          if (!_isAutoScrollFabVisible) {
            setState(() => _isAutoScrollFabVisible = true);
          }
          context.read<AyahToHighlight>().clear();
        }
      },
      child: scaffoldContent,
    );
  }

  Widget _buildReaderList() {
    const double topPadding = 6;

    return BlocBuilder<
      AyahByAyahInScrollInfoCubit,
      AyahByAyahInScrollInfoState
    >(
      buildWhen: (previous, current) =>
          previous.isAyahByAyah != current.isAyahByAyah,
      builder: (context, state) {
        if (state.isAyahByAyah) {
          return ScrollablePositionedList.builder(
            key: const ValueKey("ayah_by_ayah_list"),
            itemScrollController: itemScrollControllerAyahByAyah,
            itemPositionsListener: itemPositionsListenerAyahByAyah,
            scrollOffsetController: scrollOffsetControllerAyahByAyah,
            initialScrollIndex: _getInitialAyahIndex(),
            initialAlignment: 0.15,
            itemCount: ayahsList.length + 1,
            padding: const EdgeInsets.only(top: topPadding, bottom: 100),
            itemBuilder: (context, index) => _buildAyahByAyahItem(index),
          );
        }

        return ScrollablePositionedList.builder(
          key: const ValueKey("reading_mode_list"),
          itemScrollController: itemScrollControllerReadingMode,
          itemPositionsListener: itemPositionsListenerReadingMode,
          scrollOffsetController: scrollOffsetControllerReadingMode,
          initialScrollIndex: _getInitialPageIndex(),
          initialAlignment: 0.15,
          itemCount: pagesList.length + 1,
          padding: const EdgeInsets.only(top: topPadding, bottom: 100),
          itemBuilder: (context, index) => _buildReadingModeItem(index),
        );
      },
    );
  }

  Widget _buildAyahByAyahItem(int index) {
    if (index == ayahsList.length) {
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: NextAndPreviousNavigation(widget: widget),
        ),
      );
    }

    final ayahKey = ayahsList[index];
    final ayahKeySplit = ayahKey.split(":");
    final int surahNumber = ayahKeySplit.first.toInt();
    final int ayahNumber = ayahKeySplit.last.toInt();
    final int lastSurahNumber = ayahsList.last.split(":").first.toInt();
    final String surahEndAyahKey = surahNumber == lastSurahNumber
        ? ayahsList.last
        : getEndAyahKeyFromSurahNumber(surahNumber);
    final bool isSurahHeadingIncluded = ayahNumber == 1;
    final int pageNumber = getPageNumber(ayahKey) ?? 0;
    final bool isPageStart =
        index == 0 || pageNumber != (getPageNumber(ayahsList[index - 1]) ?? 0);

    final TranslationWithWordByWord? translationData = getTranslationFromCache(
      ayahKey,
    );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Column(
          children: [
            if (isSurahHeadingIncluded)
              SurahInfoHeaderBuilder(
                headerInfoModel: SurahHeaderInfoModel(
                  surahInfoModel: SurahInfoModel.fromMap(
                    metaDataSurah["$surahNumber"]!,
                  ),
                  startAyahKey: ayahKey,
                  endAyahKey: surahEndAyahKey,
                ),
              ),
            if (isPageStart) QuranPageDivider(pageNumber: pageNumber),
            if (translationData != null)
              AyahByAyahCard(
                ayahKey: ayahKey,
                translationListWithInfo: translationData.translationList,
                wordByWord: translationData.wordByWord ?? [],
              )
            else
              FutureBuilder<TranslationWithWordByWord>(
                future: getTranslationWithWordByWord(ayahKey),
                builder: (context, asyncSnapshot) {
                  if (asyncSnapshot.connectionState != ConnectionState.done) {
                    return const SizedBox(height: 180);
                  }
                  return AyahByAyahCard(
                    ayahKey: ayahKey,
                    translationListWithInfo:
                        asyncSnapshot.data?.translationList ?? [],
                    wordByWord: asyncSnapshot.data?.wordByWord ?? [],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadingModeItem(int index) {
    if (index == pagesList.length) {
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: NextAndPreviousNavigation(widget: widget),
        ),
      );
    }

    final List<String> currentPage = pagesList[index];
    final String firstAyah = currentPage.first;
    final int pageNumber = getPageNumber(firstAyah) ?? 0;
    final int surahNumber = firstAyah.split(":").first.toInt();

    String? surahEndAyahKey;
    final String expectedSurahEnd = getEndAyahKeyFromSurahNumber(surahNumber);
    for (int i = index; i < pagesList.length; i++) {
      if (pagesList[i].last == expectedSurahEnd) {
        surahEndAyahKey = pagesList[i].last;
        break;
      }
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Column(
          children: [
            if (firstAyah.split(":").last == "1" || index == 0)
              SurahInfoHeaderBuilder(
                headerInfoModel: SurahHeaderInfoModel(
                  surahInfoModel: SurahInfoModel.fromMap(
                    metaDataSurah["$surahNumber"]!,
                  ),
                  startAyahKey: firstAyah,
                  endAyahKey: surahEndAyahKey ?? currentPage.last,
                ),
              ),
            QuranPageDivider(pageNumber: pageNumber),
            BlocBuilder<QuranViewCubit, QuranViewState>(
              builder: (context, quranViewState) {
                final bool isUthmani =
                    quranViewState.quranScriptType == QuranScriptType.uthmani;
                final TextStyle baseTextStyle = TextStyle(
                  fontSize: quranViewState.fontSize,
                  height: quranViewState.lineHeight,
                  fontFamily: isUthmani
                      ? quranViewState.uthmaniFontName
                      : quranViewState.indopakFontName,
                );
                return QuranPagesRenderer(
                  ayahsKey: currentPage,
                  baseTextStyle: baseTextStyle,
                  isUthmani: isUthmani,
                  enableWordByWordHighlight:
                      quranViewState.enableWordByWordHighlight,
                  tajweedColorEnable: isUthmani
                      ? quranViewState.useTajweedOnUthmani
                      : quranViewState.useTajweedOnIndopak,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getCurrentAyahKey(BuildContext context) {
    final dropdownKey = context
        .read<AyahByAyahInScrollInfoCubit>()
        .state
        .dropdownAyahKey;
    String? candidateKey = _lastTopAyahKey;
    if (candidateKey == null) {
      if (dropdownKey is String && dropdownKey.isNotEmpty) {
        candidateKey = dropdownKey;
      } else if (dropdownKey is List<String> && dropdownKey.isNotEmpty) {
        candidateKey = dropdownKey.first;
      }
    }
    return candidateKey ?? widget.toScrollKey ?? widget.startKey;
  }

  int _getCurrentMushafPage(BuildContext context) {
    return getPageNumber(_getCurrentAyahKey(context)) ?? 1;
  }

  void _openInMushaf(BuildContext context, MushafType type) {
    MushafTypePreference.setPreferredMushafType(type);
    final ayahKey = _getCurrentAyahKey(context);
    final page = MushafPageHelper.getPageForAyahKey(ayahKey, type);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) {
          switch (type) {
            case MushafType.indopak:
              return IndopakMushafScreen(initialPage: page, autoDownload: true);
            case MushafType.hafizi:
              return HafiziMushafScreen(initialPage: page, autoDownload: true);
            case MushafType.madinah:
              return MadinahMushafScreen(initialPage: page, autoDownload: true);
            case MushafType.uthmani:
              return KfgqpcV4LayoutScreen(initialPage: page, autoDownload: true);
          }
        },
      ),
    );
  }

  bool isItemVisible(ItemPositionsListener listener, int index) {
    final positions = listener.itemPositions.value;
    for (final position in positions) {
      if (position.index == index) {
        return position.itemLeadingEdge >= 0 && position.itemTrailingEdge <= 1;
      }
    }
    return false;
  }
}
