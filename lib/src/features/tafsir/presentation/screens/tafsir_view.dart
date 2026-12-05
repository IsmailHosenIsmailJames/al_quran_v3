import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meta/meta_data_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/models/resources_model.dart";
import "package:al_quran_v3/src/features/quran_resources/presentation/screens/quran_resources_screen.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_state.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_tafsir_function.dart";
import "package:flutter/services.dart";
import "package:dartx/dartx.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_html/flutter_html.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";
import "package:share_plus/share_plus.dart";

class TafsirView extends StatefulWidget {
  final String ayahKey;
  const TafsirView({super.key, required this.ayahKey});

  @override
  State<TafsirView> createState() => _TafsirViewState();
}

class _TafsirViewState extends State<TafsirView>
    with SingleTickerProviderStateMixin {
  late SurahInfoModel surahInfoModel;
  late AppLocalizations appLocalizations;

  late List<ResourcesModel> tafsirBookList;
  final FocusNode _focusNode = FocusNode(debugLabel: "TafsirViewFocus");
  final Map<int, ScrollController> _scrollControllers = {};

  ScrollController _scrollControllerForTab(int index) {
    return _scrollControllers.putIfAbsent(index, ScrollController.new);
  }

  @override
  void initState() {
    surahInfoModel = SurahInfoModel.fromMap(
      metaDataSurah[widget.ayahKey.split(":").first]!,
    );
    tafsirBookList = QuranTafsirFunction.getDownloadedTafsirBooks();
    _tabController = TabController(length: tafsirBookList.length, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _tabController.dispose();
    for (final controller in _scrollControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _scrollActiveTabBy(double delta, {Duration? duration}) {
    if (tafsirBookList.isEmpty) return;
    final controller = _scrollControllers[_tabController.index];
    if (controller == null || !controller.hasClients) return;
    final target = (controller.offset + delta).clamp(
      0.0,
      controller.position.maxScrollExtent,
    );
    controller.animateTo(
      target,
      duration: duration ?? const Duration(milliseconds: 120),
      curve: Curves.easeOut,
    );
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final bool hasModifier =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isAltPressed;
    if (key == LogicalKeyboardKey.arrowDown) {
      _scrollActiveTabBy(120.0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _scrollActiveTabBy(-120.0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageDown) {
      _scrollActiveTabBy(
        MediaQuery.sizeOf(context).height * 0.8,
        duration: const Duration(milliseconds: 180),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageUp) {
      _scrollActiveTabBy(
        -MediaQuery.sizeOf(context).height * 0.8,
        duration: const Duration(milliseconds: 180),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space && !hasModifier) {
      final step = MediaQuery.sizeOf(context).height * 0.8;
      _scrollActiveTabBy(
        HardwareKeyboard.instance.isShiftPressed ? -step : step,
        duration: const Duration(milliseconds: 180),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home && !hasModifier) {
      final controller = _scrollControllers[_tabController.index];
      if (controller != null && controller.hasClients) {
        controller.animateTo(
          0.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end && !hasModifier) {
      final controller = _scrollControllers[_tabController.index];
      if (controller != null && controller.hasClients) {
        controller.animateTo(
          controller.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  late TabController _tabController;

  @override
  Widget build(BuildContext context) {
    appLocalizations = AppLocalizations.of(context);
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(
          appLocalizations.tafsirAppBarTitle(
            getSurahName(context, surahInfoModel.id),
            getSurahNameArabic(surahInfoModel.id),
            widget.ayahKey,
          ),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        actions: [
          IconButton(
            style: IconButton.styleFrom(
              backgroundColor: context.read<ThemeCubit>().state.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const QuranResourcesScreen(initTab: 1),
                ),
              );
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TafsirView(ayahKey: widget.ayahKey),
                ),
              );
            },
            icon: const Icon(Icons.add),
          ),
          PopupMenuButton(
            itemBuilder: (context) {
              return [
                PopupMenuItem(
                  onTap: () async {
                    final currentBook = tafsirBookList[_tabController.index];
                    final tafsirData =
                        await QuranTafsirFunction.getTafsirForBook(
                          currentBook,
                          widget.ayahKey,
                        );
                    String? text = tafsirData?.tafsir["text"] as String?;
                    text = text?.replaceAll('"', "").trim();
                    if (text != null && text.isNotEmpty) {
                      await Clipboard.setData(ClipboardData(text: text));
                      await Fluttertoast.showToast(msg: appLocalizations.copy);
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(Icons.copy),
                      const Gap(5),
                      Text(appLocalizations.copy),
                    ],
                  ),
                ),
                PopupMenuItem(
                  onTap: () async {
                    final currentBook = tafsirBookList[_tabController.index];
                    final tafsirData =
                        await QuranTafsirFunction.getTafsirForBook(
                          currentBook,
                          widget.ayahKey,
                        );
                    String? text = tafsirData?.tafsir["text"] as String?;
                    text = text?.replaceAll('"', "").trim();
                    if (text != null && text.isNotEmpty) {
                      await SharePlus.instance.share(
                        ShareParams(
                          text:
                              "$text\n\n(${currentBook.name})\n\nShared via Al Quran App",
                        ),
                      );
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(Icons.share),
                      const Gap(5),
                      Text(appLocalizations.share),
                    ],
                  ),
                ),
                PopupMenuItem(
                  onTap: () async {
                    final currentBook = tafsirBookList[_tabController.index];
                    bool? confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text(appLocalizations.delete),
                          content: Text(
                            "Are you sure you want to delete ${currentBook.name}?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(appLocalizations.cancel),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(
                                appLocalizations.delete,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        );
                      },
                    );

                    if (confirm == true) {
                      await QuranTafsirFunction.removeFromListAlreadyDownloaded(
                        currentBook,
                      );
                      tafsirBookList =
                          QuranTafsirFunction.getDownloadedTafsirBooks();
                      if (tafsirBookList.isEmpty) {
                        if (mounted) Navigator.pop(this.context);
                      } else {
                        setState(() {
                          _tabController = TabController(
                            length: tafsirBookList.length,
                            vsync: this,
                          );
                        });
                      }
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(Icons.delete, color: Colors.red),
                      const Gap(5),
                      Text(
                        appLocalizations.delete,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
        bottom: tafsirBookList.isNotEmpty
            ? TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                controller: _tabController,
                tabs: List<Tab>.generate(tafsirBookList.length, (index) {
                  return Tab(child: Text(tafsirBookList[index].name));
                }),
              )
            : null,
      ),
      body: tafsirBookList.isNotEmpty
          ? TabBarView(
              controller: _tabController,
              children: List<Widget>.generate(tafsirBookList.length, (index) {
                return tafsirWidget(tafsirBookList[index], index);
              }),
            )
          : Center(child: Text(appLocalizations.selectTafsirBook)),
      ),
    );
  }

  FutureBuilder<TafsirOfAyah?> tafsirWidget(
    ResourcesModel tafsirModel,
    int tabIndex,
  ) {
    return FutureBuilder(
      future: QuranTafsirFunction.getTafsirForBook(tafsirModel, widget.ayahKey),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Center(
            child: CircularProgressIndicator(
              backgroundColor: context.read<ThemeCubit>().state.primaryShade100,
            ),
          );
        }

        bool isLinkedToAnother = false;
        Map? data = snapshot.data?.tafsir;
        String anotherAyahLinkKey = "";
        String tafsirDataString = "";

        final String? text = data?["text"] as String?;

        final parts = text?.split(":");
        if (parts?.length == 2 &&
            int.tryParse(parts?[0] ?? "") != null &&
            int.tryParse(parts?[1] ?? "") != null) {
          anotherAyahLinkKey = text!;
        }

        tafsirDataString = text?.replaceAll('"', "") ?? "";
        if (tafsirDataString.split(":").first.isInt == true &&
            tafsirDataString.split(":").last.isInt == true) {
          isLinkedToAnother = true;
          anotherAyahLinkKey = tafsirDataString;
        } else {
          tafsirDataString = tafsirDataString;
        }

        return tafsirDataString.isEmpty
            ? Center(
                child: Text(
                  appLocalizations.tafsirNotAvailable(widget.ayahKey),
                ),
              )
            : isLinkedToAnother
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(
                    child: Text(
                      appLocalizations.tafsirFoundAt(anotherAyahLinkKey),
                    ),
                  ),
                  const Gap(20),
                  Center(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return TafsirView(ayahKey: anotherAyahLinkKey);
                            },
                          ),
                          (route) {
                            return true;
                          },
                        );
                      },
                      child: Text(
                        appLocalizations.tafsirJumpTo(anotherAyahLinkKey),
                      ),
                    ),
                  ),
                ],
              )
            : SingleChildScrollView(
                controller: _scrollControllerForTab(tabIndex),
                padding: const EdgeInsets.only(
                  top: 12,
                  left: 12,
                  right: 12,
                  bottom: 50,
                ),
                child: BlocBuilder<QuranViewCubit, QuranViewState>(
                  builder: (context, state) {
                    return Html(
                      data: tafsirDataString,
                      style: {
                        "*": Style(
                          padding: HtmlPaddings.zero,
                          margin: Margins.zero,
                          fontSize: FontSize(state.translationFontSize),
                        ),
                      },
                    );
                  },
                ),
              );
      },
    );
  }
}
