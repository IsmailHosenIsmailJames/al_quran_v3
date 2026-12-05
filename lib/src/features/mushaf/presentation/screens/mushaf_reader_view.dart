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
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/mushaf_download_view.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_app_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_bottom_bar.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_delete_dialog.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_jump_bottom_sheet.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_script_function.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/script_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/tajweed_text_preser.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/word_playing_state_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/screens/quran_script_view.dart";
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
import "package:wakelock_plus/wakelock_plus.dart";

Future<({List<dynamic> pages, String surahNamesJson, List<int> openingSurahs})>
_decodeMushafResources(String pagesRaw, String namesRaw) async {
  return Isolate.run(() {
    final pages = jsonDecode(pagesRaw) as List<dynamic>;
    final openingSurahs = MushafPageHelper.computePageOpeningSurahNumbers(pages);
    return (
      pages: pages,
      surahNamesJson: namesRaw,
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
  List<int>? _openingSurahs;

  String _themeMode = "auto";
  Timer? _historyDebounceTimer;
  Brightness? _lastBrightness;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, MushafPageHelper.totalPages);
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
        _currentPage = safePage;
        _renderCurrentPageInWebView();
      }
    }
  }

  @override
  void dispose() {
    _historyDebounceTimer?.cancel();
    super.dispose();
  }

  Future<void> _prepareMushafResources() async {
    await MushafLocalDataSource().syncBundledIndexHtml(widget.baseDirPath);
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
        _openingSurahs = decoded.openingSurahs;
        _tryInjectInitialPage();
      }
    } catch (e) {
      log("Error loading Mushaf resources: $e", name: "MushafReaderView");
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

    _controller!.evaluateJavascript(
      source:
          "setTheme(${jsonEncode(resolvedTheme)});"
          "initializePageData($pageJson, $namesLiteral, $_currentPage, $openingSurah);",
    );

    if (mounted) {
      setState(() {
        _isWebViewReady = true;
      });
    }
  }

  void _renderCurrentPageInWebView() {
    if (!_isWebViewReady || _controller == null || _pagesData == null) return;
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

  void _goToPage(int page) {
    if (page < 1 || page > MushafPageHelper.totalPages) return;
    setState(() {
      _currentPage = page;
    });
    _renderCurrentPageInWebView();
    widget.onPageChanged?.call(page);
    _scheduleHistorySave(page);
  }

  void _nextPage() => _goToPage(_currentPage + 1);
  void _prevPage() => _goToPage(_currentPage - 1);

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
        builder: (_) =>
            IndopakMushafScreen(initialPage: targetPage, autoDownload: true),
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

    if (kIsWeb || Platform.isLinux) {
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
                      label: Text(
                        "${l10n.mushaf} (${l10n.quranScriptIndopak} • 13-Line)",
                      ),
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

        return CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.arrowLeft): _nextPage,
            const SingleActivator(LogicalKeyboardKey.arrowRight): _prevPage,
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
                      ),
                      Expanded(
                        child: !_isHtmlSynced
                            ? const SizedBox.shrink()
                            : Listener(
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
                      ),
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
            _controller?.evaluateJavascript(source: "clearHighlight();");
          }
        },
        child: bodyContent,
      );
    } catch (_) {}

    return bodyContent;
  }
}
