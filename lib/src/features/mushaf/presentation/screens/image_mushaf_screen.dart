import "dart:async";
import "dart:io";
import "dart:math" as math;

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/features/home/presentation/cubit/quran_history_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/image_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/hafizi_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/image_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_state.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/madinah_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/hafizi_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/kfgqpc_v4_layout_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/madinah_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/mushaf_download_view.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_app_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_bottom_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_delete_dialog.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_desktop_nav_buttons.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_jump_bottom_sheet.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_vertical_scroll_helper.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_state.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/screens/quran_script_view.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/auto_scroll/auto_scroll_floating_hud.dart";
import "package:al_quran_v3/src/features/surah_info/presentation/widgets/surah_info_header_builder.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";
import "package:scrollable_positioned_list/scrollable_positioned_list.dart";
import "package:wakelock_plus/wakelock_plus.dart";

/// Paper & ink color palette for monochrome image-based Mushaf editions.
class IndoPakPaperTheme {
  final Color paperColor;
  final Color inkColor;
  final bool isIdentity;

  const IndoPakPaperTheme({
    required this.paperColor,
    required this.inkColor,
    this.isIdentity = false,
  });

  static IndoPakPaperTheme resolve(String themeMode, Brightness brightness) {
    final resolved = themeMode == "auto"
        ? (brightness == Brightness.dark ? "dark" : "paper")
        : themeMode;
    switch (resolved) {
      case "dark":
        return const IndoPakPaperTheme(
          paperColor: Color(0xFF121212),
          inkColor: Color(0xFFEAE4D7),
        );
      case "sepia":
        return const IndoPakPaperTheme(
          paperColor: Color(0xFFF3E8D2),
          inkColor: Color(0xFF2B1D0E),
        );
      case "white":
        return const IndoPakPaperTheme(
          paperColor: Colors.white,
          inkColor: Colors.black,
          isIdentity: true,
        );
      case "paper":
      default:
        return const IndoPakPaperTheme(
          paperColor: Color(0xFFFAF6EC),
          inkColor: Color(0xFF1A1712),
        );
    }
  }

  /// Builds a 4x5 [ColorFilter.matrix] that maps pure black `(0,0,0)` to
  /// [inkColor] and pure white `(255,255,255)` to [paperColor] with zero
  /// quality loss.
  static List<double> buildColorMatrix({
    required Color paperColor,
    required Color inkColor,
  }) {
    final bgR = (paperColor.r * 255.0).roundToDouble();
    final bgG = (paperColor.g * 255.0).roundToDouble();
    final bgB = (paperColor.b * 255.0).roundToDouble();
    final inkR = (inkColor.r * 255.0).roundToDouble();
    final inkG = (inkColor.g * 255.0).roundToDouble();
    final inkB = (inkColor.b * 255.0).roundToDouble();

    return <double>[
      (bgR - inkR) / 255.0,
      0,
      0,
      0,
      inkR,
      0,
      (bgG - inkG) / 255.0,
      0,
      0,
      inkG,
      0,
      0,
      (bgB - inkB) / 255.0,
      0,
      inkB,
      0,
      0,
      0,
      1,
      0,
    ];
  }
}

/// Reusable reader screen for any archive-based [ImageMushafConfig]
/// (13-Line Indo-Pak, 15-Line Hafizi, etc.).
class ImageMushafScreen extends StatefulWidget {
  final ImageMushafConfig config;
  final int? initialPage;
  final bool autoDownload;
  final ImageMushafCubit? cubitOverride;

  const ImageMushafScreen({
    super.key,
    required this.config,
    this.initialPage,
    this.autoDownload = false,
    this.cubitOverride,
  });

  @override
  State<ImageMushafScreen> createState() => _ImageMushafScreenState();
}

class _ImageMushafScreenState extends State<ImageMushafScreen> {
  late final ImageMushafCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubitOverride ?? _resolveCubit(widget.config.mushafType);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cubit.prepareForOpen(
          initialPage: widget.initialPage,
          autoDownload: widget.autoDownload,
        );
      }
    });
  }

  ImageMushafCubit _resolveCubit(MushafType type) {
    if (type == MushafType.hafizi) {
      try {
        return context.read<HafiziMushafCubit>();
      } catch (_) {
        return getIt<HafiziMushafCubit>();
      }
    }
    if (type == MushafType.madinah) {
      try {
        return context.read<MadinahMushafCubit>();
      } catch (_) {
        return getIt<MadinahMushafCubit>();
      }
    }
    try {
      return context.read<IndoPakMushafCubit>();
    } catch (_) {
      return getIt<IndoPakMushafCubit>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return _ImageMushafOrchestrator(config: widget.config, cubit: _cubit);
  }
}

class _ImageMushafOrchestrator extends StatelessWidget {
  final ImageMushafConfig config;
  final ImageMushafCubit cubit;

  const _ImageMushafOrchestrator({required this.config, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final isDark = Theme.brightnessOf(context) == Brightness.dark;

    return BlocBuilder<ImageMushafCubit, IndoPakMushafState>(
      bloc: cubit,
      buildWhen: (prev, curr) =>
          prev.isChecking != curr.isChecking ||
          prev.dataReady != curr.dataReady ||
          prev.baseDirPath != curr.baseDirPath ||
          (curr.dataReady && prev.currentPage != curr.currentPage),
      builder: (context, state) {
        if (state.isChecking && !state.isDownloading && !state.isExtracting) {
          return Scaffold(
            backgroundColor: isDark
                ? const Color(0xFF121212)
                : const Color(0xFFFAF9F6),
            body: Center(
              child: SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(themeState.primary),
                ),
              ),
            ),
          );
        }

        if (state.dataReady) {
          return _ImageMushafReaderBody(
            config: config,
            cubit: cubit,
            baseDirPath: state.baseDirPath,
            initialPage: state.currentPage,
          );
        }

        return MushafDownloadView(initialFocusType: config.mushafType);
      },
    );
  }
}

class _ImageMushafReaderBody extends StatefulWidget {
  final ImageMushafConfig config;
  final ImageMushafCubit cubit;
  final String baseDirPath;
  final int initialPage;

  const _ImageMushafReaderBody({
    required this.config,
    required this.cubit,
    required this.baseDirPath,
    required this.initialPage,
  });

  @override
  State<_ImageMushafReaderBody> createState() => _ImageMushafReaderBodyState();
}

class _ImageMushafReaderBodyState extends State<_ImageMushafReaderBody> {
  static const String _themeHiveKey = "mushaf_theme_mode";

  late PageController _pageController;
  int _currentPage = 1;
  String _themeMode = "auto";
  bool _isVerticalMode = true;
  bool _isPageZoomed = false;
  bool _isMultiTouch = false;
  bool _isDualPageSpread = true;
  double _desktopZoomScale = 1.0;
  final Set<int> _activePointers = <int>{};
  final TransformationController _spreadTransformController =
      TransformationController();
  final TransformationController _verticalTransformController =
      TransformationController();
  final ItemScrollController _verticalItemScrollController =
      ItemScrollController();
  final ItemPositionsListener _verticalItemPositionsListener =
      ItemPositionsListener.create();
  final ScrollOffsetController _verticalScrollOffsetController =
      ScrollOffsetController();
  final MushafVerticalAutoScrollDriver _autoScrollDriver =
      MushafVerticalAutoScrollDriver();
  AutoScrollCubit? _autoScrollCubit;
  Offset? _verticalDoubleTapPos;
  int? _lastReportedVerticalPage;
  Timer? _historyDebounceTimer;

  int get _totalPages => widget.config.totalPages;
  MushafType get _mushafType => widget.config.mushafType;
  double get _placeholderAspectRatio =>
      (_mushafType == MushafType.hafizi || _mushafType == MushafType.madinah)
      ? 0.62
      : 0.68;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, _totalPages);
    _isVerticalMode = MushafScrollModePreference.isVertical();
    _lastReportedVerticalPage = _currentPage;
    _pageController = PageController(initialPage: _currentPage - 1);
    _verticalItemPositionsListener.itemPositions.addListener(
      _onVerticalPositionsChanged,
    );
    _verticalTransformController.addListener(_onVerticalTransformChanged);

    if (Hive.isBoxOpen("user")) {
      final savedTheme = Hive.box("user").get(_themeHiveKey);
      if (savedTheme is String && savedTheme.isNotEmpty) {
        _themeMode = savedTheme;
      }
      if (Hive.box("user").get("keep_wake_lock", defaultValue: false) == true) {
        WakelockPlus.enable().catchError((_) {});
      }
    }
    _scheduleHistorySave(_currentPage);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _autoScrollCubit ??= MushafVerticalAutoScrollDriver.maybeReadCubit(context);
  }

  @override
  void didUpdateWidget(covariant _ImageMushafReaderBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPage != oldWidget.initialPage) {
      final safePage = widget.initialPage.clamp(1, _totalPages);
      if (safePage != _currentPage) {
        setState(() {
          _currentPage = safePage;
          _isPageZoomed = false;
        });
        _syncPageControllerTo(safePage);
        _scheduleHistorySave(safePage);
      }
    }
  }

  @override
  void dispose() {
    _historyDebounceTimer?.cancel();
    _verticalItemPositionsListener.itemPositions.removeListener(
      _onVerticalPositionsChanged,
    );
    _verticalTransformController.removeListener(_onVerticalTransformChanged);
    _verticalTransformController.dispose();
    _autoScrollDriver.dispose();
    if (_autoScrollCubit?.state.isActive == true) {
      _autoScrollCubit?.deactivate();
    }
    _pageController.dispose();
    _spreadTransformController.dispose();
    super.dispose();
  }

  void _onVerticalTransformChanged() {
    final scale = _verticalTransformController.value.getMaxScaleOnAxis();
    final zoomed = scale > 1.02;
    if (_isPageZoomed != zoomed) {
      setState(() => _isPageZoomed = zoomed);
    }
  }

  void _onVerticalPositionsChanged() {
    if (!_isVerticalMode) return;
    final page = MushafVerticalAutoScrollDriver.computePrimaryVisiblePage(
      _verticalItemPositionsListener.itemPositions.value,
      totalPages: _totalPages,
    );
    if (page != null && page != _currentPage) {
      _lastReportedVerticalPage = page;
      setState(() => _currentPage = page);
      widget.cubit.setPage(page);
      _scheduleHistorySave(page);
      if (_autoScrollCubit?.state.isActive == true) {
        _autoScrollCubit!.updateCurrentIndex(page - 1, ayahKey: "Page $page");
      }
    }
  }

  void _syncPageControllerTo(int page) {
    final targetIdx = (page - 1).clamp(0, _totalPages - 1);
    if (_isVerticalMode) {
      if (_verticalItemScrollController.isAttached &&
          page != _lastReportedVerticalPage) {
        _lastReportedVerticalPage = page;
        _verticalItemScrollController.jumpTo(index: targetIdx);
      }
      return;
    }
    if (_pageController.hasClients) {
      final currentIdx = _pageController.page?.round();
      if (currentIdx != targetIdx) {
        _pageController.jumpToPage(targetIdx);
      }
    }
  }

  bool get _isSpreadActiveOnCurrentScreen =>
      !_isVerticalMode &&
      _isDualPageSpread &&
      MediaQuery.sizeOf(context).width >= 980;

  void _goToPage(int page) {
    final safePage = page.clamp(1, _totalPages);
    setState(() {
      _currentPage = safePage;
      _isPageZoomed = false;
      _desktopZoomScale = 1.0;
    });
    _spreadTransformController.value = Matrix4.identity();
    _verticalTransformController.value = Matrix4.identity();
    _lastReportedVerticalPage = null;
    _syncPageControllerTo(safePage);
    widget.cubit.setPage(safePage);
    _scheduleHistorySave(safePage);
    if (_isVerticalMode && _autoScrollCubit?.state.isActive == true) {
      _autoScrollCubit!.updateCurrentIndex(
        safePage - 1,
        ayahKey: "Page $safePage",
      );
    }
  }

  void _toggleScrollMode() {
    final nextVertical = !_isVerticalMode;
    if (!nextVertical && _autoScrollCubit?.state.isActive == true) {
      _autoScrollDriver.stopContinuousScroll(
        itemController: _verticalItemScrollController,
        offsetController: _verticalScrollOffsetController,
      );
      _autoScrollCubit?.deactivate();
    }
    _spreadTransformController.value = Matrix4.identity();
    _verticalTransformController.value = Matrix4.identity();
    _lastReportedVerticalPage = null;
    setState(() {
      _isVerticalMode = nextVertical;
      _isPageZoomed = false;
      _desktopZoomScale = 1.0;
    });
    MushafScrollModePreference.setVertical(nextVertical);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncPageControllerTo(_currentPage);
    });
  }

  void _scrollVerticalBy(double offset) {
    if (!_isVerticalMode || !_verticalItemScrollController.isAttached) return;
    _autoScrollCubit?.pauseByTouch();
    _verticalScrollOffsetController.animateScroll(
      offset: offset,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  void _startAutoScroll() {
    final cubit =
        _autoScrollCubit ?? MushafVerticalAutoScrollDriver.maybeReadCubit(context);
    if (cubit == null) return;
    cubit.activate(
      initialAyahKey: "Page $_currentPage",
      initialIndex: (_currentPage - 1).clamp(0, _totalPages - 1),
    );
  }

  void _nextPage() {
    if (_isSpreadActiveOnCurrentScreen) {
      final int rightPage = _currentPage.isOdd
          ? _currentPage
          : (_currentPage - 1).clamp(1, _totalPages);
      final int target = (rightPage + 2).clamp(1, _totalPages);
      if (target != _currentPage) _goToPage(target);
      return;
    }
    if (_currentPage < _totalPages) {
      _goToPage(_currentPage + 1);
    }
  }

  void _prevPage() {
    if (_isSpreadActiveOnCurrentScreen) {
      final int rightPage = _currentPage.isOdd
          ? _currentPage
          : (_currentPage - 1).clamp(1, _totalPages);
      final int target = (rightPage - 2).clamp(1, _totalPages);
      if (target != _currentPage) _goToPage(target);
      return;
    }
    if (_currentPage > 1) {
      _goToPage(_currentPage - 1);
    }
  }

  void _applyDesktopZoom(double newScale) {
    final clamped = newScale.clamp(1.0, 3.5);
    setState(() {
      _desktopZoomScale = clamped;
      _isPageZoomed = clamped > 1.02;
    });
    if (clamped <= 1.01) {
      _spreadTransformController.value = Matrix4.identity();
    } else {
      _spreadTransformController.value = Matrix4.identity()
        ..scaleByDouble(clamped, clamped, 1.0, 1.0);
    }
  }

  void _zoomIn() => _applyDesktopZoom(_desktopZoomScale + 0.2);
  void _zoomOut() => _applyDesktopZoom(_desktopZoomScale - 0.2);
  void _zoomReset() => _applyDesktopZoom(1.0);

  void _onThemeSelected(String mode) {
    setState(() {
      _themeMode = mode;
    });
    if (Hive.isBoxOpen("user")) {
      Hive.box("user").put(_themeHiveKey, mode);
    }
  }

  void _scheduleHistorySave(int page) {
    _historyDebounceTimer?.cancel();
    _historyDebounceTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      try {
        final details = MushafPageHelper.getPageDetailsFor(page, _mushafType);
        final ayahKey = "${details.surahNumber}:${details.startAyah}";
        context.read<QuranHistoryCubit>().addHistory(
          ayahKey: ayahKey,
          pageNumber: getPageNumber(ayahKey),
        );
      } catch (_) {}
    });
  }

  void _openJumpModal() {
    showMushafJumpModal(
      context: context,
      currentPage: _currentPage,
      mushafType: _mushafType,
      onPageSelected: _goToPage,
    );
  }

  Future<void> _handleDeleteData() async {
    final confirmed = await showMushafDeleteDialog(context);
    if (confirmed == true && mounted) {
      await widget.cubit.deleteMushaf();
    }
  }

  void _openMushafLibrary() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MushafDownloadView(
          isStandaloneLibrary: true,
          currentReaderType: _mushafType,
        ),
      ),
    );
  }

  void _switchToScriptView(bool ayahByAyah) {
    try {
      final scrollCubit = context.read<AyahByAyahInScrollInfoCubit>();
      scrollCubit.setPreferMushafView(false);
      scrollCubit.setData(isAyahByAyah: ayahByAyah);
    } catch (_) {
      if (Hive.isBoxOpen("user")) {
        final box = Hive.box("user");
        box.put(AyahByAyahInScrollInfoCubit.preferMushafViewKey, false);
        box.put("isAyahByAyah", ayahByAyah);
      }
    }

    final details = MushafPageHelper.getPageDetailsFor(_currentPage, _mushafType);
    final endKey = getEndAyahKeyFromSurahNumber(details.surahNumber);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => QuranScriptView(
          startKey: "${details.surahNumber}:1",
          endKey: endKey,
          toScrollKey: "${details.surahNumber}:${details.startAyah}",
        ),
      ),
    );
  }

  void _switchToMushafType(MushafType type) {
    if (type == _mushafType) return;
    MushafTypePreference.setPreferredMushafType(type);
    final targetPage = MushafPageHelper.convertPageBetweenTypes(
      _currentPage,
      from: _mushafType,
      to: type,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) {
          switch (type) {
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

  void _handlePointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    if (_activePointers.length >= 2 && !_isMultiTouch) {
      setState(() => _isMultiTouch = true);
    }
  }

  void _handlePointerEnd(int pointer) {
    _activePointers.remove(pointer);
    if (_activePointers.length < 2 && _isMultiTouch) {
      setState(() => _isMultiTouch = false);
    }
  }

  String _pageFilePath(int pageNumber) {
    return ImageMushafDataSource.buildPageFilePath(
      basePath: widget.baseDirPath,
      page: pageNumber,
      totalPages: _totalPages,
      pagesSubdir: widget.config.pagesSubdir,
      extension: widget.config.pageFileExtension,
    );
  }

  static const List<double> _darkInvertHueRotateMatrix = <double>[
    0.4592, -1.1440, -0.1152, 0.0, 229.5,
    -0.3408, -0.3440, -0.1152, 0.0, 229.5,
    -0.3408, -1.1440, 0.6848, 0.0, 229.5,
    0.0, 0.0, 0.0, 1.0, 0.0,
  ];

  static String _resolveThemeName(String themeMode, Brightness brightness) {
    return themeMode == "auto"
        ? (brightness == Brightness.dark ? "dark" : "paper")
        : themeMode;
  }

  static IndoPakPaperTheme _resolveColorPreservingPaperTheme(
    String themeMode,
    Brightness brightness,
  ) {
    switch (_resolveThemeName(themeMode, brightness)) {
      case "dark":
        return const IndoPakPaperTheme(
          paperColor: Color(0xFF1A1A1A),
          inkColor: Color(0xFFEAE4D7),
        );
      case "sepia":
        return const IndoPakPaperTheme(
          paperColor: Color(0xFFF5E8D1),
          inkColor: Color(0xFF2B1D0E),
        );
      default:
        return const IndoPakPaperTheme(
          paperColor: Colors.white,
          inkColor: Colors.black,
          isIdentity: true,
        );
    }
  }

  static ColorFilter? _resolveColorPreservingFilter(
    String themeMode,
    Brightness brightness,
  ) {
    switch (_resolveThemeName(themeMode, brightness)) {
      case "dark":
        return const ColorFilter.matrix(_darkInvertHueRotateMatrix);
      case "sepia":
        return const ColorFilter.matrix(<double>[
          0.96, 0.0, 0.0, 0.0, 0.0,
          0.0, 0.91, 0.0, 0.0, 0.0,
          0.0, 0.0, 0.82, 0.0, 0.0,
          0.0, 0.0, 0.0, 1.0, 0.0,
        ]);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final brightness = Theme.brightnessOf(context);
    final isDark = brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final paperTheme = widget.config.preserveOriginalColors
        ? _resolveColorPreservingPaperTheme(_themeMode, brightness)
        : IndoPakPaperTheme.resolve(_themeMode, brightness);
    final ColorFilter? colorFilter = widget.config.preserveOriginalColors
        ? _resolveColorPreservingFilter(_themeMode, brightness)
        : (paperTheme.isIdentity
              ? null
              : ColorFilter.matrix(
                  IndoPakPaperTheme.buildColorMatrix(
                    paperColor: paperTheme.paperColor,
                    inkColor: paperTheme.inkColor,
                  ),
                ));
    final cubit = widget.cubit;

    final autoScrollCubit =
        _autoScrollCubit ?? MushafVerticalAutoScrollDriver.maybeReadCubit(context);

    Widget content = BlocBuilder<ImageMushafCubit, IndoPakMushafState>(
      bloc: cubit,
      buildWhen: (prev, curr) => prev.isUiVisible != curr.isUiVisible,
      builder: (context, state) {
        final isUiVisible = state.isUiVisible;
        final double screenWidth = MediaQuery.sizeOf(context).width;
        final bool isDesktopScreen = screenWidth >= 760;
        final bool isSpreadActive =
            !_isVerticalMode && screenWidth >= 980 && _isDualPageSpread;

        Future<void> handleRedownload() async {
          await cubit.deleteMushaf();
          unawaited(cubit.downloadMushaf());
        }

        return CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.arrowLeft): _nextPage,
            const SingleActivator(LogicalKeyboardKey.arrowRight): _prevPage,
            if (_isVerticalMode) ...{
              const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                  _scrollVerticalBy(120),
              const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                  _scrollVerticalBy(-120),
              const SingleActivator(LogicalKeyboardKey.pageDown): () =>
                  _scrollVerticalBy(420),
              const SingleActivator(LogicalKeyboardKey.pageUp): () =>
                  _scrollVerticalBy(-420),
              const SingleActivator(LogicalKeyboardKey.home): () => _goToPage(1),
              const SingleActivator(LogicalKeyboardKey.end): () =>
                  _goToPage(_totalPages),
            } else ...{
              const SingleActivator(LogicalKeyboardKey.pageDown): _nextPage,
              const SingleActivator(LogicalKeyboardKey.pageUp): _prevPage,
            },
            const SingleActivator(LogicalKeyboardKey.escape): () {
              if (!isUiVisible) cubit.setUiVisibility(true);
            },
            const SingleActivator(LogicalKeyboardKey.keyF):
                cubit.toggleUiVisibility,
            const SingleActivator(LogicalKeyboardKey.f11):
                cubit.toggleUiVisibility,
            const SingleActivator(LogicalKeyboardKey.equal): _zoomIn,
            const SingleActivator(LogicalKeyboardKey.numpadAdd): _zoomIn,
            const SingleActivator(LogicalKeyboardKey.minus): _zoomOut,
            const SingleActivator(LogicalKeyboardKey.numpadSubtract): _zoomOut,
            const SingleActivator(LogicalKeyboardKey.digit0): _zoomReset,
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              backgroundColor: paperTheme.paperColor,
              body: Stack(
                children: [
                  Column(
                    children: [
                      MushafAppBar(
                        currentPage: _currentPage,
                        isUiVisible: isUiVisible,
                        onJumpPressed: _openJumpModal,
                        onDeletePressed: _handleDeleteData,
                        onToggleFullscreen: cubit.toggleUiVisibility,
                        onSwitchToScriptView: _switchToScriptView,
                        currentThemeMode: _themeMode,
                        onThemeSelected: _onThemeSelected,
                        mushafType: _mushafType,
                        onSwitchMushafType: _switchToMushafType,
                        onOpenMushafList: _openMushafLibrary,
                        isVerticalScroll: _isVerticalMode,
                        onToggleVerticalScroll: _toggleScrollMode,
                        isDualPageSpread: isSpreadActive,
                        onToggleDualPageSpread: () {
                          setState(() {
                            _isDualPageSpread = !_isDualPageSpread;
                            _desktopZoomScale = 1.0;
                            _isPageZoomed = false;
                          });
                          _spreadTransformController.value = Matrix4.identity();
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) _syncPageControllerTo(_currentPage);
                          });
                        },
                        zoomScale: _desktopZoomScale,
                        onZoomIn: _zoomIn,
                        onZoomOut: _zoomOut,
                        onZoomReset: _zoomReset,
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            if (_isVerticalMode)
                              _buildVerticalReader(
                                colorFilter: colorFilter,
                                paperTheme: paperTheme,
                                onToggleUi: cubit.toggleUiVisibility,
                                onRedownloadPressed: handleRedownload,
                                autoScrollCubit: autoScrollCubit,
                              )
                            else if (isSpreadActive)
                              _buildDesktopSpreadView(
                                colorFilter: colorFilter,
                                paperTheme: paperTheme,
                                onToggleUi: cubit.toggleUiVisibility,
                                onRedownloadPressed: handleRedownload,
                              )
                            else
                              Listener(
                                behavior: HitTestBehavior.translucent,
                                onPointerDown: _handlePointerDown,
                                onPointerUp: (e) =>
                                    _handlePointerEnd(e.pointer),
                                onPointerCancel: (e) =>
                                    _handlePointerEnd(e.pointer),
                                child: Directionality(
                                  textDirection: TextDirection.rtl,
                                  child: PageView.builder(
                                    controller: _pageController,
                                    physics: (_isPageZoomed || _isMultiTouch)
                                        ? const NeverScrollableScrollPhysics()
                                        : const PageScrollPhysics(),
                                    itemCount: _totalPages,
                                    onPageChanged: (index) {
                                      final newPage = index + 1;
                                      setState(() {
                                        _currentPage = newPage;
                                        _isPageZoomed = false;
                                        _desktopZoomScale = 1.0;
                                      });
                                      cubit.setPage(newPage);
                                      _scheduleHistorySave(newPage);
                                    },
                                    itemBuilder: (context, index) {
                                      final pageNumber = index + 1;
                                      return _ImageMushafPageTile(
                                        key: ValueKey(
                                          "${widget.config.id}_p_$pageNumber",
                                        ),
                                        filePath: _pageFilePath(pageNumber),
                                        pageNumber: pageNumber,
                                        totalPages: _totalPages,
                                        downloadTitle:
                                            widget.config.downloadTitle,
                                        isMultiTouch: _isMultiTouch,
                                        externalZoomScale:
                                            pageNumber == _currentPage
                                            ? _desktopZoomScale
                                            : 1.0,
                                        colorFilter: colorFilter,
                                        inkColor: paperTheme.inkColor,
                                        onToggleUi: cubit.toggleUiVisibility,
                                        onZoomStateChanged: (zoomed) {
                                          if (pageNumber == _currentPage &&
                                              _isPageZoomed != zoomed) {
                                            setState(() {
                                              _isPageZoomed = zoomed;
                                            });
                                          }
                                        },
                                        onRedownloadPressed: handleRedownload,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            if (isDesktopScreen && !_isVerticalMode)
                              MushafDesktopNavButtons(
                                isVisible: isUiVisible,
                                canGoNext: _currentPage < _totalPages,
                                canGoPrev: _currentPage > 1,
                                onNextPage: _nextPage,
                                onPrevPage: _prevPage,
                                primaryColor: themeState.primary,
                                isDark: isDark,
                              ),
                            if (_isVerticalMode)
                              AutoScrollFloatingHud(
                                isFabVisible: _autoScrollDriver.isFabVisible,
                                onTrigger: () {
                                  setState(
                                    () => _autoScrollDriver.isFabVisible = true,
                                  );
                                  _startAutoScroll();
                                },
                                onDismiss: () {
                                  setState(
                                    () => _autoScrollDriver.isFabVisible = true,
                                  );
                                  _autoScrollDriver.stopContinuousScroll(
                                    itemController:
                                        _verticalItemScrollController,
                                    offsetController:
                                        _verticalScrollOffsetController,
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                      if (!_isVerticalMode)
                        MushafBottomBar(
                          currentPage: _currentPage,
                          totalPages: _totalPages,
                          isUiVisible: isUiVisible,
                          onPageChanged: _goToPage,
                          onNextPage: _nextPage,
                          onPrevPage: _prevPage,
                          onJumpPressed: _openJumpModal,
                        ),
                    ],
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    top: isUiVisible
                        ? -70
                        : (MediaQuery.paddingOf(context).top + 10),
                    right: 14,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: isUiVisible ? 0.0 : 1.0,
                      child: IgnorePointer(
                        ignoring: isUiVisible,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: cubit.toggleUiVisibility,
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    (isDark
                                            ? const Color(0xFF1E1E1E)
                                            : Colors.white)
                                        .withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.12)
                                      : Colors.black.withValues(alpha: 0.08),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    FluentIcons
                                        .full_screen_minimize_24_regular,
                                    size: 16,
                                    color: themeState.primary,
                                  ),
                                  const Gap(5),
                                  Text(
                                    l10n.fullscreen,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (autoScrollCubit == null) return content;

    return BlocListener<AutoScrollCubit, AutoScrollState>(
      bloc: autoScrollCubit,
      listenWhen: (prev, curr) =>
          prev.isPlaying != curr.isPlaying ||
          prev.speed != curr.speed ||
          prev.isActive != curr.isActive,
      listener: (context, autoScrollState) {
        if (_isVerticalMode &&
            autoScrollState.isActive &&
            autoScrollState.isPlaying) {
          _autoScrollDriver.startContinuousScroll(
            isMounted: () => mounted && _isVerticalMode,
            cubit: autoScrollCubit,
            itemController: _verticalItemScrollController,
            offsetController: _verticalScrollOffsetController,
            positionsListener: _verticalItemPositionsListener,
            totalPages: _totalPages,
          );
        } else {
          _autoScrollDriver.stopContinuousScroll(
            itemController: _verticalItemScrollController,
            offsetController: _verticalScrollOffsetController,
          );
        }

        if (!autoScrollState.isActive && !_autoScrollDriver.isFabVisible) {
          setState(() => _autoScrollDriver.isFabVisible = true);
        }
      },
      child: content,
    );
  }

  void _handleVerticalDoubleTap(Size viewportSize) {
    final scale = _verticalTransformController.value.getMaxScaleOnAxis();
    if (scale > 1.05) {
      _verticalTransformController.value = Matrix4.identity();
      return;
    }
    const double targetScale = 2.2;
    final pos = _verticalDoubleTapPos ?? Offset.zero;
    final minDx = -(targetScale - 1.0) * viewportSize.width;
    final minDy = -(targetScale - 1.0) * viewportSize.height;
    final dx = (-pos.dx * (targetScale - 1.0)).clamp(minDx, 0.0);
    final dy = (-pos.dy * (targetScale - 1.0)).clamp(minDy, 0.0);
    _verticalTransformController.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0.0, 1.0)
      ..scaleByDouble(targetScale, targetScale, 1.0, 1.0);
  }

  Widget _buildVerticalReader({
    required ColorFilter? colorFilter,
    required IndoPakPaperTheme paperTheme,
    required VoidCallback onToggleUi,
    required VoidCallback onRedownloadPressed,
    required AutoScrollCubit? autoScrollCubit,
  }) {
    final initialIdx = (_currentPage - 1).clamp(0, _totalPages - 1);
    final bool isDarkPaper = paperTheme.paperColor.computeLuminance() < 0.25;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      onPointerUp: (e) => _handlePointerEnd(e.pointer),
      onPointerCancel: (e) => _handlePointerEnd(e.pointer),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewportSize = Size(
            constraints.maxWidth,
            constraints.maxHeight,
          );
          final bool showCardFrame = constraints.maxWidth >= 520;
          final double baseWidth = constraints.maxWidth >= 720
              ? math.min(constraints.maxWidth - 32, 680.0)
              : constraints.maxWidth;
          final double pageWidth =
              (baseWidth * _desktopZoomScale).clamp(240.0, 2200.0);

          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: onToggleUi,
            onDoubleTapDown: (details) =>
                _verticalDoubleTapPos = details.localPosition,
            onDoubleTap: () => _handleVerticalDoubleTap(viewportSize),
            child: InteractiveViewer(
              transformationController: _verticalTransformController,
              minScale: 1.0,
              maxScale: 4.0,
              panEnabled: _isPageZoomed || _isMultiTouch,
              scaleEnabled: true,
              clipBehavior: Clip.hardEdge,
              onInteractionEnd: (_) {
                final scale =
                    _verticalTransformController.value.getMaxScaleOnAxis();
                if (scale <= 1.03 && scale != 1.0) {
                  _verticalTransformController.value = Matrix4.identity();
                }
              },
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) =>
                    _autoScrollDriver.handleScrollNotification(
                  notification: notification,
                  autoScrollCubit: autoScrollCubit,
                  onFabVisibilityChanged: (visible) {
                    if (mounted) setState(() {});
                  },
                ),
                child: ScrollablePositionedList.builder(
                  key: ValueKey("${widget.config.id}_vertical_list"),
                  itemScrollController: _verticalItemScrollController,
                  itemPositionsListener: _verticalItemPositionsListener,
                  scrollOffsetController: _verticalScrollOffsetController,
                  initialScrollIndex: initialIdx,
                  physics: (_isPageZoomed || _isMultiTouch)
                      ? const NeverScrollableScrollPhysics()
                      : const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 2, bottom: 72),
                  itemCount: _totalPages,
                  itemBuilder: (context, index) {
                    final pageNumber = index + 1;
                    final juz = MushafPageHelper.getJuzForPageFor(
                      pageNumber,
                      _mushafType,
                    );
                    final filePath = _pageFilePath(pageNumber);

                    Widget pageImage = Image.file(
                      File(filePath),
                      width: double.infinity,
                      fit: BoxFit.fitWidth,
                      filterQuality: FilterQuality.medium,
                      gaplessPlayback: true,
                      frameBuilder: (
                        context,
                        child,
                        frame,
                        wasSynchronouslyLoaded,
                      ) {
                        if (wasSynchronouslyLoaded || frame != null) {
                          return child;
                        }
                        return AspectRatio(
                          aspectRatio: _placeholderAspectRatio,
                          child: child,
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => AspectRatio(
                        aspectRatio: _placeholderAspectRatio,
                        child: _ImageMushafMissingPageFallback(
                          pageNumber: pageNumber,
                          totalPages: _totalPages,
                          downloadTitle: widget.config.downloadTitle,
                          inkColor: paperTheme.inkColor,
                          onRedownloadPressed: onRedownloadPressed,
                        ),
                      ),
                    );
                    if (colorFilter != null) {
                      pageImage = ColorFiltered(
                        colorFilter: colorFilter,
                        child: pageImage,
                      );
                    }

                    final Widget cardBody = showCardFrame
                        ? Padding(
                            padding: const EdgeInsets.all(2),
                            child: pageImage,
                          )
                        : pageImage;

                    return Center(
                      child: Container(
                        width: pageWidth,
                        margin: EdgeInsets.symmetric(
                          horizontal: showCardFrame ? 12 : 0,
                          vertical: showCardFrame ? 2 : 0,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (showCardFrame)
                              Container(
                                decoration: BoxDecoration(
                                  color: paperTheme.paperColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDarkPaper
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : Colors.black.withValues(alpha: 0.08),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: isDarkPaper ? 0.35 : 0.06,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: cardBody,
                                ),
                              )
                            else
                              cardBody,
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      height: 1,
                                      color: paperTheme.inkColor.withValues(
                                        alpha: 0.10,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: Text(
                                      "Page $pageNumber • Juz $juz",
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: paperTheme.inkColor.withValues(
                                          alpha: 0.45,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      height: 1,
                                      color: paperTheme.inkColor.withValues(
                                        alpha: 0.10,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDesktopSpreadView({
    required ColorFilter? colorFilter,
    required IndoPakPaperTheme paperTheme,
    required VoidCallback onToggleUi,
    required VoidCallback onRedownloadPressed,
  }) {
    final int rightPage = _currentPage.isOdd
        ? _currentPage
        : (_currentPage - 1).clamp(1, _totalPages);
    final int? leftPage =
        rightPage + 1 <= _totalPages ? rightPage + 1 : null;

    Widget buildSpreadImage(int pageNum) {
      final filePath = _pageFilePath(pageNum);
      Widget img = Image.file(
        File(filePath),
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) =>
            _ImageMushafMissingPageFallback(
          pageNumber: pageNum,
          totalPages: _totalPages,
          downloadTitle: widget.config.downloadTitle,
          inkColor: paperTheme.inkColor,
          onRedownloadPressed: onRedownloadPressed,
        ),
      );
      if (colorFilter != null) {
        img = ColorFiltered(colorFilter: colorFilter, child: img);
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: img,
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onToggleUi,
      onDoubleTap: () {
        if (_desktopZoomScale > 1.05) {
          _zoomReset();
        } else {
          _applyDesktopZoom(2.0);
        }
      },
      child: InteractiveViewer(
        transformationController: _spreadTransformController,
        minScale: 1.0,
        maxScale: 3.5,
        panEnabled: _isPageZoomed || _desktopZoomScale > 1.02,
        scaleEnabled: true,
        onInteractionEnd: (_) {
          final scale = _spreadTransformController.value.getMaxScaleOnAxis();
          if (scale <= 1.03 && scale != 1.0) {
            _zoomReset();
          } else {
            setState(() {
              _desktopZoomScale = scale;
              _isPageZoomed = scale > 1.02;
            });
          }
        },
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Container(
                decoration: BoxDecoration(
                  color: paperTheme.paperColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: paperTheme.inkColor.withValues(alpha: 0.10),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: buildSpreadImage(rightPage)),
                      if (leftPage != null) ...[
                        Container(
                          width: 1,
                          margin: const EdgeInsets.symmetric(vertical: 14),
                          color: paperTheme.inkColor.withValues(alpha: 0.10),
                        ),
                        Expanded(child: buildSpreadImage(leftPage)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageMushafPageTile extends StatefulWidget {
  final String filePath;
  final int pageNumber;
  final int totalPages;
  final String downloadTitle;
  final bool isMultiTouch;
  final double externalZoomScale;
  final ColorFilter? colorFilter;
  final Color inkColor;
  final VoidCallback onToggleUi;
  final ValueChanged<bool> onZoomStateChanged;
  final VoidCallback onRedownloadPressed;

  const _ImageMushafPageTile({
    super.key,
    required this.filePath,
    required this.pageNumber,
    required this.totalPages,
    required this.downloadTitle,
    required this.isMultiTouch,
    this.externalZoomScale = 1.0,
    required this.colorFilter,
    required this.inkColor,
    required this.onToggleUi,
    required this.onZoomStateChanged,
    required this.onRedownloadPressed,
  });

  @override
  State<_ImageMushafPageTile> createState() => _ImageMushafPageTileState();
}

class _ImageMushafPageTileState extends State<_ImageMushafPageTile> {
  final TransformationController _transformController =
      TransformationController();
  Offset? _doubleTapPosition;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _transformController.addListener(_onTransformChanged);
    if (widget.externalZoomScale > 1.01) {
      _applyExternalZoom(widget.externalZoomScale);
    }
  }

  @override
  void didUpdateWidget(covariant _ImageMushafPageTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.externalZoomScale != widget.externalZoomScale) {
      _applyExternalZoom(widget.externalZoomScale);
    }
  }

  void _applyExternalZoom(double scale) {
    final safe = scale.clamp(1.0, 4.0);
    if (safe <= 1.01) {
      _transformController.value = Matrix4.identity();
    } else {
      _transformController.value = Matrix4.identity()
        ..scaleByDouble(safe, safe, 1.0, 1.0);
    }
  }

  @override
  void dispose() {
    _transformController.removeListener(_onTransformChanged);
    _transformController.dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    final scale = _transformController.value.getMaxScaleOnAxis();
    final zoomed = scale > 1.02;
    if (_isZoomed != zoomed) {
      setState(() {
        _isZoomed = zoomed;
      });
    }
    widget.onZoomStateChanged(zoomed);
  }

  void _handleDoubleTap(Size viewportSize) {
    final scale = _transformController.value.getMaxScaleOnAxis();
    if (scale > 1.05) {
      _transformController.value = Matrix4.identity();
      return;
    }
    const double targetScale = 2.2;
    final pos = _doubleTapPosition ?? Offset.zero;
    final minDx = -(targetScale - 1.0) * viewportSize.width;
    final minDy = -(targetScale - 1.0) * viewportSize.height;
    final dx = (-pos.dx * (targetScale - 1.0)).clamp(minDx, 0.0);
    final dy = (-pos.dy * (targetScale - 1.0)).clamp(minDy, 0.0);
    final matrix = Matrix4.identity()
      ..translateByDouble(dx, dy, 0.0, 1.0)
      ..scaleByDouble(targetScale, targetScale, 1.0, 1.0);
    _transformController.value = matrix;
  }

  @override
  Widget build(BuildContext context) {
    Widget imageWidget = Image.file(
      File(widget.filePath),
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) =>
          _ImageMushafMissingPageFallback(
        pageNumber: widget.pageNumber,
        totalPages: widget.totalPages,
        downloadTitle: widget.downloadTitle,
        inkColor: widget.inkColor,
        onRedownloadPressed: widget.onRedownloadPressed,
      ),
    );

    if (widget.colorFilter != null) {
      imageWidget = ColorFiltered(
        colorFilter: widget.colorFilter!,
        child: imageWidget,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportSize = Size(constraints.maxWidth, constraints.maxHeight);
        final bool isMobile = constraints.maxWidth < 520;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onToggleUi,
          onDoubleTapDown: (details) =>
              _doubleTapPosition = details.localPosition,
          onDoubleTap: () => _handleDoubleTap(viewportSize),
          child: InteractiveViewer(
            transformationController: _transformController,
            minScale: 1.0,
            maxScale: 4.0,
            panEnabled: _isZoomed || widget.isMultiTouch,
            scaleEnabled: true,
            clipBehavior: Clip.hardEdge,
            onInteractionEnd: (_) {
              final scale = _transformController.value.getMaxScaleOnAxis();
              if (scale <= 1.03 && scale != 1.0) {
                _transformController.value = Matrix4.identity();
              }
            },
            child: SizedBox.expand(
              child: Center(
                child: Padding(
                  padding: isMobile
                      ? EdgeInsets.zero
                      : const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: imageWidget,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ImageMushafMissingPageFallback extends StatelessWidget {
  final int pageNumber;
  final int totalPages;
  final String downloadTitle;
  final Color inkColor;
  final VoidCallback onRedownloadPressed;

  const _ImageMushafMissingPageFallback({
    required this.pageNumber,
    required this.totalPages,
    required this.downloadTitle,
    required this.inkColor,
    required this.onRedownloadPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              FluentIcons.document_error_24_regular,
              size: 48,
              color: inkColor.withValues(alpha: 0.55),
            ),
            const Gap(14),
            Text(
              "Page $pageNumber file is missing",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: inkColor,
              ),
            ),
            const Gap(6),
            Text(
              "Re-download the offline $downloadTitle package to restore all $totalPages pages.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: inkColor.withValues(alpha: 0.65),
              ),
            ),
            const Gap(16),
            FilledButton.icon(
              onPressed: onRedownloadPressed,
              icon: const Icon(
                FluentIcons.arrow_clockwise_24_regular,
                size: 18,
              ),
              label: Text(l10n.retryDownload),
            ),
          ],
        ),
      ),
    );
  }
}
