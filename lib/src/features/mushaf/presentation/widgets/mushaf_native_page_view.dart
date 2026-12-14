import "dart:math" as math;

import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/data/services/mushaf_linux_font_service.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_vertical_scroll_helper.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:material_ui/material_ui.dart";
import "package:scrollable_positioned_list/scrollable_positioned_list.dart";

typedef MushafWordCallback = void Function(int surah, int wordId, int page);

/// Native Flutter renderer for the 15-Line Madani (KFGQPC V4) Mushaf.
///
/// Supports continuous vertical scrolling (default in reader) as well as
/// single-page and desktop 2-page spread layouts, zoom, word audio tap,
/// word-by-word right-click/long-press, and paper/dark themes.
class MushafNativePageView extends StatefulWidget {
  final String baseDirPath;
  final List<dynamic> pagesData;
  final List<String> surahNames;
  final List<int> openingSurahs;
  final int currentPage;
  final String themeMode;
  final double zoomScale;
  final bool isDualPageSpread;
  final bool isVertical;
  final int? highlightedWordId;
  final MushafWordCallback onWordTap;
  final MushafWordCallback onWordLongPress;
  final VoidCallback onToggleUi;
  final VoidCallback onNextPage;
  final VoidCallback onPrevPage;
  final ValueChanged<int>? onVisiblePageChanged;
  final ItemScrollController? verticalItemScrollController;
  final ItemPositionsListener? verticalItemPositionsListener;
  final ScrollOffsetController? verticalScrollOffsetController;

  const MushafNativePageView({
    super.key,
    required this.baseDirPath,
    required this.pagesData,
    required this.surahNames,
    required this.openingSurahs,
    required this.currentPage,
    required this.themeMode,
    this.zoomScale = 1.0,
    this.isDualPageSpread = false,
    this.isVertical = false,
    this.highlightedWordId,
    required this.onWordTap,
    required this.onWordLongPress,
    required this.onToggleUi,
    required this.onNextPage,
    required this.onPrevPage,
    this.onVisiblePageChanged,
    this.verticalItemScrollController,
    this.verticalItemPositionsListener,
    this.verticalScrollOffsetController,
  });

  @override
  State<MushafNativePageView> createState() => _MushafNativePageViewState();
}

class _MushafNativePageViewState extends State<MushafNativePageView> {
  final TransformationController _transformController =
      TransformationController();
  ItemScrollController? _ownedItemScrollController;
  ItemPositionsListener? _ownedItemPositionsListener;
  ScrollOffsetController? _ownedScrollOffsetController;
  final Set<int> _activePointers = <int>{};
  double _dragDeltaX = 0.0;
  bool _isZoomed = false;
  bool _isMultiTouch = false;
  int? _lastReportedVerticalPage;

  ItemScrollController get _itemScrollController =>
      widget.verticalItemScrollController ??
      (_ownedItemScrollController ??= ItemScrollController());

  ItemPositionsListener get _itemPositionsListener =>
      widget.verticalItemPositionsListener ??
      (_ownedItemPositionsListener ??= ItemPositionsListener.create());

  ScrollOffsetController get _scrollOffsetController =>
      widget.verticalScrollOffsetController ??
      (_ownedScrollOffsetController ??= ScrollOffsetController());

  /// CSS `filter: invert(0.90) hue-rotate(180deg)` equivalent matrix for dark mode.
  static const List<double> _darkInvertHueRotateMatrix = <double>[
    0.4592, -1.1440, -0.1152, 0.0, 229.5,
    -0.3408, -0.3440, -0.1152, 0.0, 229.5,
    -0.3408, -1.1440, 0.6848, 0.0, 229.5,
    0.0, 0.0, 0.0, 1.0, 0.0,
  ];

  @override
  void initState() {
    super.initState();
    _transformController.addListener(_onTransformChanged);
    _itemPositionsListener.itemPositions.addListener(_onVerticalPositions);
    if (!widget.isVertical && widget.zoomScale != 1.0) {
      _applyExternalZoom(widget.zoomScale);
    }
  }

  @override
  void didUpdateWidget(covariant MushafNativePageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.verticalItemPositionsListener !=
        widget.verticalItemPositionsListener) {
      (oldWidget.verticalItemPositionsListener ?? _ownedItemPositionsListener)
          ?.itemPositions
          .removeListener(_onVerticalPositions);
      _itemPositionsListener.itemPositions.addListener(_onVerticalPositions);
    }

    if (oldWidget.isVertical != widget.isVertical) {
      _transformController.value = Matrix4.identity();
      _isZoomed = false;
      if (widget.isVertical) {
        _lastReportedVerticalPage = widget.currentPage;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _itemScrollController.isAttached) {
            final idx = (widget.currentPage - 1).clamp(
              0,
              widget.pagesData.length - 1,
            );
            _itemScrollController.jumpTo(index: idx);
          }
        });
      } else if (widget.zoomScale != 1.0) {
        _applyExternalZoom(widget.zoomScale);
      }
    } else if (!widget.isVertical && oldWidget.zoomScale != widget.zoomScale) {
      _applyExternalZoom(widget.zoomScale);
    }

    if (oldWidget.currentPage != widget.currentPage) {
      if (widget.isVertical) {
        if (widget.currentPage != _lastReportedVerticalPage &&
            _itemScrollController.isAttached) {
          _lastReportedVerticalPage = widget.currentPage;
          final idx = (widget.currentPage - 1).clamp(
            0,
            widget.pagesData.length - 1,
          );
          _itemScrollController.jumpTo(index: idx);
        }
      } else if (_isZoomed) {
        _transformController.value = Matrix4.identity();
      }
      MushafLinuxFontService.prefetchNeighborPages(
        widget.baseDirPath,
        widget.currentPage,
      );
    }
  }

  @override
  void dispose() {
    _itemPositionsListener.itemPositions.removeListener(_onVerticalPositions);
    _transformController.removeListener(_onTransformChanged);
    _transformController.dispose();
    super.dispose();
  }

  void _onVerticalPositions() {
    if (!widget.isVertical || widget.pagesData.isEmpty) return;
    final page = MushafVerticalAutoScrollDriver.computePrimaryVisiblePage(
      _itemPositionsListener.itemPositions.value,
      totalPages: widget.pagesData.length,
    );
    if (page != null && page != _lastReportedVerticalPage) {
      _lastReportedVerticalPage = page;
      widget.onVisiblePageChanged?.call(page);
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    final multi = _activePointers.length >= 2;
    if (multi != _isMultiTouch) {
      setState(() => _isMultiTouch = multi);
    }
  }

  void _handlePointerEnd(int pointer) {
    _activePointers.remove(pointer);
    final multi = _activePointers.length >= 2;
    if (multi != _isMultiTouch) {
      setState(() => _isMultiTouch = multi);
    }
  }

  void _applyExternalZoom(double scale) {
    final safe = scale.clamp(1.0, 3.0);
    if (safe <= 1.01) {
      _transformController.value = Matrix4.identity();
    } else {
      _transformController.value = Matrix4.identity()
        ..scaleByDouble(safe, safe, 1.0, 1.0);
    }
  }

  void _onTransformChanged() {
    final scale = _transformController.value.getMaxScaleOnAxis();
    final zoomed = scale > 1.03;
    if (_isZoomed != zoomed) {
      setState(() => _isZoomed = zoomed);
    }
  }

  String _resolveTheme(Brightness brightness) {
    if (widget.themeMode == "auto") {
      return brightness == Brightness.dark ? "dark" : "paper";
    }
    return widget.themeMode;
  }

  Color _paperColor(String resolvedTheme) {
    switch (resolvedTheme) {
      case "dark":
        return const Color(0xFF121212);
      case "sepia":
        return const Color(0xFFF3E8D2);
      case "white":
        return Colors.white;
      case "paper":
      default:
        return const Color(0xFFFAF6EC);
    }
  }

  List<int> _visiblePages() {
    if (!widget.isDualPageSpread) {
      return <int>[widget.currentPage];
    }
    // RTL physical Mushaf spread: odd page on right, even page on left.
    final int rightPage = widget.currentPage.isOdd
        ? widget.currentPage
        : (widget.currentPage - 1).clamp(1, MushafPageHelper.totalPages);
    final int leftPage = rightPage + 1;
    if (leftPage <= MushafPageHelper.totalPages) {
      return <int>[rightPage, leftPage];
    }
    return <int>[rightPage];
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.brightnessOf(context);
    final resolvedTheme = _resolveTheme(brightness);
    final paperColor = _paperColor(resolvedTheme);
    final isDarkPaper = resolvedTheme == "dark";

    if (widget.isVertical) {
      return _buildVerticalScrollView(
        paperColor: paperColor,
        isDarkPaper: isDarkPaper,
      );
    }

    final visiblePages = _visiblePages();

    Widget spreadContent = LayoutBuilder(
      builder: (context, constraints) {
        final isSpread = visiblePages.length == 2;
        final double maxContentWidth = isSpread ? 1160.0 : 680.0;
        final double horizontalPadding =
            constraints.maxWidth >= 720 ? 24.0 : 8.0;
        final double verticalPadding =
            constraints.maxHeight >= 600 ? 16.0 : 6.0;

        return Center(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxContentWidth,
                maxHeight: constraints.maxHeight - (verticalPadding * 2),
              ),
              child: isSpread
                  ? Directionality(
                      textDirection: TextDirection.rtl,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _buildPageCard(
                              pageNumber: visiblePages[0],
                              paperColor: paperColor,
                              isDarkPaper: isDarkPaper,
                              showSpreadFrame: true,
                            ),
                          ),
                          Container(
                            width: 1,
                            margin: const EdgeInsets.symmetric(vertical: 12),
                            color: isDarkPaper
                                ? Colors.white.withValues(alpha: 0.1)
                                : Colors.black.withValues(alpha: 0.08),
                          ),
                          Expanded(
                            child: _buildPageCard(
                              pageNumber: visiblePages[1],
                              paperColor: paperColor,
                              isDarkPaper: isDarkPaper,
                              showSpreadFrame: true,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _buildPageCard(
                      pageNumber: visiblePages.first,
                      paperColor: paperColor,
                      isDarkPaper: isDarkPaper,
                      showSpreadFrame: constraints.maxWidth >= 740,
                    ),
            ),
          ),
        );
      },
    );

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: widget.onToggleUi,
      onHorizontalDragStart: _isZoomed ? null : (_) => _dragDeltaX = 0.0,
      onHorizontalDragUpdate: _isZoomed
          ? null
          : (details) => _dragDeltaX += details.delta.dx,
      onHorizontalDragEnd: _isZoomed
          ? null
          : (details) {
              final vx = details.velocity.pixelsPerSecond.dx;
              if (_dragDeltaX < -55 || vx < -350) {
                widget.onNextPage();
              } else if (_dragDeltaX > 55 || vx > 350) {
                widget.onPrevPage();
              }
              _dragDeltaX = 0.0;
            },
      child: InteractiveViewer(
        transformationController: _transformController,
        minScale: 1.0,
        maxScale: 3.5,
        panEnabled: _isZoomed || _isMultiTouch,
        scaleEnabled: true,
        child: SizedBox.expand(child: spreadContent),
      ),
    );
  }

  Widget _buildVerticalScrollView({
    required Color paperColor,
    required bool isDarkPaper,
  }) {
    final total = widget.pagesData.length;
    if (total == 0) return const SizedBox.shrink();

    final initialIndex = (widget.currentPage - 1).clamp(0, total - 1);
    final badgeTextColor = isDarkPaper
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      onPointerUp: (e) => _handlePointerEnd(e.pointer),
      onPointerCancel: (e) => _handlePointerEnd(e.pointer),
      child: InteractiveViewer(
        transformationController: _transformController,
        minScale: 1.0,
        maxScale: 3.5,
        panEnabled: _isZoomed || _isMultiTouch,
        scaleEnabled: true,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: widget.onToggleUi,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double baseWidth = constraints.maxWidth >= 720
                  ? math.min(constraints.maxWidth - 32, 680.0)
                  : constraints.maxWidth;
              final double targetWidth =
                  (baseWidth * widget.zoomScale).clamp(240.0, 2000.0);
              final bool showFrame = constraints.maxWidth >= 520;

              return ScrollablePositionedList.builder(
                itemScrollController: _itemScrollController,
                itemPositionsListener: _itemPositionsListener,
                scrollOffsetController: _scrollOffsetController,
                initialScrollIndex: initialIndex,
                physics: (_isZoomed || _isMultiTouch)
                    ? const NeverScrollableScrollPhysics()
                    : const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(top: 10, bottom: 92),
                itemCount: total,
                itemBuilder: (context, index) {
                  final int pageNum = index + 1;
                  return Center(
                    child: Container(
                      width: targetWidth,
                      margin: EdgeInsets.symmetric(
                        horizontal: showFrame ? 12 : 4,
                        vertical: 6,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AspectRatio(
                            aspectRatio: 0.68,
                            child: _buildPageCard(
                              pageNumber: pageNum,
                              paperColor: paperColor,
                              isDarkPaper: isDarkPaper,
                              showSpreadFrame: showFrame,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              "$pageNum",
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: badgeTextColor.withValues(alpha: 0.7),
                              ),
                            ),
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
      ),
    );
  }

  Widget _buildPageCard({
    required int pageNumber,
    required Color paperColor,
    required bool isDarkPaper,
    required bool showSpreadFrame,
  }) {
    final idx = (pageNumber - 1).clamp(0, widget.pagesData.length - 1);
    final pageMap = widget.pagesData[idx] as Map<String, dynamic>;
    final openingSurah = idx < widget.openingSurahs.length
        ? widget.openingSurahs[idx]
        : 1;

    final pageBody = _NativeMushafSinglePage(
      key: ValueKey<int>(pageNumber),
      baseDirPath: widget.baseDirPath,
      pageNumber: pageNumber,
      pageData: pageMap,
      surahNames: widget.surahNames,
      openingSurah: openingSurah,
      isDarkPaper: isDarkPaper,
      highlightedWordId: widget.highlightedWordId,
      darkColorMatrix: _darkInvertHueRotateMatrix,
      onWordTap: widget.onWordTap,
      onWordLongPress: widget.onWordLongPress,
    );

    if (!showSpreadFrame) {
      return pageBody;
    }

    return Container(
      decoration: BoxDecoration(
        color: paperColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDarkPaper
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDarkPaper ? 0.35 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: pageBody,
    );
  }
}

class _NativeMushafSinglePage extends StatefulWidget {
  final String baseDirPath;
  final int pageNumber;
  final Map<String, dynamic> pageData;
  final List<String> surahNames;
  final int openingSurah;
  final bool isDarkPaper;
  final int? highlightedWordId;
  final List<double> darkColorMatrix;
  final MushafWordCallback onWordTap;
  final MushafWordCallback onWordLongPress;

  const _NativeMushafSinglePage({
    super.key,
    required this.baseDirPath,
    required this.pageNumber,
    required this.pageData,
    required this.surahNames,
    required this.openingSurah,
    required this.isDarkPaper,
    required this.highlightedWordId,
    required this.darkColorMatrix,
    required this.onWordTap,
    required this.onWordLongPress,
  });

  @override
  State<_NativeMushafSinglePage> createState() =>
      _NativeMushafSinglePageState();
}

class _NativeMushafSinglePageState extends State<_NativeMushafSinglePage> {
  String? _pageFontFamily;
  bool _fontsReady = false;
  bool _fontError = false;

  @override
  void initState() {
    super.initState();
    _loadFonts();
  }

  @override
  void didUpdateWidget(covariant _NativeMushafSinglePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber ||
        oldWidget.baseDirPath != widget.baseDirPath) {
      _loadFonts();
    }
  }

  Future<void> _loadFonts() async {
    setState(() {
      _fontsReady = false;
      _fontError = false;
    });

    final baseOk = await MushafLinuxFontService.ensureBaseFontsLoaded(
      widget.baseDirPath,
    );
    final pageFamily = await MushafLinuxFontService.ensurePageFontLoaded(
      widget.baseDirPath,
      widget.pageNumber,
    );
    if (!mounted) return;

    setState(() {
      _pageFontFamily = pageFamily;
      _fontsReady = pageFamily != null && baseOk;
      _fontError = pageFamily == null;
    });

    if (pageFamily != null) {
      MushafLinuxFontService.prefetchNeighborPages(
        widget.baseDirPath,
        widget.pageNumber,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;

    if (!_fontsReady) {
      if (_fontError) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  FluentIcons.text_font_24_regular,
                  size: 40,
                  color: themeState.primary,
                ),
                const Gap(10),
                const Text(
                  "Unable to decode Mushaf page font.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Gap(6),
                const Text(
                  "Install libwoff1 / woff2 or re-download the Mushaf package.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
                ),
                const Gap(12),
                FilledButton.icon(
                  onPressed: _loadFonts,
                  icon: const Icon(
                    FluentIcons.arrow_clockwise_24_regular,
                    size: 16,
                  ),
                  label: const Text("Retry"),
                ),
              ],
            ),
          ),
        );
      }
      return Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(themeState.primary),
          ),
        ),
      );
    }

    final lines = (widget.pageData["lines"] as List<dynamic>? ?? const []);
    final bismillahFont = MushafLinuxFontService.bismillahFamily(
      widget.baseDirPath,
    );
    final surahHeaderFont = MushafLinuxFontService.surahHeaderFamily(
      widget.baseDirPath,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final pageW = constraints.maxWidth.clamp(220.0, 900.0);
        final pageH = constraints.maxHeight.clamp(320.0, 1400.0);
        final bool isCompactMobile = pageW < 520;
        final double horizontalPad = isCompactMobile
            ? math.min(pageW * 0.015, 10.0)
            : math.min(pageW * 0.045, 32.0);
        final double verticalPad = isCompactMobile
            ? math.min(pageH * 0.012, 12.0)
            : math.min(pageH * 0.03, 28.0);
        final double ayahFontSize = math.min(
          pageW * 0.054,
          math.min(pageH * 0.0365, 42.0),
        );
        final double surahHeaderFontSize = math.min(
          pageW * 0.21,
          math.min(pageH * 0.13, 165.0),
        );

        int activeSurah = widget.openingSurah;
        final List<Widget> lineWidgets = <Widget>[];

        for (final rawLine in lines) {
          if (rawLine is! Map<String, dynamic>) continue;
          final String lineType = rawLine["line_type"]?.toString() ?? "";

          if (lineType == "surah_name") {
            final dynamic rawSurah = rawLine["surah_number"];
            final int parsedSurah = rawSurah is int
                ? rawSurah
                : (int.tryParse(rawSurah?.toString() ?? "") ?? activeSurah);
            if (parsedSurah >= 1 && parsedSurah <= 114) {
              activeSurah = parsedSurah;
            }
            final String headerGlyph =
                (parsedSurah >= 1 && parsedSurah <= widget.surahNames.length)
                ? widget.surahNames[parsedSurah - 1].trim()
                : (rawLine["content"]?.toString() ?? "");

            final Widget headerText = Text(
              headerGlyph,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: TextStyle(
                fontFamily: surahHeaderFont,
                fontSize: surahHeaderFontSize,
                height: 0.72,
                color: const Color(0xFF1A1200),
              ),
            );
            lineWidgets.add(
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: headerText,
                ),
              ),
            );
            continue;
          }

          if (lineType == "basmallah") {
            final String bismillahText;
            if (activeSurah == 2) {
              bismillahText = "\uFC9A\uFC9B\uFC9E\uFCA4";
            } else if (activeSurah == 95 || activeSurah == 97) {
              bismillahText = "\uFC57\uFCAB\uFCAE\uFCB4";
            } else {
              bismillahText = "\uFCAA\uFCAB\uFCAE\uFCB4";
            }
            lineWidgets.add(
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    bismillahText,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: bismillahFont,
                      fontSize: ayahFontSize,
                      height: 1.8,
                      color: const Color(0xFF1A1200),
                    ),
                  ),
                ),
              ),
            );
            continue;
          }

          final bool isCentered = rawLine["is_centered"] == true;
          final String content = rawLine["content"]?.toString() ?? "";
          final int firstWordId = rawLine["first_word_id"] is int
              ? rawLine["first_word_id"] as int
              : (int.tryParse(rawLine["first_word_id"]?.toString() ?? "") ?? 1);
          final List<String> words = content
              .split(" ")
              .where((w) => w.isNotEmpty)
              .toList();

          int wordIdCounter = firstWordId;
          final int lineSurah = activeSurah;

          final List<Widget> wordSpans = <Widget>[];
          for (int i = 0; i < words.length; i++) {
            final int wordId = wordIdCounter++;
            final String wordText = words[i];
            final bool isHighlighted = widget.highlightedWordId == wordId;

            wordSpans.add(
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      widget.onWordTap(lineSurah, wordId, widget.pageNumber),
                  onLongPress: () => widget.onWordLongPress(
                    lineSurah,
                    wordId,
                    widget.pageNumber,
                  ),
                  onSecondaryTapUp: (_) => widget.onWordLongPress(
                    lineSurah,
                    wordId,
                    widget.pageNumber,
                  ),
                  child: Container(
                    padding: isCentered
                        ? const EdgeInsets.symmetric(horizontal: 2)
                        : EdgeInsets.zero,
                    decoration: isHighlighted
                        ? BoxDecoration(
                            color: widget.isDarkPaper
                                ? const Color(0xFFD97706).withValues(alpha: 0.35)
                                : Colors.blue.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(4),
                          )
                        : null,
                    child: Text(
                      wordText,
                      style: TextStyle(
                        fontFamily: _pageFontFamily,
                        fontSize: ayahFontSize,
                        height: 1.68,
                        color: const Color(0xFF1A1200),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          lineWidgets.add(
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPad),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.center,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: math.max(100.0, pageW - (horizontalPad * 2)),
                      ),
                      child: Row(
                        mainAxisAlignment: isCentered
                            ? MainAxisAlignment.center
                            : MainAxisAlignment.spaceBetween,
                        mainAxisSize:
                            isCentered ? MainAxisSize.min : MainAxisSize.max,
                        children: wordSpans,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        Widget pageColumn = Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: lineWidgets,
        );
        if (widget.isDarkPaper) {
          pageColumn = ColorFiltered(
            colorFilter: ColorFilter.matrix(widget.darkColorMatrix),
            child: pageColumn,
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(vertical: verticalPad),
          child: Center(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: pageColumn,
            ),
          ),
        );
      },
    );
  }
}
