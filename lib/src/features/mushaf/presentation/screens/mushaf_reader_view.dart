import "dart:async";
import "dart:collection";
import "dart:convert";
import "dart:developer";
import "dart:io";
import "dart:isolate";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/home/presentation/cubit/quran_history_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/data/datasources/mushaf_local_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/domain/utils/mushaf_page_helper.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_state.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/hafizi_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/madinah_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/mushaf_download_view.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_app_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_bottom_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_delete_dialog.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_desktop_nav_buttons.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_jump_bottom_sheet.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_native_page_view.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_vertical_scroll_helper.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_script_function.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/script_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/tajweed_text_preser.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_state.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/word_playing_state_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/screens/quran_script_view.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/auto_scroll/auto_scroll_floating_hud.dart";
import "package:al_quran_v3/src/features/surah_info/presentation/widgets/surah_info_header_builder.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/foundation.dart";
import "package:flutter/gestures.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_inappwebview/flutter_inappwebview.dart";
import "package:gap/gap.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";
import "package:scrollable_positioned_list/scrollable_positioned_list.dart";
import "package:wakelock_plus/wakelock_plus.dart";

Future<
  ({
    List<dynamic> pages,
    String surahNamesJson,
    List<String> surahNamesList,
    List<int> openingSurahs,
  })
>
_decodeMushafResources(String pagesRaw, String namesRaw) async {
  return Isolate.run(() {
    final pages = jsonDecode(pagesRaw) as List<dynamic>;
    final names = (jsonDecode(namesRaw) as List<dynamic>)
        .map((e) => e.toString())
        .toList();
    final openingSurahs = MushafPageHelper.computePageOpeningSurahNumbers(pages);
    return (
      pages: pages,
      surahNamesJson: namesRaw,
      surahNamesList: names,
      openingSurahs: openingSurahs,
    );
  });
}

/// Full-featured, interactive Mushaf reader view.
class MushafReaderView extends StatefulWidget {
  final String baseDirPath;
  final int initialPage;
  final ValueChanged<int>? onPageChanged;
  final VoidCallback? onDeleteData;

  const MushafReaderView({
    super.key,
    required this.baseDirPath,
    this.initialPage = 1,
    this.onPageChanged,
    this.onDeleteData,
  });

  @override
  State<MushafReaderView> createState() => _MushafReaderViewState();
}

class _MushafReaderViewState extends State<MushafReaderView> {
  static const String _themeHiveKey = "mushaf_theme_mode";

  InAppWebViewController? _controller;
  int _currentPage = 1;
  bool _isHtmlSynced = false;
  bool _isWebViewReady = false;
  bool _webViewLoadFinished = false;
  bool _hasInjectedInitialPage = false;

  List<dynamic>? _pagesData;
  String? _surahNamesRaw;
  List<String>? _surahNamesList;
  List<int>? _openingSurahs;

  String _themeMode = "auto";
  Timer? _historyDebounceTimer;
  Brightness? _lastBrightness;
  int? _highlightedWordId;
  double _nativeZoomScale = 1.0;
  bool _isVerticalMode = true;
  bool _isDualPageSpread = true;
  bool _resourceLoadFailed = false;
  final ItemScrollController _verticalItemScrollController =
      ItemScrollController();
  final ItemPositionsListener _verticalItemPositionsListener =
      ItemPositionsListener.create();
  final ScrollOffsetController _verticalScrollOffsetController =
      ScrollOffsetController();
  final MushafVerticalAutoScrollDriver _autoScrollDriver =
      MushafVerticalAutoScrollDriver();
  AutoScrollCubit? _autoScrollCubit;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, MushafPageHelper.totalPages);
    _isVerticalMode = MushafScrollModePreference.isVertical();
    if (Hive.isBoxOpen("user")) {
      final savedTheme = Hive.box("user").get(_themeHiveKey);
      if (savedTheme is String && savedTheme.isNotEmpty) {
        _themeMode = savedTheme;
      }
      if (Hive.box("user").get("keep_wake_lock", defaultValue: false) == true) {
        WakelockPlus.enable().catchError((_) {});
      }
    }
    _prepareMushafResources();
    _scheduleHistorySave(_currentPage);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _autoScrollCubit ??= MushafVerticalAutoScrollDriver.maybeReadCubit(context);
    final brightness = Theme.brightnessOf(context);
    if (_lastBrightness != null && _lastBrightness != brightness) {
      _applyThemeToWebView(brightness);
    }
    _lastBrightness = brightness;
  }

  @override
  void didUpdateWidget(covariant MushafReaderView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPage != oldWidget.initialPage) {
      final safePage = widget.initialPage.clamp(
        1,
        MushafPageHelper.totalPages,
      );
      if (safePage != _currentPage) {
        setState(() {
          _currentPage = safePage;
        });
        _renderCurrentPageInWebView();
      }
    }
  }

  @override
  void dispose() {
    _historyDebounceTimer?.cancel();
    _autoScrollDriver.dispose();
    if (_autoScrollCubit?.state.isActive == true) {
      _autoScrollCubit?.deactivate();
    }
    super.dispose();
  }

  Future<void> _prepareMushafResources() async {
    if (!kIsWeb && !Platform.isLinux) {
      await MushafLocalDataSource().syncBundledIndexHtml(widget.baseDirPath);
    }
    if (!mounted) return;
    setState(() {
      _isHtmlSynced = true;
    });

    try {
      final pagesFile = File("${widget.baseDirPath}/script/quran_pages.json");
      final namesFile = File("${widget.baseDirPath}/surah_name.json");
      if (await pagesFile.exists() && await namesFile.exists()) {
        final pagesRaw = await pagesFile.readAsString();
        final namesRaw = await namesFile.readAsString();
        final decoded = await _decodeMushafResources(pagesRaw, namesRaw);
        if (!mounted) return;
        _pagesData = decoded.pages;
        _surahNamesRaw = decoded.surahNamesJson;
        _surahNamesList = decoded.surahNamesList;
        _openingSurahs = decoded.openingSurahs;
        if (!kIsWeb && Platform.isLinux) {
          setState(() {
            _isWebViewReady = true;
          });
        } else {
          _tryInjectInitialPage();
        }
      } else if (!kIsWeb && Platform.isLinux && mounted) {
        setState(() {
          _resourceLoadFailed = true;
        });
      }
    } catch (e) {
      log("Error loading Mushaf resources: $e", name: "MushafReaderView");
      if (!kIsWeb && Platform.isLinux && mounted) {
        setState(() {
          _resourceLoadFailed = true;
        });
      }
    }
  }

  void _tryInjectInitialPage() {
    if (_hasInjectedInitialPage ||
        !_webViewLoadFinished ||
        _controller == null ||
        _pagesData == null ||
        _surahNamesRaw == null ||
        _openingSurahs == null) {
      return;
    }

    _hasInjectedInitialPage = true;
    final int idx = (_currentPage - 1).clamp(0, _pagesData!.length - 1);
    final String pageJson = jsonEncode(_pagesData![idx]);
    final int openingSurah = _openingSurahs![idx];
    final String namesLiteral = jsonEncode(_surahNamesRaw);
    final String resolvedTheme = _resolveWebTheme(Theme.brightnessOf(context));

    final String scrollModeStr = _isVerticalMode ? "vertical" : "horizontal";

    _controller!.evaluateJavascript(
      source:
          "setTheme(${jsonEncode(resolvedTheme)});"
          "initializePageData($pageJson, $namesLiteral, $_currentPage, $openingSurah, ${jsonEncode(scrollModeStr)});",
    );

    if (mounted) {
      setState(() {
        _isWebViewReady = true;
      });
    }
  }

  void _renderCurrentPageInWebView() {
    if (!_isWebViewReady || _controller == null || _pagesData == null) return;
    if (_isVerticalMode) {
      _controller!.evaluateJavascript(
        source: "jumpToVerticalPage($_currentPage);",
      );
      return;
    }
    final int idx = (_currentPage - 1).clamp(0, _pagesData!.length - 1);
    final String pageJson = jsonEncode(_pagesData![idx]);
    final int openingSurah =
        (_openingSurahs != null && idx < _openingSurahs!.length)
        ? _openingSurahs![idx]
        : 1;
    _controller!.evaluateJavascript(
      source: "loadSinglePage($pageJson, $_currentPage, $openingSurah);",
    );
  }

  String _resolveWebTheme(Brightness brightness) {
    if (_themeMode == "auto") {
      return brightness == Brightness.dark ? "dark" : "paper";
    }
    return _themeMode;
  }

  void _applyThemeToWebView(Brightness brightness) {
    if (_controller == null || !_webViewLoadFinished) return;
    final resolved = _resolveWebTheme(brightness);
    _controller!.evaluateJavascript(
      source: "setTheme(${jsonEncode(resolved)});",
    );
  }

  void _onThemeSelected(String mode) {
    setState(() {
      _themeMode = mode;
    });
    if (Hive.isBoxOpen("user")) {
      Hive.box("user").put(_themeHiveKey, mode);
    }
    _applyThemeToWebView(Theme.brightnessOf(context));
  }

  void _handleFlutterMessage(String jsonMessage) {
    try {
      final data = jsonDecode(jsonMessage) as Map<String, dynamic>;
      final String? type = data["type"]?.toString();

      if (type == "navigate") {
        final dir = data["direction"]?.toString();
        if (dir == "next") {
          _nextPage();
        } else if (dir == "prev") {
          _prevPage();
        }
        return;
      }

      if (type == "page_changed") {
        final page = _parseInt(data["page"], _currentPage).clamp(
          1,
          MushafPageHelper.totalPages,
        );
        if (page != _currentPage && mounted) {
          _onVisiblePageChanged(page);
        }
        return;
      }

      if (type == "user_touch_scroll") {
        _autoScrollCubit?.pauseByTouch();
        return;
      }

      if (type == "auto_scroll_ended") {
        _autoScrollCubit?.pause();
        return;
      }

      if (type == "fab_visibility") {
        final visible = data["visible"] == true;
        if (_autoScrollDriver.isFabVisible != visible && mounted) {
          setState(() => _autoScrollDriver.isFabVisible = visible);
        }
        return;
      }

      final int surah = _parseInt(data["surah"], 1);
      final int wordId = _parseInt(data["wordId"], 1);
      final int page = _parseInt(data["page"], _currentPage);

      if (type == "word_long_press") {
        _openWordPopup(surah: surah, wordId: wordId, page: page);
        return;
      }

      log(
        "Word tapped: surah=$surah, wordId=$wordId, page=$page",
        name: "MushafReaderView",
      );
      AudioPlayerManager.playWordWithWordId(surah, wordId, page);
    } catch (e) {
      log("Error parsing Mushaf JS message: $e", name: "MushafReaderView");
    }
  }

  int _parseInt(dynamic value, int fallback) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? "") ?? fallback;
  }

  Future<void> _openWordPopup({
    required int surah,
    required int wordId,
    required int page,
  }) async {
    final String? wordKey = QuranScriptFunction.getAyahKeyFromWordId(
      surah: surah,
      wordId: wordId,
      page: page,
    );
    if (wordKey == null || !mounted) return;
    final parts = wordKey.split(":");
    if (parts.length < 3) return;
    final int ayah = int.tryParse(parts[1]) ?? 1;
    final int wordNumber = int.tryParse(parts[2]) ?? 1;

    final List<String> words = QuranScriptFunction.getWordListOfAyah(
      QuranScriptType.uthmani,
      surah.toString(),
      ayah.toString(),
      circleJojom: false,
    );
    if (!mounted) return;
    await openWordPopupForAyah(
      context: context,
      surahNumber: surah,
      ayahNumber: ayah,
      wordCount: words.length > 1 ? words.length : wordNumber + 1,
      tappedIndex: (wordNumber - 1).clamp(0, 1000),
    );
  }

  void _handleQuranScheme(String url) {
    try {
      final uri = Uri.parse(url);
      final surah = uri.queryParameters["surah"];
      final wordId = uri.queryParameters["wordId"];
      final page = uri.queryParameters["page"];
      log(
        "Word tapped (scheme): surah=$surah, wordId=$wordId, page=$page",
        name: "MushafReaderView",
      );
    } catch (e) {
      log("Error parsing quran scheme: $e", name: "MushafReaderView");
    }
  }

  void _onVisiblePageChanged(int page) {
    final safePage = page.clamp(1, MushafPageHelper.totalPages);
    if (safePage == _currentPage) return;
    setState(() {
      _currentPage = safePage;
      _highlightedWordId = null;
    });
    widget.onPageChanged?.call(safePage);
    _scheduleHistorySave(safePage);
    if (_isVerticalMode && _autoScrollCubit?.state.isActive == true) {
      _autoScrollCubit!.updateCurrentIndex(
        safePage - 1,
        ayahKey: "Page $safePage",
      );
    }
  }

  void _goToPage(int page) {
    if (page < 1 || page > MushafPageHelper.totalPages) return;
    setState(() {
      _currentPage = page;
      _highlightedWordId = null;
    });
    _renderCurrentPageInWebView();
    widget.onPageChanged?.call(page);
    _scheduleHistorySave(page);
    if (_isVerticalMode && _autoScrollCubit?.state.isActive == true) {
      _autoScrollCubit!.updateCurrentIndex(page - 1, ayahKey: "Page $page");
    }
  }

  void _toggleScrollMode() {
    final nextVertical = !_isVerticalMode;
    if (!nextVertical && _autoScrollCubit?.state.isActive == true) {
      _stopAutoScroll();
      _autoScrollCubit?.deactivate();
    }
    setState(() {
      _isVerticalMode = nextVertical;
      _nativeZoomScale = 1.0;
    });
    MushafScrollModePreference.setVertical(nextVertical);
    if (!Platform.isLinux && _isWebViewReady && _controller != null) {
      final modeStr = nextVertical ? "vertical" : "horizontal";
      _controller!.evaluateJavascript(
        source: "setScrollMode(${jsonEncode(modeStr)}, $_currentPage);",
      );
    }
  }

  void _scrollVerticalBy(double offset) {
    if (!_isVerticalMode) return;
    _autoScrollCubit?.pauseByTouch();
    if (!kIsWeb && Platform.isLinux) {
      if (_verticalItemScrollController.isAttached) {
        _verticalScrollOffsetController.animateScroll(
          offset: offset,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
      return;
    }
    _controller?.evaluateJavascript(
      source: "window.scrollBy({top: $offset, behavior: 'smooth'});",
    );
  }

  void _startAutoScroll() {
    final cubit =
        _autoScrollCubit ?? MushafVerticalAutoScrollDriver.maybeReadCubit(context);
    if (cubit == null) return;
    cubit.activate(
      initialAyahKey: "Page $_currentPage",
      initialIndex: (_currentPage - 1).clamp(0, MushafPageHelper.totalPages - 1),
    );
  }

  void _stopAutoScroll() {
    if (!kIsWeb && Platform.isLinux) {
      _autoScrollDriver.stopContinuousScroll(
        itemController: _verticalItemScrollController,
        offsetController: _verticalScrollOffsetController,
      );
    } else if (_isWebViewReady && _controller != null) {
      _controller!.evaluateJavascript(source: "setAutoScroll(false, 1.0);");
    }
  }

  bool get _isSpreadActiveOnCurrentScreen =>
      !_isVerticalMode &&
      !kIsWeb &&
      Platform.isLinux &&
      _isDualPageSpread &&
      MediaQuery.sizeOf(context).width >= 980;

  void _nextPage() {
    if (_isSpreadActiveOnCurrentScreen) {
      final int rightPage = _currentPage.isOdd
          ? _currentPage
          : (_currentPage - 1).clamp(1, MushafPageHelper.totalPages);
      final int target = (rightPage + 2).clamp(1, MushafPageHelper.totalPages);
      if (target != _currentPage) _goToPage(target);
      return;
    }
    _goToPage(_currentPage + 1);
  }

  void _prevPage() {
    if (_isSpreadActiveOnCurrentScreen) {
      final int rightPage = _currentPage.isOdd
          ? _currentPage
          : (_currentPage - 1).clamp(1, MushafPageHelper.totalPages);
      final int target = (rightPage - 2).clamp(1, MushafPageHelper.totalPages);
      if (target != _currentPage) _goToPage(target);
      return;
    }
    _goToPage(_currentPage - 1);
  }

  void _zoomIn() {
    setState(() {
      _nativeZoomScale = (_nativeZoomScale + 0.2).clamp(1.0, 3.0);
    });
  }

  void _zoomOut() {
    setState(() {
      _nativeZoomScale = (_nativeZoomScale - 0.2).clamp(1.0, 3.0);
    });
  }

  void _zoomReset() {
    setState(() {
      _nativeZoomScale = 1.0;
    });
  }

  void _scheduleHistorySave(int page) {
    _historyDebounceTimer?.cancel();
    _historyDebounceTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      try {
        final details = MushafPageHelper.getPageDetails(page);
        context.read<QuranHistoryCubit>().addHistory(
          ayahKey: "${details.surahNumber}:${details.startAyah}",
          pageNumber: page,
        );
      } catch (_) {}
    });
  }

  void _openJumpModal() {
    showMushafJumpModal(
      context: context,
      currentPage: _currentPage,
      mushafType: MushafType.uthmani,
      onPageSelected: _goToPage,
    );
  }

  void _openMushafLibrary() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MushafDownloadView(
          isStandaloneLibrary: true,
          currentReaderType: MushafType.uthmani,
        ),
      ),
    );
  }

  void _switchToMushafType(MushafType type) {
    if (type == MushafType.uthmani) return;
    MushafTypePreference.setPreferredMushafType(type);
    final targetPage = MushafPageHelper.convertPageBetweenTypes(
      _currentPage,
      from: MushafType.uthmani,
      to: type,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) {
          switch (type) {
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
            case MushafType.indopak:
            case MushafType.uthmani:
              return IndopakMushafScreen(
                initialPage: targetPage,
                autoDownload: true,
              );
          }
        },
      ),
    );
  }

  Future<void> _handleDeleteData() async {
    final confirmed = await showMushafDeleteDialog(context);
    if (confirmed == true && mounted) {
      widget.onDeleteData?.call();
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

    final details = MushafPageHelper.getPageDetails(_currentPage);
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

  Color _scaffoldPaperColor(bool isDark) {
    final resolved = _resolveWebTheme(isDark ? Brightness.dark : Brightness.light);
    switch (resolved) {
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

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final isDark = Theme.brightnessOf(context) == Brightness.dark;
    final cubit = context.read<MushafCubit>();
    final l10n = AppLocalizations.of(context);

    if (kIsWeb) {
      return Scaffold(
        backgroundColor: isDark
            ? const Color(0xFF121212)
            : const Color(0xFFFAF9F6),
        appBar: MushafAppBar(
          currentPage: _currentPage,
          isUiVisible: true,
          onJumpPressed: _openJumpModal,
          onDeletePressed: _handleDeleteData,
          onToggleFullscreen: () {},
          onSwitchToScriptView: _switchToScriptView,
          mushafType: MushafType.uthmani,
          onSwitchMushafType: _switchToMushafType,
          onOpenMushafList: _openMushafLibrary,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  FluentIcons.book_open_48_regular,
                  size: 56,
                  color: themeState.primary,
                ),
                const Gap(16),
                Text(
                  "${l10n.mushaf} WebView is not available on this platform.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _switchToMushafType(MushafType.indopak),
                      icon: const Icon(
                        FluentIcons.book_open_24_filled,
                        size: 18,
                      ),
                      label: const Text("Indopak 13 Line"),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _switchToScriptView(false),
                      icon: const Icon(FluentIcons.book_24_regular, size: 18),
                      label: const Text("Open Reading Mode"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget bodyContent = BlocBuilder<MushafCubit, MushafState>(
      buildWhen: (prev, curr) => prev.isUiVisible != curr.isUiVisible,
      builder: (context, state) {
        final isUiVisible = state.isUiVisible;

        final bool isLinuxNative = !kIsWeb && Platform.isLinux;
        final bool isDesktopScreen = MediaQuery.sizeOf(context).width >= 760;
        final autoScrollCubit =
            _autoScrollCubit ?? MushafVerticalAutoScrollDriver.maybeReadCubit(context);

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
                  _goToPage(MushafPageHelper.totalPages),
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
            if (isLinuxNative) ...{
              const SingleActivator(LogicalKeyboardKey.equal): _zoomIn,
              const SingleActivator(LogicalKeyboardKey.numpadAdd): _zoomIn,
              const SingleActivator(LogicalKeyboardKey.minus): _zoomOut,
              const SingleActivator(LogicalKeyboardKey.numpadSubtract):
                  _zoomOut,
              const SingleActivator(LogicalKeyboardKey.digit0): _zoomReset,
            },
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              backgroundColor: _scaffoldPaperColor(isDark),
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
                        mushafType: MushafType.uthmani,
                        onSwitchMushafType: _switchToMushafType,
                        onOpenMushafList: _openMushafLibrary,
                        isVerticalScroll: _isVerticalMode,
                        onToggleVerticalScroll: _toggleScrollMode,
                        isDualPageSpread: isLinuxNative
                            ? _isSpreadActiveOnCurrentScreen
                            : null,
                        onToggleDualPageSpread: isLinuxNative
                            ? () => setState(
                                () => _isDualPageSpread = !_isDualPageSpread,
                              )
                            : null,
                        zoomScale: isLinuxNative ? _nativeZoomScale : null,
                        onZoomIn: isLinuxNative ? _zoomIn : null,
                        onZoomOut: isLinuxNative ? _zoomOut : null,
                        onZoomReset: isLinuxNative ? _zoomReset : null,
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            if (isLinuxNative)
                              (_resourceLoadFailed
                                  ? Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(24),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              FluentIcons
                                                  .document_error_24_regular,
                                              size: 48,
                                              color: themeState.primary,
                                            ),
                                            const Gap(12),
                                            const Text(
                                              "Unable to load Mushaf page data.",
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const Gap(12),
                                            FilledButton.icon(
                                              onPressed: _handleDeleteData,
                                              icon: const Icon(
                                                FluentIcons
                                                    .arrow_clockwise_24_regular,
                                                size: 18,
                                              ),
                                              label: Text(l10n.retryDownload),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : (_pagesData != null &&
                                            _surahNamesList != null &&
                                            _openingSurahs != null
                                        ? NotificationListener<
                                            ScrollNotification
                                          >(
                                            onNotification: (notification) =>
                                                _autoScrollDriver
                                                    .handleScrollNotification(
                                              notification: notification,
                                              autoScrollCubit: autoScrollCubit,
                                              onFabVisibilityChanged: (_) {
                                                if (mounted) setState(() {});
                                              },
                                            ),
                                            child: MushafNativePageView(
                                              baseDirPath: widget.baseDirPath,
                                              pagesData: _pagesData!,
                                              surahNames: _surahNamesList!,
                                              openingSurahs: _openingSurahs!,
                                              currentPage: _currentPage,
                                              themeMode: _themeMode,
                                              zoomScale: _nativeZoomScale,
                                              isVertical: _isVerticalMode,
                                              isDualPageSpread:
                                                  _isSpreadActiveOnCurrentScreen,
                                              highlightedWordId:
                                                  _highlightedWordId,
                                              verticalItemScrollController:
                                                  _verticalItemScrollController,
                                              verticalItemPositionsListener:
                                                  _verticalItemPositionsListener,
                                              verticalScrollOffsetController:
                                                  _verticalScrollOffsetController,
                                              onVisiblePageChanged:
                                                  _onVisiblePageChanged,
                                              onWordTap: (surah, wordId, page) {
                                                setState(() {
                                                  _highlightedWordId = wordId;
                                                });
                                                AudioPlayerManager
                                                    .playWordWithWordId(
                                                  surah,
                                                  wordId,
                                                  page,
                                                );
                                              },
                                              onWordLongPress:
                                                  (surah, wordId, page) {
                                                setState(() {
                                                  _highlightedWordId = wordId;
                                                });
                                                _openWordPopup(
                                                  surah: surah,
                                                  wordId: wordId,
                                                  page: page,
                                                );
                                              },
                                              onToggleUi:
                                                  cubit.toggleUiVisibility,
                                              onNextPage: _nextPage,
                                              onPrevPage: _prevPage,
                                            ),
                                          )
                                        : const SizedBox.shrink()))
                            else if (!_isHtmlSynced)
                              const SizedBox.shrink()
                            else
                              Listener(
                                onPointerSignal: (event) {
                                  if (Platform.isWindows &&
                                      event is PointerScrollEvent) {
                                    _controller?.evaluateJavascript(
                                      source:
                                          "window.scrollBy({left: ${event.scrollDelta.dx}, top: ${event.scrollDelta.dy}, behavior: 'auto'});",
                                    );
                                  }
                                },
                                onPointerPanZoomUpdate: (event) {
                                  if (Platform.isWindows) {
                                    _controller?.evaluateJavascript(
                                      source:
                                          "window.scrollBy({left: ${-event.panDelta.dx}, top: ${-event.panDelta.dy}, behavior: 'auto'});",
                                    );
                                  }
                                },
                                child: InAppWebView(
                                  gestureRecognizers:
                                      <Factory<OneSequenceGestureRecognizer>>{
                                        Factory<VerticalDragGestureRecognizer>(
                                          () => VerticalDragGestureRecognizer(),
                                        ),
                                        Factory<
                                          HorizontalDragGestureRecognizer
                                        >(
                                          () =>
                                              HorizontalDragGestureRecognizer(),
                                        ),
                                        Factory<ScaleGestureRecognizer>(
                                          () => ScaleGestureRecognizer(),
                                        ),
                                      },
                                  initialUrlRequest: URLRequest(
                                    url: WebUri(
                                      Uri.file(
                                        "${widget.baseDirPath}/index.html",
                                      ).toString(),
                                    ),
                                  ),
                                    initialSettings: InAppWebViewSettings(
                                      javaScriptEnabled: true,
                                      transparentBackground: false,
                                      allowFileAccessFromFileURLs: true,
                                      allowUniversalAccessFromFileURLs: true,
                                      allowFileAccess: true,
                                      supportZoom: true,
                                      builtInZoomControls: true,
                                      displayZoomControls: false,
                                    ),
                                  initialUserScripts:
                                      UnmodifiableListView<UserScript>([
                                        UserScript(
                                          source: """
window.flutter_channel = { postMessage: function(message) { window.flutter_inappwebview.callHandler('flutter_channel', message); } };
document.addEventListener('click', function(e) {
  var isInteractive = e.target.closest('[data-word-id], .word, [onclick], button, a, input, select');
  if (!isInteractive) {
    if (window.flutter_inappwebview) {
      window.flutter_inappwebview.callHandler('toggle_ui');
    }
  }
});
""",
                                          injectionTime: UserScriptInjectionTime
                                              .AT_DOCUMENT_START,
                                        ),
                                      ]),
                                  onWebViewCreated: (controller) {
                                    _controller = controller;
                                    controller.addJavaScriptHandler(
                                      handlerName: "flutter_channel",
                                      callback: (args) {
                                        if (args.isNotEmpty) {
                                          _handleFlutterMessage(
                                            args[0].toString(),
                                          );
                                        }
                                      },
                                    );
                                    controller.addJavaScriptHandler(
                                      handlerName: "toggle_ui",
                                      callback: (args) {
                                        cubit.toggleUiVisibility();
                                      },
                                    );
                                    controller.addJavaScriptHandler(
                                      handlerName: "request_page",
                                      callback: (args) {
                                        if (args.isEmpty || _pagesData == null) {
                                          return null;
                                        }
                                        final page = _parseInt(args[0], 1).clamp(
                                          1,
                                          _pagesData!.length,
                                        );
                                        final idx = page - 1;
                                        final openingSurah =
                                            (_openingSurahs != null &&
                                                idx < _openingSurahs!.length)
                                            ? _openingSurahs![idx]
                                            : 1;
                                        return <String, dynamic>{
                                          "pageData": _pagesData![idx],
                                          "openingSurah": openingSurah,
                                        };
                                      },
                                    );
                                  },
                                  onLoadStop: (controller, url) async {
                                    _webViewLoadFinished = true;
                                    _tryInjectInitialPage();
                                  },
                                  shouldOverrideUrlLoading:
                                      (controller, navigationAction) async {
                                        final url =
                                            navigationAction.request.url
                                                ?.toString() ??
                                            "";
                                        if (url.startsWith("quran://")) {
                                          _handleQuranScheme(url);
                                          return NavigationActionPolicy.CANCEL;
                                        }
                                        return NavigationActionPolicy.ALLOW;
                                      },
                                ),
                              ),
                            if (isDesktopScreen && !_isVerticalMode)
                              MushafDesktopNavButtons(
                                isVisible: isUiVisible && _isWebViewReady,
                                canGoNext:
                                    _currentPage < MushafPageHelper.totalPages,
                                canGoPrev: _currentPage > 1,
                                onNextPage: _nextPage,
                                onPrevPage: _prevPage,
                                primaryColor: themeState.primary,
                                isDark: isDark,
                              ),
                            if (_isVerticalMode && _isWebViewReady)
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
                                  _stopAutoScroll();
                                },
                              ),
                          ],
                        ),
                      ),
                      if (!_isVerticalMode)
                        MushafBottomBar(
                          currentPage: _currentPage,
                          isUiVisible: isUiVisible,
                          onPageChanged: _goToPage,
                          onNextPage: _nextPage,
                          onPrevPage: _prevPage,
                          onJumpPressed: _openJumpModal,
                        ),
                    ],
                  ),
                  if (!_isWebViewReady)
                    Positioned.fill(
                      child: Container(
                        color: _scaffoldPaperColor(isDark),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 36,
                                height: 36,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    themeState.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.loadingMushafPage,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
                                    FluentIcons.full_screen_minimize_24_regular,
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

    try {
      context.read<WordPlayingStateCubit>();
      bodyContent = BlocListener<WordPlayingStateCubit, String?>(
        listener: (context, wordKey) {
          if (wordKey == null && _isWebViewReady) {
            if (!kIsWeb && Platform.isLinux) {
              if (_highlightedWordId != null && mounted) {
                setState(() => _highlightedWordId = null);
              }
            } else {
              _controller?.evaluateJavascript(source: "clearHighlight();");
            }
          }
        },
        child: bodyContent,
      );
    } catch (_) {}

    final autoScrollCubit =
        _autoScrollCubit ?? MushafVerticalAutoScrollDriver.maybeReadCubit(context);
    if (autoScrollCubit != null) {
      bodyContent = BlocListener<AutoScrollCubit, AutoScrollState>(
        bloc: autoScrollCubit,
        listenWhen: (prev, curr) =>
            prev.isPlaying != curr.isPlaying ||
            prev.speed != curr.speed ||
            prev.isActive != curr.isActive,
        listener: (context, autoScrollState) {
          final shouldPlay =
              _isVerticalMode &&
              autoScrollState.isActive &&
              autoScrollState.isPlaying;
          if (!kIsWeb && Platform.isLinux) {
            if (shouldPlay) {
              _autoScrollDriver.startContinuousScroll(
                isMounted: () => mounted && _isVerticalMode,
                cubit: autoScrollCubit,
                itemController: _verticalItemScrollController,
                offsetController: _verticalScrollOffsetController,
                positionsListener: _verticalItemPositionsListener,
                totalPages: _pagesData?.length ?? MushafPageHelper.totalPages,
              );
            } else {
              _autoScrollDriver.stopContinuousScroll(
                itemController: _verticalItemScrollController,
                offsetController: _verticalScrollOffsetController,
              );
            }
          } else if (_isWebViewReady && _controller != null) {
            _controller!.evaluateJavascript(
              source: "setAutoScroll($shouldPlay, ${autoScrollState.speed});",
            );
          }

          if (!autoScrollState.isActive && !_autoScrollDriver.isFabVisible) {
            setState(() => _autoScrollDriver.isFabVisible = true);
          }
        },
        child: bodyContent,
      );
    }

    return bodyContent;
  }
}
