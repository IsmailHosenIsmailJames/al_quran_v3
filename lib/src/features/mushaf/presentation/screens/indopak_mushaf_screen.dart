import "dart:async";
import "dart:io";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/features/home/presentation/cubit/quran_history_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/indopak_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/indopak_mushaf_metadata.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_state.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/kfgqpc_v4_layout_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_app_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_bottom_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_delete_dialog.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_jump_bottom_sheet.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/get_page_number.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/screens/quran_script_view.dart";
import "package:al_quran_v3/src/features/surah_info/presentation/widgets/surah_info_header_builder.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";
import "package:wakelock_plus/wakelock_plus.dart";

/// Paper & ink color palette for the monochrome 13-Line Indo-Pak Mushaf.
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

/// Native, fast-loading 13-Line Indo-Pak Mushaf reader (847 pages) with
/// Cloudflare R2 caching, adjacent prefetching, optional offline ZIP download,
/// pinch/double-tap zoom, and paper/dark mode color inversion.
class IndopakMushafScreen extends StatefulWidget {
  final int? initialPage;

  const IndopakMushafScreen({super.key, this.initialPage});

  @override
  State<IndopakMushafScreen> createState() => _IndopakMushafScreenState();
}

class _IndopakMushafScreenState extends State<IndopakMushafScreen> {
  late final IndoPakMushafCubit _cubit;
  bool _provideLocally = false;

  @override
  void initState() {
    super.initState();
    IndoPakMushafCubit? ancestorCubit;
    try {
      ancestorCubit = context.read<IndoPakMushafCubit>();
    } catch (_) {
      ancestorCubit = null;
    }

    if (ancestorCubit != null) {
      _cubit = ancestorCubit;
      _provideLocally = false;
    } else {
      _cubit = getIt<IndoPakMushafCubit>();
      _provideLocally = true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cubit.prepareForOpen(initialPage: widget.initialPage);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final view = _IndoPakMushafReaderBody(initialPage: widget.initialPage);
    if (_provideLocally) {
      return BlocProvider<IndoPakMushafCubit>.value(
        value: _cubit,
        child: view,
      );
    }
    return view;
  }
}

class _IndoPakMushafReaderBody extends StatefulWidget {
  final int? initialPage;

  const _IndoPakMushafReaderBody({this.initialPage});

  @override
  State<_IndoPakMushafReaderBody> createState() =>
      _IndoPakMushafReaderBodyState();
}

class _IndoPakMushafReaderBodyState extends State<_IndoPakMushafReaderBody> {
  static const String _themeHiveKey = "mushaf_theme_mode";

  late PageController _pageController;
  int _currentPage = 1;
  String _themeMode = "auto";
  bool _isPageZoomed = false;
  Timer? _historyDebounceTimer;

  @override
  void initState() {
    super.initState();
    final cubitState = context.read<IndoPakMushafCubit>().state;
    _currentPage = (widget.initialPage ?? cubitState.currentPage).clamp(
      1,
      IndopakMushafMetadata.totalPages,
    );
    _pageController = PageController(initialPage: _currentPage - 1);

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
  void dispose() {
    _historyDebounceTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _syncPageControllerTo(int page) {
    final targetIdx = (page - 1).clamp(0, IndopakMushafMetadata.totalPages - 1);
    if (_pageController.hasClients) {
      final currentIdx = _pageController.page?.round();
      if (currentIdx != targetIdx) {
        _pageController.jumpToPage(targetIdx);
      }
    }
  }

  void _goToPage(int page) {
    final safePage = page.clamp(1, IndopakMushafMetadata.totalPages);
    setState(() {
      _currentPage = safePage;
      _isPageZoomed = false;
    });
    _syncPageControllerTo(safePage);
    context.read<IndoPakMushafCubit>().setPage(safePage);
    _scheduleHistorySave(safePage);
  }

  void _nextPage() {
    if (_currentPage < IndopakMushafMetadata.totalPages) {
      _goToPage(_currentPage + 1);
    }
  }

  void _prevPage() {
    if (_currentPage > 1) {
      _goToPage(_currentPage - 1);
    }
  }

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
        final details = IndopakMushafMetadata.getPageDetails(page);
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
      mushafType: MushafType.indopak,
      onPageSelected: _goToPage,
    );
  }

  Future<void> _handleDeleteData() async {
    final confirmed = await showMushafDeleteDialog(context);
    if (confirmed == true && mounted) {
      await context.read<IndoPakMushafCubit>().deleteOfflineData();
    }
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

    final details = IndopakMushafMetadata.getPageDetails(_currentPage);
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
    if (type == MushafType.indopak) return;
    MushafTypePreference.setPreferredMushafType(type);
    final targetPage = MushafPageHelper.convertPageBetweenTypes(
      _currentPage,
      from: MushafType.indopak,
      to: type,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => KfgqpcV4LayoutScreen(initialPage: targetPage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final brightness = Theme.brightnessOf(context);
    final isDark = brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final paperTheme = IndoPakPaperTheme.resolve(_themeMode, brightness);
    final colorFilter = paperTheme.isIdentity
        ? null
        : ColorFilter.matrix(
            IndoPakPaperTheme.buildColorMatrix(
              paperColor: paperTheme.paperColor,
              inkColor: paperTheme.inkColor,
            ),
          );
    final cubit = context.read<IndoPakMushafCubit>();

    return MultiBlocListener(
      listeners: [
        BlocListener<IndoPakMushafCubit, IndoPakMushafState>(
          listenWhen: (prev, curr) => prev.currentPage != curr.currentPage,
          listener: (context, state) {
            if (state.currentPage != _currentPage) {
              setState(() {
                _currentPage = state.currentPage;
                _isPageZoomed = false;
              });
              _syncPageControllerTo(state.currentPage);
              _scheduleHistorySave(state.currentPage);
            }
          },
        ),
        BlocListener<IndoPakMushafCubit, IndoPakMushafState>(
          listenWhen: (prev, curr) =>
              (!prev.isFullyDownloaded && curr.isFullyDownloaded) ||
              (!prev.hasOfflineError && curr.hasOfflineError),
          listener: (context, state) {
            if (state.isFullyDownloaded) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Indo-Pak Mushaf (847 pages) is ready for offline reading.",
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            } else if (state.hasOfflineError &&
                state.offlineErrorMessage.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.offlineDownloadStatus),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<IndoPakMushafCubit, IndoPakMushafState>(
        builder: (context, state) {
          final isUiVisible = state.isUiVisible;

          return CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.arrowLeft): _nextPage,
              const SingleActivator(LogicalKeyboardKey.arrowRight): _prevPage,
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
                          mushafType: MushafType.indopak,
                          onSwitchMushafType: _switchToMushafType,
                          isOfflineReady: state.isFullyDownloaded,
                          isDownloadingOffline:
                              state.isDownloadingOffline ||
                              state.isExtractingOffline,
                          offlineDownloadProgress:
                              state.offlineDownloadProgress,
                          onDownloadOfflinePressed: kIsWeb
                              ? null
                              : cubit.downloadOfflinePackage,
                          onCancelOfflineDownloadPressed:
                              cubit.cancelOfflineDownload,
                        ),
                        if (isUiVisible &&
                            (state.isDownloadingOffline ||
                                state.isExtractingOffline))
                          _OfflineDownloadBanner(
                            progress: state.offlineDownloadProgress,
                            status: state.offlineDownloadStatus,
                            isExtracting: state.isExtractingOffline,
                            primaryColor: themeState.primary,
                            isDark: isDark,
                            onCancel: cubit.cancelOfflineDownload,
                          ),
                        Expanded(
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: PageView.builder(
                              controller: _pageController,
                              physics: _isPageZoomed
                                  ? const NeverScrollableScrollPhysics()
                                  : const PageScrollPhysics(),
                              itemCount: IndopakMushafMetadata.totalPages,
                              onPageChanged: (index) {
                                final newPage = index + 1;
                                setState(() {
                                  _currentPage = newPage;
                                  _isPageZoomed = false;
                                });
                                cubit.setPage(newPage);
                                _scheduleHistorySave(newPage);
                              },
                              itemBuilder: (context, index) {
                                final pageNumber = index + 1;
                                return _IndoPakMushafPageTile(
                                  key: ValueKey(
                                    "indopak_p_${pageNumber}_${state.cacheRevision}",
                                  ),
                                  pageNumber: pageNumber,
                                  colorFilter: colorFilter,
                                  paperColor: paperTheme.paperColor,
                                  inkColor: paperTheme.inkColor,
                                  primaryColor: themeState.primary,
                                  onToggleUi: cubit.toggleUiVisibility,
                                  onZoomStateChanged: (zoomed) {
                                    if (pageNumber == _currentPage &&
                                        _isPageZoomed != zoomed) {
                                      setState(() {
                                        _isPageZoomed = zoomed;
                                      });
                                    }
                                  },
                                  onSwitchToReadingMode: () =>
                                      _switchToScriptView(false),
                                );
                              },
                            ),
                          ),
                        ),
                        MushafBottomBar(
                          currentPage: _currentPage,
                          totalPages: IndopakMushafMetadata.totalPages,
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
                                      color: Colors.black.withValues(
                                        alpha: 0.15,
                                      ),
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
      ),
    );
  }
}

class _OfflineDownloadBanner extends StatelessWidget {
  final double progress;
  final String status;
  final bool isExtracting;
  final Color primaryColor;
  final bool isDark;
  final VoidCallback onCancel;

  const _OfflineDownloadBanner({
    required this.progress,
    required this.status,
    required this.isExtracting,
    required this.primaryColor,
    required this.isDark,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).clamp(0, 100).toStringAsFixed(0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        status.isNotEmpty
                            ? status
                            : (isExtracting
                                  ? "Extracting pages..."
                                  : "Downloading Indo-Pak Mushaf..."),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.grey.shade800,
                        ),
                      ),
                    ),
                    const Gap(8),
                    Text(
                      "$pct%",
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
                const Gap(4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress > 0 ? progress : null,
                    minHeight: 4,
                    backgroundColor: primaryColor.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                ),
              ],
            ),
          ),
          if (!isExtracting) ...[
            const Gap(6),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: onCancel,
              tooltip: AppLocalizations.of(context).cancel,
            ),
          ],
        ],
      ),
    );
  }
}

class _IndoPakMushafPageTile extends StatefulWidget {
  final int pageNumber;
  final ColorFilter? colorFilter;
  final Color paperColor;
  final Color inkColor;
  final Color primaryColor;
  final VoidCallback onToggleUi;
  final ValueChanged<bool> onZoomStateChanged;
  final VoidCallback onSwitchToReadingMode;

  const _IndoPakMushafPageTile({
    super.key,
    required this.pageNumber,
    required this.colorFilter,
    required this.paperColor,
    required this.inkColor,
    required this.primaryColor,
    required this.onToggleUi,
    required this.onZoomStateChanged,
    required this.onSwitchToReadingMode,
  });

  @override
  State<_IndoPakMushafPageTile> createState() => _IndoPakMushafPageTileState();
}

class _IndoPakMushafPageTileState extends State<_IndoPakMushafPageTile> {
  final TransformationController _transformController =
      TransformationController();
  Offset? _doubleTapPosition;

  File? _file;
  bool _loading = !kIsWeb;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _transformController.addListener(_onTransformChanged);
    if (!kIsWeb) {
      _loadPage();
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
    widget.onZoomStateChanged(scale > 1.02);
  }

  Future<void> _loadPage() async {
    setState(() {
      _loading = true;
      _hasError = false;
    });

    try {
      final cubit = context.read<IndoPakMushafCubit>();
      final file = await cubit.loadPageFile(widget.pageNumber);
      if (!mounted) return;
      if (file != null) {
        setState(() {
          _file = file;
          _loading = false;
          _hasError = false;
        });
      } else {
        setState(() {
          _loading = false;
          _hasError = true;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _hasError = true;
      });
    }
  }

  void _handleDoubleTap() {
    final scale = _transformController.value.getMaxScaleOnAxis();
    if (scale > 1.05) {
      _transformController.value = Matrix4.identity();
      return;
    }
    const double targetScale = 2.2;
    final pos = _doubleTapPosition ?? Offset.zero;
    final dx = -pos.dx * (targetScale - 1.0);
    final dy = -pos.dy * (targetScale - 1.0);
    final matrix = Matrix4.identity()
      ..translateByDouble(dx, dy, 0.0, 1.0)
      ..scaleByDouble(targetScale, targetScale, 1.0, 1.0);
    _transformController.value = matrix;
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb && _loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2.8,
                valueColor: AlwaysStoppedAnimation<Color>(widget.primaryColor),
              ),
            ),
            const Gap(12),
            Text(
              "Page ${widget.pageNumber}",
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: widget.inkColor.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      );
    }

    if (!kIsWeb && (_hasError || _file == null)) {
      return _buildErrorFallback(context);
    }

    Widget imageWidget;
    if (kIsWeb) {
      imageWidget = Image.network(
        IndoPakMushafDataSource.pageUrl(widget.pageNumber),
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.8,
              valueColor: AlwaysStoppedAnimation<Color>(widget.primaryColor),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) =>
            _buildErrorFallback(context),
      );
    } else {
      imageWidget = Image.file(
        _file!,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) =>
            _buildErrorFallback(context),
      );
    }

    if (widget.colorFilter != null) {
      imageWidget = ColorFiltered(
        colorFilter: widget.colorFilter!,
        child: imageWidget,
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onToggleUi,
      onDoubleTapDown: (details) => _doubleTapPosition = details.localPosition,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformController,
        minScale: 1.0,
        maxScale: 3.5,
        panEnabled: true,
        scaleEnabled: true,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: imageWidget,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorFallback(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              FluentIcons.wifi_off_24_regular,
              size: 48,
              color: widget.inkColor.withValues(alpha: 0.55),
            ),
            const Gap(14),
            Text(
              "Unable to load page ${widget.pageNumber}",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: widget.inkColor,
              ),
            ),
            const Gap(6),
            Text(
              "Check your internet connection or download all pages for offline reading.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: widget.inkColor.withValues(alpha: 0.65),
              ),
            ),
            const Gap(16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                if (!kIsWeb)
                  FilledButton.icon(
                    onPressed: _loadPage,
                    icon: const Icon(
                      FluentIcons.arrow_clockwise_24_regular,
                      size: 18,
                    ),
                    label: Text(l10n.retryDownload),
                  ),
                OutlinedButton.icon(
                  onPressed: widget.onSwitchToReadingMode,
                  icon: const Icon(FluentIcons.book_24_regular, size: 18),
                  label: const Text("Reading Mode"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
