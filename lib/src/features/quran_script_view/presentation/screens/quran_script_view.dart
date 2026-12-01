import "dart:async";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_ui_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/ayah_key_cubit.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/quran_pages_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_state.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_to_highlight.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/navigation_info_model.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/surah_header_info.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/kfgqpc_v4_layout_screen.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/screens/quran_script_settings.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/navigation/next_and_previous_navigation.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_state.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/page_info_model.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:al_quran_v3/src/features/surah_list/domain/utils/filter_surah.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/gen_ayahs_key.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/get_translation_with_word_by_word.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/ayah_by_ayah/ayah_by_ayah_card.dart";
import "package:al_quran_v3/src/features/home/presentation/cubit/quran_history_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/script_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/jump_to_ayah/popup_jump_to_ayah.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/pages_render/quran_page_renderer.dart";
import "package:al_quran_v3/src/features/surah_info/presentation/widgets/surah_info_header_builder.dart";
import "package:dartx/dartx_io.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter/rendering.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:scrollable_positioned_list/scrollable_positioned_list.dart";

import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/features/audio/presentation/widgets/audio_controller_ui.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_state.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/auto_scroll/auto_scroll_floating_hud.dart";

enum _ReaderViewMode { ayahByAyah, readingMode, mushaf }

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

  final ItemScrollController itemScrollControllerSurahList =
      ItemScrollController();
  final ItemScrollController itemScrollControllerAyahList =
      ItemScrollController();
  final ItemPositionsListener itemPositionsListenerAyahList =
      ItemPositionsListener.create();
  final ItemScrollController itemScrollControllerPagesList =
      ItemScrollController();
  final ItemPositionsListener itemPositionsListenerPagesList =
      ItemPositionsListener.create();

  StreamSubscription? _ayahKeyCubitSubscription;
  StreamSubscription? _ayahScrollInfoSubscription;
  String? scrolledAyahOnAudioPlay;
  int? lastScrolledPageIndex;
  String? _lastTopAyahKey;
  int? _lastTopPageIndex;
  Timer? _historyDebounceTimer;
  Timer? _autoScrollTimer;
  bool _isAutoScrollFabVisible = true;
  AutoScrollCubit? _autoScrollCubit;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _autoScrollCubit = _getAutoScrollCubit(context);
  }

  late List<String> ayahsList;
  List<List<String>> pagesList = [];

  int _getInitialAyahIndex() {
    if (widget.toScrollKey != null) {
      final index = ayahsList.indexOf(widget.toScrollKey!);
      if (index != -1) return index;
    } else if (AudioPlayerManager.hasActivePlayer &&
        AudioPlayerManager.audioPlayer.currentIndex != null) {
      final currentPlayingAyah = context.read<AyahKeyCubit>().state.current;
      if (currentPlayingAyah.isNotEmpty) {
        final index = ayahsList.indexOf(currentPlayingAyah);
        if (index != -1) return index;
      }
    }
    return 0;
  }

  int _getInitialPageIndex() {
    if (widget.toScrollKey != null) {
      final index = pagesList.indexWhere(
        (element) => element.contains(widget.toScrollKey),
      );
      if (index != -1) return index;
    } else if (AudioPlayerManager.hasActivePlayer &&
        AudioPlayerManager.audioPlayer.currentIndex != null) {
      final currentPlayingAyah = context.read<AyahKeyCubit>().state.current;
      if (currentPlayingAyah.isNotEmpty) {
        final index = pagesList.indexWhere(
          (element) => element.contains(currentPlayingAyah),
        );
        if (index != -1) return index;
      }
    }
    return 0;
  }

  Future<void> scrollToAyah(dynamic key, {Duration? duration}) async {
    if (key is String) {
      final int index = ayahsList.indexOf(key);
      if (index != -1) {
        void doScroll() {
          if (itemScrollControllerAyahByAyah.isAttached) {
            if (duration == Duration.zero) {
              itemScrollControllerAyahByAyah.jumpTo(
                index: index,
                alignment: 0.15,
              );
            } else {
              itemScrollControllerAyahByAyah.scrollTo(
                index: index,
                alignment: 0.15,
                duration: duration ?? const Duration(milliseconds: 200),
              );
            }
          }
        }

        if (itemScrollControllerAyahByAyah.isAttached) {
          doScroll();
        } else {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) doScroll();
          });
        }
      }
    } else if (key is List<String>) {
      final int index = pagesList.indexOf(key);
      if (index != -1) {
        void doScroll() {
          if (itemScrollControllerReadingMode.isAttached) {
            if (duration == Duration.zero) {
              itemScrollControllerReadingMode.jumpTo(
                index: index,
                alignment: 0.15,
              );
            } else {
              itemScrollControllerReadingMode.scrollTo(
                index: index,
                alignment: 0.15,
                duration: duration ?? const Duration(milliseconds: 200),
              );
            }
          }
        }

        if (itemScrollControllerReadingMode.isAttached) {
          doScroll();
        } else {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) doScroll();
          });
        }
      }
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

    // Boundary check: pause if we reached the bottom of the list
    if (isAyahByAyah) {
      final positions = itemPositionsListenerAyahByAyah.itemPositions.value;
      if (positions.isNotEmpty) {
        final lastVisible = positions.reduce(
          (a, b) => a.index > b.index ? a : b,
        );
        if (lastVisible.index >= ayahsList.length &&
            lastVisible.itemTrailingEdge <= 1.0) {
          autoScrollCubit.pause();
          return;
        }
      }
    } else {
      final positions = itemPositionsListenerReadingMode.itemPositions.value;
      if (positions.isNotEmpty) {
        final lastVisible = positions.reduce(
          (a, b) => a.index > b.index ? a : b,
        );
        if (lastVisible.index >= pagesList.length &&
            lastVisible.itemTrailingEdge <= 1.0) {
          autoScrollCubit.pause();
          return;
        }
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
      if (mounted) {
        _startContinuousAutoScroll();
      }
    });
  }

  void _stopContinuousAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;

    if (itemScrollControllerAyahByAyah.isAttached) {
      try {
        scrollOffsetControllerAyahByAyah.animateScroll(
          offset: 0,
          duration: const Duration(milliseconds: 1),
        );
      } catch (_) {}
    }

    if (itemScrollControllerReadingMode.isAttached) {
      try {
        scrollOffsetControllerReadingMode.animateScroll(
          offset: 0,
          duration: const Duration(milliseconds: 1),
        );
      } catch (_) {}
    }
  }

  void _onAyahByAyahScrollPositionChanged() {
    final positions = itemPositionsListenerAyahByAyah.itemPositions.value;
    if (positions.isEmpty) return;

    ItemPosition? topItem;
    for (final p in positions) {
      if (p.itemTrailingEdge > 0.20) {
        if (topItem == null || p.itemLeadingEdge < topItem.itemLeadingEdge) {
          topItem = p;
        }
      }
    }

    if (topItem != null && topItem.index < ayahsList.length) {
      final String ayahKey = ayahsList[topItem.index];
      if (_lastTopAyahKey != ayahKey) {
        _lastTopAyahKey = ayahKey;
        final int surahNumber = int.tryParse(ayahKey.split(":").first) ?? 1;
        final surahInfoModel = SurahInfoModel.fromMap(
          metaDataSurah["$surahNumber"]!,
        );

        context.read<AyahByAyahInScrollInfoCubit>().setData(
          surahInfoModel: surahInfoModel,
          dropdownAyahKey: ayahKey,
        );

        _historyDebounceTimer?.cancel();
        _historyDebounceTimer = Timer(const Duration(milliseconds: 350), () {
          if (mounted) {
            context.read<QuranHistoryCubit>().addHistory(ayahKey: ayahKey);
          }
        });

        final autoScrollCubit = _getAutoScrollCubit(context);
        if (autoScrollCubit != null && autoScrollCubit.state.isActive) {
          context.read<AyahToHighlight>().changeAyah(ayahKey);
          autoScrollCubit.updateCurrentIndex(topItem.index, ayahKey: ayahKey);
        }
      }
    }
  }

  void _onReadingModeScrollPositionChanged() {
    final positions = itemPositionsListenerReadingMode.itemPositions.value;
    if (positions.isEmpty) return;

    ItemPosition? topItem;
    for (final p in positions) {
      if (p.itemTrailingEdge > 0.20) {
        if (topItem == null || p.itemLeadingEdge < topItem.itemLeadingEdge) {
          topItem = p;
        }
      }
    }

    if (topItem != null && topItem.index < pagesList.length) {
      final int pageIdx = topItem.index;
      if (_lastTopPageIndex != pageIdx) {
        _lastTopPageIndex = pageIdx;
        final List<String> currentPage = pagesList[pageIdx];
        final String firstAyah = currentPage.first;
        final int surahNumber = int.tryParse(firstAyah.split(":").first) ?? 1;
        final int pageNumber = getPageNumber(firstAyah) ?? 0;
        final surahInfoModel = SurahInfoModel.fromMap(
          metaDataSurah["$surahNumber"]!,
        );

        context.read<AyahByAyahInScrollInfoCubit>().setData(
          surahInfoModel: surahInfoModel,
          dropdownAyahKey: currentPage,
        );

        _historyDebounceTimer?.cancel();
        _historyDebounceTimer = Timer(const Duration(milliseconds: 350), () {
          if (mounted) {
            context.read<QuranHistoryCubit>().addHistory(
              pageNumber: pageNumber,
              ayahKey: firstAyah,
            );
          }
        });

        final autoScrollCubit = _getAutoScrollCubit(context);
        if (autoScrollCubit != null && autoScrollCubit.state.isActive) {
          autoScrollCubit.updateCurrentIndex(pageIdx, ayahKey: firstAyah);
        }
      }
    }
  }

  @override
  void dispose() {
    _surahSearchController.dispose();
    _historyDebounceTimer?.cancel();
    _stopContinuousAutoScroll();
    _ayahKeyCubitSubscription?.cancel();
    _ayahScrollInfoSubscription?.cancel();
    try {
      _autoScrollCubit?.deactivate();
    } catch (_) {}
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant QuranScriptView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.toScrollKey != null &&
        widget.toScrollKey != oldWidget.toScrollKey) {
      context.read<AyahToHighlight>().changeAyah(widget.toScrollKey!);

      final int surahNumber =
          int.tryParse(widget.toScrollKey!.split(":").first) ?? 1;
      final surahInfo = metaDataSurah["$surahNumber"] != null
          ? SurahInfoModel.fromMap(metaDataSurah["$surahNumber"]!)
          : null;
      if (surahInfo != null) {
        context.read<AyahByAyahInScrollInfoCubit>().setData(
          surahInfoModel: surahInfo,
          dropdownAyahKey: widget.toScrollKey!,
        );
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          if (context.read<AyahByAyahInScrollInfoCubit>().state.isAyahByAyah) {
            scrollToAyah(widget.toScrollKey, duration: Duration.zero);
          } else {
            int index = pagesList.indexWhere(
              (element) => element.contains(widget.toScrollKey),
            );
            if (index != -1) {
              scrollToAyah(pagesList[index], duration: Duration.zero);
            }
          }
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    ayahsList = getListOfAyahKeyExperimental(
      startAyahKey: widget.startKey,
      endAyahKey: widget.endKey,
    );

    // Pre-warm translation cache in background for smooth, instant rendering
    prewarmAyahsTranslation(ayahsList);

    List<String> parts = [];
    int lastPage = getPageNumber(ayahsList.first) ?? 0;

    for (String ayahKey in ayahsList) {
      int page = getPageNumber(ayahKey) ?? 0;
      if (lastPage == page) {
        if (ayahKey ==
            getEndAyahKeyFromSurahNumber(ayahKey.split(":").first.toInt())) {
          parts.add(ayahKey);
          pagesList.add(parts);
          parts = [];
        } else {
          parts.add(ayahKey);
        }
      } else {
        lastPage = page;
        parts.add(ayahKey);
        if (parts.length > 1) {
          pagesList.add(parts);
          parts = [];
        }
      }
    }

    if (parts.isNotEmpty) {
      pagesList.add(parts);
      parts = [];
    }

    // Attach native scroll position listeners for zero-overhead visibility detection
    itemPositionsListenerAyahByAyah.itemPositions.addListener(
      _onAyahByAyahScrollPositionChanged,
    );
    itemPositionsListenerReadingMode.itemPositions.addListener(
      _onReadingModeScrollPositionChanged,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _ayahScrollInfoSubscription = context
          .read<AyahByAyahInScrollInfoCubit>()
          .stream
          .listen((event) {
            if (!mounted || !isLandScape) return;
            if (previousDropdownAyahKey != event.dropdownAyahKey) {
              final dynamic dropdownAyahKey = event.dropdownAyahKey;
              if (dropdownAyahKey != null && dropdownAyahKey is String) {
                final index = ayahsList.indexOf(dropdownAyahKey);
                if (index != -1) {
                  bool isVisible = isItemVisible(
                    itemPositionsListenerAyahList,
                    index,
                  );
                  if (!isVisible && itemScrollControllerAyahList.isAttached) {
                    itemScrollControllerAyahList.scrollTo(
                      index: index,
                      duration: const Duration(milliseconds: 200),
                      alignment: 0.5,
                    );
                  }
                }
              } else if (event.dropdownAyahKey != null &&
                  dropdownAyahKey is List<String>) {
                final index = pagesList.indexOf(event.dropdownAyahKey);
                if (index != -1) {
                  bool isVisible = isItemVisible(
                    itemPositionsListenerPagesList,
                    index,
                  );
                  if (!isVisible && itemScrollControllerPagesList.isAttached) {
                    itemScrollControllerPagesList.scrollTo(
                      index: index,
                      duration: const Duration(milliseconds: 200),
                      alignment: 0.5,
                    );
                  }
                }
              }
            }
            previousDropdownAyahKey = event.dropdownAyahKey;
          });
    });

    _ayahKeyCubitSubscription = context.read<AyahKeyCubit>().stream.listen((
      event,
    ) {
      if (!mounted) return;
      final isInsidePlayer = context
          .read<AudioUiCubit>()
          .state
          .isInsideQuranPlayer;
      if (isInsidePlayer) {
        context.read<AyahToHighlight>().changeAyah(event.current);
      }

      if (!context.read<QuranViewCubit>().state.scrollWithRecitation ||
          !isInsidePlayer) {
        return;
      }

      if (scrolledAyahOnAudioPlay != null &&
          event.current == scrolledAyahOnAudioPlay) {
        return;
      }
      if (context.read<AyahByAyahInScrollInfoCubit>().state.isAyahByAyah) {
        scrollToAyah(event.current);
      } else {
        int index = pagesList.indexWhere(
          (element) => element.contains(event.current),
        );
        if (index != -1 && index != lastScrolledPageIndex) {
          lastScrolledPageIndex = index;
          scrollToAyah(pagesList[index]);
        }
      }

      scrolledAyahOnAudioPlay = event.current;
    });

    final String initialAyah = widget.toScrollKey ?? widget.startKey;
    final int initialSurahNumber =
        int.tryParse(initialAyah.split(":").first) ?? 1;
    final initialSurahInfo = metaDataSurah["$initialSurahNumber"] != null
        ? SurahInfoModel.fromMap(metaDataSurah["$initialSurahNumber"]!)
        : null;
    if (initialSurahInfo != null) {
      context.read<AyahByAyahInScrollInfoCubit>().setData(
        surahInfoModel: initialSurahInfo,
        dropdownAyahKey: initialAyah,
      );
    }

    if (widget.toScrollKey != null) {
      context.read<AyahToHighlight>().changeAyah(widget.toScrollKey!);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final String? targetAyah = widget.toScrollKey;
      if (targetAyah != null) {
        context.read<AyahToHighlight>().changeAyah(targetAyah);
        if (context.read<AyahByAyahInScrollInfoCubit>().state.isAyahByAyah) {
          scrollToAyah(targetAyah, duration: Duration.zero);
        } else {
          int index = pagesList.indexWhere(
            (element) => element.contains(targetAyah),
          );
          if (index != -1) {
            scrollToAyah(pagesList[index], duration: Duration.zero);
          }
        }
      } else if (AudioPlayerManager.hasActivePlayer &&
          AudioPlayerManager.audioPlayer.currentIndex != null) {
        final currentPlayingAyah = context.read<AyahKeyCubit>().state.current;

        if (currentPlayingAyah.isNotEmpty &&
            ayahsList.contains(currentPlayingAyah)) {
          if (context.read<AyahByAyahInScrollInfoCubit>().state.isAyahByAyah) {
            scrollToAyah(currentPlayingAyah, duration: Duration.zero);
          } else {
            int index = pagesList.indexWhere(
              (element) => element.contains(currentPlayingAyah),
            );
            if (index != -1) {
              scrollToAyah(pagesList[index], duration: Duration.zero);
            }
          }
        }
      }
    });
  }

  dynamic previousDropdownAyahKey;
  bool isLandScape = false;
  bool _isSidebarVisible = true;
  final TextEditingController _surahSearchController = TextEditingController();
  String _surahSearchQuery = "";

  @override
  Widget build(BuildContext context) {
    AppLocalizations l10n = AppLocalizations.of(context);
    ThemeState themeState = context.read<ThemeCubit>().state;
    final autoScrollCubit = _getAutoScrollCubit(context);
    double width = MediaQuery.of(context).size.width;
    final bool isWide = width >= 768;
    isLandScape = isWide && _isSidebarVisible;

    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.bracketLeft): () {
        if (isWide) {
          setState(() => _isSidebarVisible = !_isSidebarVisible);
        }
      },
      const SingleActivator(LogicalKeyboardKey.keyB, control: true): () {
        if (isWide) {
          setState(() => _isSidebarVisible = !_isSidebarVisible);
        }
      },
      const SingleActivator(LogicalKeyboardKey.keyB, meta: true): () {
        if (isWide) {
          setState(() => _isSidebarVisible = !_isSidebarVisible);
        }
      },
      const SingleActivator(LogicalKeyboardKey.keyV): () {
        context.read<AyahByAyahInScrollInfoCubit>().toggleView();
      },
      const SingleActivator(LogicalKeyboardKey.keyS): () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => QuranScriptSettings(
              asPage: true,
              currentPage: _getCurrentMushafPage(context),
            ),
          ),
        );
      },
      const SingleActivator(LogicalKeyboardKey.keyJ, control: true): () {
        popupJumpToAyah(
          context: context,
          isAudioPlayer: false,
          onSelectAyah: (ayahKey) => scrollToAyah(ayahKey),
        );
      },
      const SingleActivator(LogicalKeyboardKey.keyJ, meta: true): () {
        popupJumpToAyah(
          context: context,
          isAudioPlayer: false,
          onSelectAyah: (ayahKey) => scrollToAyah(ayahKey),
        );
      },
      const SingleActivator(LogicalKeyboardKey.arrowDown): () {
        final currentKey = context.read<AyahKeyCubit>().state.current;
        final currentIndex = ayahsList.indexOf(currentKey);
        if (currentIndex != -1 && currentIndex + 1 < ayahsList.length) {
          scrollToAyah(ayahsList[currentIndex + 1]);
        }
      },
      const SingleActivator(LogicalKeyboardKey.arrowUp): () {
        final currentKey = context.read<AyahKeyCubit>().state.current;
        final currentIndex = ayahsList.indexOf(currentKey);
        if (currentIndex > 0) {
          scrollToAyah(ayahsList[currentIndex - 1]);
        }
      },
    };

    final mainContent = Stack(
      key: _mainContentKey,
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollStartNotification &&
                notification.dragDetails != null) {
              autoScrollCubit?.pauseByTouch();
            }

            // Scroll-aware FAB visibility: hides on scroll down (reading down)
            // and reveals on scroll up (heading back), only while auto-scroll is not active.
            final isAutoScrollActive = autoScrollCubit?.state.isActive ?? false;
            if (!isAutoScrollActive) {
              if (notification is UserScrollNotification) {
                if (notification.direction == ScrollDirection.reverse) {
                  // Scrolling down: hide floating button
                  if (_isAutoScrollFabVisible) {
                    setState(() => _isAutoScrollFabVisible = false);
                  }
                } else if (notification.direction == ScrollDirection.forward) {
                  // Scrolling up: reveal floating button
                  if (!_isAutoScrollFabVisible) {
                    setState(() => _isAutoScrollFabVisible = true);
                  }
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
          },
          child: quranScriptWidget(l10n),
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
    );

    final scaffoldContent = CallbackShortcuts(
      bindings: shortcuts,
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
          title: appBarTitle(),
          actions: [
            getSurahInfoButton(themeState, context),
            getAyahsDropDown(themeState),
            getChangesViewButton(themeState),
            getSettingsButton(themeState, context),
          ],
        ),
        body: isLandScape
            ? Row(
                children: [
                  SafeArea(
                    right: false,
                    bottom: false,
                    top: false,
                    left: true,
                    child: sideBarOfSurahAndAyah(themeState, context),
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

        // When auto-scroll deactivates, restore FAB visibility and clear highlight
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

  Widget sideBarOfSurahAndAyah(ThemeState themeState, BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.brightnessOf(context) == Brightness.dark;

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
                            setState(() => _surahSearchQuery = '');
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
                Container(
                  width: 175,
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    border: Border.all(color: themeState.primaryShade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child:
                      BlocBuilder<
                        AyahByAyahInScrollInfoCubit,
                        AyahByAyahInScrollInfoState
                      >(
                        builder: (context, ayahState) {
                          String surahQuery = _surahSearchQuery.trim();
                          String? targetAyahQuery;
                          if (surahQuery.contains(":")) {
                            final parts = surahQuery.split(":");
                            surahQuery = parts[0].trim();
                            if (parts.length > 1 &&
                                parts[1].trim().isNotEmpty) {
                              targetAyahQuery = parts[1].trim();
                            }
                          }

                          final List<SurahInfoModel> filteredSurahs =
                              getFilteredSurah(context, surahQuery);

                          if (filteredSurahs.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 16,
                                ),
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            itemCount: filteredSurahs.length,
                            itemBuilder: (context, i) {
                              final surah = filteredSurahs[i];
                              final int surahId = surah.id;
                              bool isCurrent =
                                  surahId == ayahState.surahInfoModel?.id;
                              final int? ayahNum = targetAyahQuery != null
                                  ? int.tryParse(targetAyahQuery)
                                  : null;
                              final String targetAyahKey =
                                  (ayahNum != null &&
                                      ayahNum > 0 &&
                                      ayahNum <= surah.versesCount)
                                  ? "$surahId:$ayahNum"
                                  : "$surahId:1";

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: OutlinedButton(
                                  style: outlineButtonDesignSidebar(
                                    isCurrent,
                                    themeState,
                                  ),
                                  onPressed: () {
                                    if (isCurrent && ayahNum != null) {
                                      scrollToAyah(targetAyahKey);
                                      return;
                                    }
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => QuranScriptView(
                                          startKey: "$surahId:1",
                                          endKey: getEndAyahKeyFromSurahNumber(
                                            surahId,
                                          ),
                                          toScrollKey: targetAyahQuery != null
                                              ? targetAyahKey
                                              : null,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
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
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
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
                                                color: isCurrent
                                                    ? themeState.primary
                                                    : null,
                                              ),
                                            ),
                                            if (_surahSearchQuery
                                                .isNotEmpty) ...[
                                              Builder(
                                                builder: (context) {
                                                  final transliteratedName =
                                                      (surahId >= 1 &&
                                                          surahId <= 114)
                                                      ? canonicalSurahTransliterations[surahId -
                                                            1]
                                                      : "";
                                                  return Text(
                                                    targetAyahQuery != null
                                                        ? "$transliteratedName ($targetAyahKey)"
                                                        : transliteratedName,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      color: isCurrent
                                                          ? themeState.primary
                                                                .withValues(
                                                                  alpha: 0.8,
                                                                )
                                                          : Colors
                                                                .grey
                                                                .shade500,
                                                    ),
                                                  );
                                                },
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      if (isCurrent) const Gap(3),
                                      if (isCurrent)
                                        Icon(
                                          Icons.radio_button_checked,
                                          size: 11,
                                          color: themeState.primary,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                ),
                Container(
                  width: 95,
                  margin: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    border: Border.all(color: themeState.primaryShade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child:
                      BlocBuilder<
                        AyahByAyahInScrollInfoCubit,
                        AyahByAyahInScrollInfoState
                      >(
                        builder: (context, ayahState) {
                          if (ayahState.isAyahByAyah) {
                            return ScrollablePositionedList.builder(
                              itemScrollController:
                                  itemScrollControllerAyahList,
                              itemPositionsListener:
                                  itemPositionsListenerAyahList,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              itemCount: ayahsList.length,
                              itemBuilder: (context, index) {
                                bool isCurrent =
                                    ayahState.dropdownAyahKey ==
                                    ayahsList[index];

                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 2,
                                  ),
                                  child: OutlinedButton(
                                    style: outlineButtonDesignSidebar(
                                      isCurrent,
                                      themeState,
                                    ),
                                    onPressed: () {
                                      scrollToAyah(ayahsList[index]);
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) async {
                                            context
                                                .read<
                                                  AyahByAyahInScrollInfoCubit
                                                >()
                                                .setData(
                                                  dropdownAyahKey:
                                                      ayahsList[index],
                                                );
                                          });
                                    },
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          "${localizedNumber(context, ayahsList[index].split(":").first.toInt())}:${localizedNumber(context, ayahsList[index].split(":").last.toInt())}",
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isCurrent
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            color: isCurrent
                                                ? themeState.primary
                                                : null,
                                          ),
                                        ),
                                        if (isCurrent) const Gap(4),
                                        if (isCurrent)
                                          Icon(
                                            Icons.radio_button_checked,
                                            size: 11,
                                            color: themeState.primary,
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          } else {
                            return ScrollablePositionedList.builder(
                              itemScrollController:
                                  itemScrollControllerPagesList,
                              itemPositionsListener:
                                  itemPositionsListenerPagesList,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              itemCount: pagesList.length,
                              itemBuilder: (context, index) {
                                bool isCurrent =
                                    ayahState.dropdownAyahKey ==
                                    pagesList[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 2,
                                  ),
                                  child: OutlinedButton(
                                    style: outlineButtonDesignSidebar(
                                      isCurrent,
                                      themeState,
                                    ),
                                    onPressed: () {
                                      scrollToAyah(pagesList[index]);
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) async {
                                            context
                                                .read<
                                                  AyahByAyahInScrollInfoCubit
                                                >()
                                                .setData(
                                                  dropdownAyahKey:
                                                      pagesList[index],
                                                );
                                          });
                                    },
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          localizedNumber(
                                            context,
                                            getPageNumber(
                                                  pagesList[index].first,
                                                ) ??
                                                0,
                                          ),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isCurrent
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            color: isCurrent
                                                ? themeState.primary
                                                : null,
                                          ),
                                        ),
                                        if (isCurrent) const Gap(4),
                                        if (isCurrent)
                                          Icon(
                                            Icons.radio_button_checked,
                                            size: 11,
                                            color: themeState.primary,
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          }
                        },
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ButtonStyle outlineButtonDesignSidebar(
    bool isCurrent,
    ThemeState themeState,
  ) {
    return OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      minimumSize: const Size(0, 36),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide(
        color: isCurrent ? themeState.primary : themeState.mutedGray,
        width: isCurrent ? 1.5 : 1,
      ),
    );
  }

  Widget quranScriptWidget(AppLocalizations l10n) {
    const double topPadding = 6;

    return BlocBuilder<
      AyahByAyahInScrollInfoCubit,
      AyahByAyahInScrollInfoState
    >(
      buildWhen: (previous, current) {
        return previous.isAyahByAyah != current.isAyahByAyah;
      },
      builder: (context, state) {
        if (state.isAyahByAyah) {
          // Ayah-by-Ayah Mode
          return ScrollablePositionedList.builder(
            itemScrollController: itemScrollControllerAyahByAyah,
            itemPositionsListener: itemPositionsListenerAyahByAyah,
            scrollOffsetController: scrollOffsetControllerAyahByAyah,
            initialScrollIndex: _getInitialAyahIndex(),
            initialAlignment: 0.15,
            itemCount: ayahsList.length + 1,
            padding: const EdgeInsets.only(top: topPadding, bottom: 100),
            itemBuilder: (context, index) {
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
              final String surahEndAyahKey =
                  surahNumber == ayahsList.last.split(":").last.toInt()
                  ? ayahsList.last
                  : getEndAyahKeyFromSurahNumber(surahNumber);
              final bool isSurahHeadingIncluded = ayahNumber == 1;
              final int pageNumber = getPageNumber(ayahKey) ?? 0;
              PageInfoModel? pageInfo;
              try {
                pageInfo = PageInfoModel.fromMap(
                  quranPagesInfo[pageNumber - 1],
                );
              } catch (_) {}

              final bool isPageStart =
                  pageInfo?.start == ayahNumber || index == 0;

              final TranslationWithWordByWord? translationData =
                  getTranslationFromCache(ayahKey);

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
                      if (isPageStart)
                        pageLabelOfQuran(context, l10n, pageNumber),
                      translationData != null
                          ? AyahByAyahCard(
                              ayahKey: ayahKey,
                              translationListWithInfo:
                                  translationData.translationList,
                              wordByWord: translationData.wordByWord ?? [],
                            )
                          : FutureBuilder<TranslationWithWordByWord>(
                              future: getTranslationWithWordByWord(ayahKey),
                              builder: (context, asyncSnapshot) {
                                if (asyncSnapshot.connectionState !=
                                    ConnectionState.done) {
                                  return const SizedBox(height: 180);
                                }
                                return AyahByAyahCard(
                                  ayahKey: ayahKey,
                                  translationListWithInfo:
                                      asyncSnapshot.data?.translationList ?? [],
                                  wordByWord:
                                      asyncSnapshot.data?.wordByWord ?? [],
                                );
                              },
                            ),
                    ],
                  ),
                ),
              );
            },
          );
        } else {
          // Continuous Reading Mode
          return ScrollablePositionedList.builder(
            itemScrollController: itemScrollControllerReadingMode,
            itemPositionsListener: itemPositionsListenerReadingMode,
            scrollOffsetController: scrollOffsetControllerReadingMode,
            initialScrollIndex: _getInitialPageIndex(),
            initialAlignment: 0.15,
            itemCount: pagesList.length + 1,
            padding: const EdgeInsets.only(top: topPadding, bottom: 100),
            itemBuilder: (context, index) {
              if (index == pagesList.length) {
                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: NextAndPreviousNavigation(widget: widget),
                  ),
                );
              }
              int pageNumber = getPageNumber(pagesList[index].first) ?? 0;
              List<String> currentPage = pagesList[index];
              String firstAyah = currentPage.first;
              int surahNumber = firstAyah.split(":").first.toInt();

              String? surahEndAyahKey;
              for (int i = index; i < pagesList.length; i++) {
                List<String>? pageToCheck = pagesList[i];
                if (pageToCheck.last ==
                    getEndAyahKeyFromSurahNumber(surahNumber)) {
                  surahEndAyahKey = pageToCheck.last;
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
                      pageLabelOfQuran(context, l10n, pageNumber),
                      BlocBuilder<QuranViewCubit, QuranViewState>(
                        builder: (context, quranViewState) {
                          final quranViewCubit = context.read<QuranViewCubit>();
                          TextStyle baseTextStyle = TextStyle(
                            fontSize: quranViewState.fontSize,
                            height: quranViewState.lineHeight,
                            fontFamily:
                                quranViewState.quranScriptType ==
                                    QuranScriptType.uthmani
                                ? quranViewCubit.state.uthmaniFontName
                                : quranViewCubit.state.indopakFontName,
                          );
                          return QuranPagesRenderer(
                            ayahsKey: currentPage,
                            baseTextStyle: baseTextStyle,
                            isUthmani:
                                quranViewState.quranScriptType ==
                                QuranScriptType.uthmani,
                            enableWordByWordHighlight:
                                quranViewState.enableWordByWordHighlight,
                            tajweedColorEnable:
                                quranViewState.quranScriptType ==
                                    QuranScriptType.uthmani
                                ? quranViewState.useTajweedOnUthmani
                                : quranViewState.useTajweedOnIndopak,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
      },
    );
  }

  Widget appBarTitle() {
    return BlocBuilder<
      AyahByAyahInScrollInfoCubit,
      AyahByAyahInScrollInfoState
    >(
      buildWhen: (previous, current) {
        return previous.surahInfoModel != current.surahInfoModel;
      },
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

  int _getCurrentMushafPage(BuildContext context) {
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
    candidateKey ??= widget.toScrollKey ?? widget.startKey;
    return getPageNumber(candidateKey) ?? 1;
  }

  void _openInMushaf(BuildContext context) {
    final page = _getCurrentMushafPage(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => KfgqpcV4LayoutScreen(initialPage: page),
      ),
    );
  }

  Widget getChangesViewButton(ThemeState themeState) {
    return BlocBuilder<
      AyahByAyahInScrollInfoCubit,
      AyahByAyahInScrollInfoState
    >(
      builder: (context, state) {
        final l10n = AppLocalizations.of(context);
        return PopupMenuButton<_ReaderViewMode>(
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
              case _ReaderViewMode.ayahByAyah:
                if (!state.isAyahByAyah) {
                  cubit.setData(isAyahByAyah: true);
                }
                break;
              case _ReaderViewMode.readingMode:
                if (state.isAyahByAyah) {
                  cubit.setData(isAyahByAyah: false);
                }
                break;
              case _ReaderViewMode.mushaf:
                _openInMushaf(context);
                break;
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem<_ReaderViewMode>(
              value: _ReaderViewMode.ayahByAyah,
              child: Row(
                children: [
                  Icon(
                    Icons.view_headline_rounded,
                    size: 18,
                    color: state.isAyahByAyah ? themeState.primary : null,
                  ),
                  const Gap(10),
                  Expanded(
                    child: Text(
                      "Ayah by Ayah",
                      style: TextStyle(
                        fontWeight: state.isAyahByAyah
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: state.isAyahByAyah ? themeState.primary : null,
                      ),
                    ),
                  ),
                  if (state.isAyahByAyah)
                    Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: themeState.primary,
                    ),
                ],
              ),
            ),
            PopupMenuItem<_ReaderViewMode>(
              value: _ReaderViewMode.readingMode,
              child: Row(
                children: [
                  Icon(
                    FluentIcons.book_24_regular,
                    size: 18,
                    color: !state.isAyahByAyah ? themeState.primary : null,
                  ),
                  const Gap(10),
                  Expanded(
                    child: Text(
                      "Reading Mode",
                      style: TextStyle(
                        fontWeight: !state.isAyahByAyah
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: !state.isAyahByAyah ? themeState.primary : null,
                      ),
                    ),
                  ),
                  if (!state.isAyahByAyah)
                    Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: themeState.primary,
                    ),
                ],
              ),
            ),
            PopupMenuItem<_ReaderViewMode>(
              value: _ReaderViewMode.mushaf,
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
                      "${l10n.mushaf} (15-Line)",
                      style: const TextStyle(fontWeight: FontWeight.w600),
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

  IconButton getSettingsButton(ThemeState themeState, BuildContext context) {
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
              currentPage: _getCurrentMushafPage(context),
            ),
          ),
        );
      },
      tooltip: "Quran Script Settings",
      icon: Icon(Icons.settings_outlined, size: 20, color: themeState.primary),
    );
  }

  Widget getSurahInfoButton(ThemeState themeState, BuildContext context) {
    return BlocBuilder<
      AyahByAyahInScrollInfoCubit,
      AyahByAyahInScrollInfoState
    >(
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

  Widget getAyahsDropDown(ThemeState themeState) {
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
            scrollToAyah(value);
            context.read<AyahByAyahInScrollInfoCubit>().setData(
              dropdownAyahKey: value,
            );
          },
          itemBuilder: (BuildContext context) {
            if (state.isAyahByAyah) {
              return ayahsList.map((String key) {
                return PopupMenuItem<dynamic>(
                  value: key,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${localizedNumber(context, key.split(":").first.toInt())}:${localizedNumber(context, key.split(":").last.toInt())}",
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
            } else {
              return pagesList.map((List<String> key) {
                return PopupMenuItem<dynamic>(
                  value: key,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${AppLocalizations.of(context).page} ${localizedNumber(context, getPageNumber(key.first) ?? 0)}",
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
          },
        );
      },
    );
  }

  Widget pageLabelOfQuran(
    BuildContext context,
    AppLocalizations l10n,
    int pageNumber,
  ) {
    final themeState = context.watch<ThemeCubit>().state;
    final isDark = Theme.brightnessOf(context) == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.grey.shade300,
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : themeState.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : themeState.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              "${l10n.page} ${localizedNumber(context, pageNumber)}",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: themeState.primary,
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.grey.shade300,
            ),
          ),
        ],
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
