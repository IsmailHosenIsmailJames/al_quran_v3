import "dart:developer";
import "dart:math" as math;

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/theme/values/values.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:al_quran_v3/src/core/widgets/get_surah_index_widget.dart";
import "package:al_quran_v3/src/features/audio/data/models/ayahkey_management_model.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_download_manager.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_storage_helper.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_download_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/ayah_key_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/widgets/reciter_view_widget.dart";
import "package:al_quran_v3/src/features/audio/presentation/widgets/surah_export_sheet.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:al_quran_v3/src/features/surah_list/domain/utils/filter_surah.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";
import "package:material_ui/material_ui.dart";
import "package:scrollable_positioned_list/scrollable_positioned_list.dart";

class AudioDownloadScreen extends StatefulWidget {
  final SurahInfoModel? initDownloadSurah;
  final ReciterInfoModel? reciterInfoModel;

  const AudioDownloadScreen({
    super.key,
    this.initDownloadSurah,
    this.reciterInfoModel,
  });

  @override
  State<AudioDownloadScreen> createState() => _AudioDownloadScreenState();
}

class _AudioDownloadScreenState extends State<AudioDownloadScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Map<int, int> _downloadedCounts = {};
  final Map<int, int> _downloadedBytes = {};
  AudioPlaybackMode _effectiveDownloadMode = ReciterCubit.currentPlaybackMode;
  String? _loadedReciterKey;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final reciterCubit = context.read<ReciterCubit>();
      final audioDownloadCubit = context.read<AudioDownloadCubit>();
      final activeReciter = widget.reciterInfoModel ?? reciterCubit.state;
      if (widget.reciterInfoModel != null &&
          widget.reciterInfoModel!.normalizedLink !=
              reciterCubit.state.normalizedLink) {
        await reciterCubit.changeReciter(widget.reciterInfoModel!);
      }
      await audioDownloadCubit.syncFromBackground();
      if (!mounted) return;
      await _refreshAllCounts(activeReciter);
      if (!mounted) return;

      final initSurah = widget.initDownloadSurah;
      if (initSurah != null) {
        final downloadedCount = _downloadedCounts[initSurah.id] ?? 0;
        if (!AudioStorageHelper.isSurahComplete(
          surah: initSurah,
          downloadedFiles: downloadedCount,
          reciter: activeReciter,
          mode: _effectiveDownloadMode,
        )) {
          await _onDownloadButtonPressed(
            context,
            AppLocalizations.of(context),
            initSurah,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshAllCounts(ReciterInfoModel reciter) async {
    final surahs = getFilteredSurah(context, "");
    final effectiveMode = await AudioDownloadManager.resolveEffectiveDownloadMode(
      reciter,
    );
    if (!mounted) return;
    _loadedReciterKey = "${reciter.name}|${reciter.style}|${effectiveMode.name}";
    final Map<int, int> updatedCounts = {};
    final Map<int, int> updatedBytes = {};
    final statsList = await Future.wait(
      surahs.map(
        (s) => AudioPlayerManager.getSurahStorageStats(
          reciter,
          s,
          mode: effectiveMode,
        ),
      ),
    );
    for (int i = 0; i < surahs.length; i++) {
      updatedCounts[surahs[i].id] = statsList[i].downloadedFiles;
      updatedBytes[surahs[i].id] = statsList[i].totalBytes;
    }
    if (mounted) {
      setState(() {
        _effectiveDownloadMode = effectiveMode;
        _downloadedCounts
          ..clear()
          ..addAll(updatedCounts);
        _downloadedBytes
          ..clear()
          ..addAll(updatedBytes);
      });
    }
  }

  Future<void> _refreshSingleSurahCount(
    ReciterInfoModel reciter,
    SurahInfoModel surah,
  ) async {
    final stats = await AudioPlayerManager.getSurahStorageStats(
      reciter,
      surah,
      mode: _effectiveDownloadMode,
    );
    if (mounted) {
      setState(() {
        _downloadedCounts[surah.id] = stats.downloadedFiles;
        _downloadedBytes[surah.id] = stats.totalBytes;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeState = context.watch<ThemeCubit>().state;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final allSurahs = getFilteredSurah(context, "");
    final filteredSurahs = getFilteredSurah(
      context,
      _searchController.text.trim(),
    );

    return MultiBlocListener(
      listeners: [
        BlocListener<ReciterCubit, ReciterInfoModel>(
          listenWhen: (prev, curr) =>
              "${prev.name}|${prev.style}" != "${curr.name}|${curr.style}",
          listener: (context, reciter) {
            final key =
                "${reciter.name}|${reciter.style}|${_effectiveDownloadMode.name}";
            if (key != _loadedReciterKey) {
              _refreshAllCounts(reciter);
            }
          },
        ),
        BlocListener<AudioDownloadCubit, AudioDownloadState>(
          listener: (context, downloadState) {
            final activeReciter = context.read<ReciterCubit>().state;
            final activeKey = AudioPlayerManager.reciterStorageKey(
              activeReciter,
              mode: _effectiveDownloadMode,
            );
            final ayahFallbackKey = AudioPlayerManager.reciterStorageKey(
              activeReciter,
              mode: AudioPlaybackMode.ayahByAyah,
            );
            if (downloadState.reciterKey == ayahFallbackKey &&
                _effectiveDownloadMode != AudioPlaybackMode.ayahByAyah) {
              setState(() {
                _effectiveDownloadMode = AudioPlaybackMode.ayahByAyah;
              });
            }
            if (downloadState.reciterKey.isEmpty ||
                downloadState.reciterKey == activeKey ||
                downloadState.reciterKey == ayahFallbackKey) {
              if (downloadState.lastCompletedSurahId > 0) {
                final doneSurah = allSurahs.cast<SurahInfoModel?>().firstWhere(
                  (s) => s?.id == downloadState.lastCompletedSurahId,
                  orElse: () => null,
                );
                if (doneSurah != null) {
                  _refreshSingleSurahCount(activeReciter, doneSurah);
                }
              }
              if (!downloadState.isDownloading && !downloadState.isBulkDownloading) {
                _refreshAllCounts(activeReciter);
              }
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.audioDownload,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: ScrollablePositionedList.builder(
          initialScrollIndex: _initialScrollIndex(filteredSurahs),
          initialAlignment: widget.initDownloadSurah != null ? 0.12 : 0.0,
          padding: const EdgeInsets.only(
            top: 12,
            bottom: 40,
            left: 14,
            right: 14,
          ),
          itemCount: filteredSurahs.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _buildHeaderSection(
                context: context,
                allSurahs: allSurahs,
                l10n: l10n,
                themeState: themeState,
                isDark: isDark,
              );
            }
            return _buildSurahCard(
              context,
              filteredSurahs[index - 1],
              l10n,
              themeState,
              isDark,
            );
          },
        ),
      ),
    );
  }

  int _initialScrollIndex(List<SurahInfoModel> filteredSurahs) {
    final initSurah = widget.initDownloadSurah;
    if (initSurah == null) return 0;
    final idx = filteredSurahs.indexWhere((s) => s.id == initSurah.id);
    return idx >= 0 ? idx + 1 : 0;
  }

  Widget _buildHeaderSection({
    required BuildContext context,
    required List<SurahInfoModel> allSurahs,
    required AppLocalizations l10n,
    required ThemeState themeState,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlocBuilder<AyahKeyCubit, AyahKeyManagement>(
          builder: (context, ayahKeyState) {
            final playlistIdx = ayahKeyState.ayahList.indexOf(
              ayahKeyState.current,
            );
            final currentIndex = playlistIdx >= 0 ? playlistIdx : 0;
            return getReciterViewWidget(
              context,
              ayahKeyState,
              currentIndex,
              showDownloadIconButton: false,
              showSettingsIconButton: false,
              showRangeButton: false,
            );
          },
        ),
        const Gap(12),
        _buildSummaryCard(
          context: context,
          allSurahs: allSurahs,
          l10n: l10n,
          themeState: themeState,
          isDark: isDark,
        ),
        _buildActiveDownloadBanner(
          context: context,
          l10n: l10n,
          themeState: themeState,
          isDark: isDark,
        ),
        const Gap(12),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: l10n.searchForASurah,
            hintStyle: TextStyle(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
            ),
            prefixIcon: Icon(
              FluentIcons.search_20_regular,
              size: 20,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  )
                : null,
            filled: true,
            fillColor: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.grey.shade100,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(roundedRadius),
              borderSide: BorderSide(
                color: isDark ? Colors.transparent : Colors.grey.shade300,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(roundedRadius),
              borderSide: BorderSide(
                color: isDark ? Colors.transparent : Colors.grey.shade300,
              ),
            ),
          ),
        ),
        const Gap(14),
      ],
    );
  }

  Widget _buildSummaryCard({
    required BuildContext context,
    required List<SurahInfoModel> allSurahs,
    required AppLocalizations l10n,
    required ThemeState themeState,
    required bool isDark,
  }) {
    final activeReciter = context.read<ReciterCubit>().state;
    int completedSurahs = 0;
    int totalDownloadedFiles = 0;
    for (final surah in allSurahs) {
      final count = _downloadedCounts[surah.id] ?? 0;
      totalDownloadedFiles += count;
      if (AudioStorageHelper.isSurahComplete(
        surah: surah,
        downloadedFiles: count,
        reciter: activeReciter,
        mode: _effectiveDownloadMode,
      )) {
        completedSurahs++;
      }
    }
    final int totalBytes = _downloadedBytes.values.fold(0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(roundedRadius),
        color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white,
        border: Border.all(
          color: themeState.primary.withValues(alpha: isDark ? 0.25 : 0.16),
        ),
      ),
      child: BlocBuilder<AudioDownloadCubit, AudioDownloadState>(
        builder: (context, downloadState) {
          final isBulk =
              downloadState.isBulkDownloading ||
              AudioPlayerManager.isBulkDownloading;
          final completedBulkCount = downloadState.isBulkDownloading
              ? downloadState.bulkCompletedSurahs
              : AudioPlayerManager.bulkCompletedSurahs;
          final totalBulkCount = downloadState.bulkTotalSurahs > 0
              ? downloadState.bulkTotalSurahs
              : AudioPlayerManager.bulkTotalSurahs;
          final bool canDownloadAll =
              completedSurahs < allSurahs.length &&
              !downloadState.isDownloading &&
              !isBulk;
          final bool canDeleteAll =
              (totalBytes > 0 || totalDownloadedFiles > 0) &&
              !downloadState.isDownloading &&
              !isBulk;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Downloaded Surahs",
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          "${localizedNumber(context, completedSurahs)} / ${localizedNumber(context, allSurahs.length)}",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : Colors.grey.shade900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "Used Storage",
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          AudioPlayerManager.formatAudioStorageBytes(
                            totalBytes,
                          ),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: themeState.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Gap(12),
              Row(
                children: [
                  Expanded(
                    child: isBulk
                        ? FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFDC2626),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                            ),
                            onPressed: AudioPlayerManager.cancelDownload,
                            icon: const Icon(Icons.cancel_outlined, size: 18),
                            label: Text(
                              "${l10n.cancel} ($completedBulkCount/$totalBulkCount)",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          )
                        : FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: themeState.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                            ),
                            onPressed: canDownloadAll
                                ? () => _onDownloadAllPressed(
                                    context,
                                    l10n,
                                    allSurahs,
                                  )
                                : null,
                            icon: const Icon(
                              FluentIcons.arrow_download_20_regular,
                              size: 18,
                            ),
                            label: const Text(
                              "Download All",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                        side: BorderSide(
                          color: const Color(
                            0xFFDC2626,
                          ).withValues(alpha: canDeleteAll ? 0.55 : 0.2),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                      ),
                      onPressed: canDeleteAll
                          ? () => _confirmDeleteAll(context, l10n)
                          : null,
                      icon: const Icon(FluentIcons.delete_20_regular, size: 18),
                      label: const Text(
                        "Delete All",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSurahCard(
    BuildContext context,
    SurahInfoModel surah,
    AppLocalizations l10n,
    ThemeState themeState,
    bool isDark,
  ) {
    final activeReciter = context.read<ReciterCubit>().state;
    final bool isContinuousMode =
        _effectiveDownloadMode == AudioPlaybackMode.continuous &&
        activeReciter.supportsContinuous;
    final downloadedCount = _downloadedCounts[surah.id] ?? 0;
    final downloadedSurahBytes = _downloadedBytes[surah.id] ?? 0;
    final isAllDownloaded = AudioStorageHelper.isSurahComplete(
      surah: surah,
      downloadedFiles: downloadedCount,
      reciter: activeReciter,
      mode: _effectiveDownloadMode,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(roundedRadius),
        color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.06),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            getIndexNumberWidget(
              context,
              surah.id,
              textColor: isDark ? Colors.white : Colors.black87,
              height: 38,
              width: 38,
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          getSurahName(context, surah.id),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Gap(8),
                      Text(
                        "surah${surah.id.toString().padLeft(3, '0')}",
                        style: TextStyle(
                          fontFamily: "surah-name-v1",
                          fontSize: 22,
                          color: isDark ? Colors.white : Colors.grey.shade900,
                        ),
                      ),
                    ],
                  ),
                  const Gap(2),
                  BlocBuilder<AudioDownloadCubit, AudioDownloadState>(
                    buildWhen: (prev, curr) {
                      final activeKey = AudioPlayerManager.reciterStorageKey(
                        context.read<ReciterCubit>().state,
                        mode: _effectiveDownloadMode,
                      );
                      final prevActive =
                          prev.isDownloading &&
                          (prev.reciterKey.isEmpty ||
                              prev.reciterKey == activeKey);
                      final currActive =
                          curr.isDownloading &&
                          (curr.reciterKey.isEmpty ||
                              curr.reciterKey == activeKey);
                      return prevActive != currActive ||
                          prev.surahNumber != curr.surahNumber ||
                          (currActive &&
                              prev.downloadedAyahs != curr.downloadedAyahs);
                    },
                    builder: (context, downloadState) {
                      final audioDownloadCubit = context
                          .read<AudioDownloadCubit>();
                      return ValueListenableBuilder<Map<int, int>>(
                        valueListenable:
                            audioDownloadCubit.activeSurahDoneAyahsNotifier,
                        builder: (context, doneAyahsMap, _) {
                          final activeKey = AudioPlayerManager.reciterStorageKey(
                            context.read<ReciterCubit>().state,
                            mode: _effectiveDownloadMode,
                          );
                          final matchesReciter =
                              downloadState.reciterKey.isEmpty ||
                              downloadState.reciterKey == activeKey;
                          final int? parallelDone = doneAyahsMap[surah.id];
                          final isDownloadingThis =
                              downloadState.isDownloading &&
                              matchesReciter &&
                              (parallelDone != null ||
                                  downloadState.surahNumber == surah.id);
                          final int liveDone =
                              parallelDone ??
                              (downloadState.surahNumber == surah.id
                                  ? downloadState.downloadedAyahs
                                  : 0);
                          final int displayCount = isDownloadingThis
                              ? math.max(downloadedCount, liveDone)
                              : downloadedCount;
                          final subtitleText = isContinuousMode
                              ? (isAllDownloaded
                                    ? "${getSurahMeaning(context, surah.id)} • ${AudioPlayerManager.formatAudioStorageBytes(downloadedSurahBytes)}"
                                    : "${getSurahMeaning(context, surah.id)} • ${l10n.ayahsCount(localizedNumber(context, surah.versesCount))}")
                              : "${getSurahMeaning(context, surah.id)} • ${localizedNumber(context, displayCount)}/${l10n.ayahsCount(localizedNumber(context, surah.versesCount))}";
                          return Row(
                            children: [
                              if (isAllDownloaded) ...[
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 13.5,
                                  color: themeState.primary,
                                ),
                                const Gap(4),
                              ],
                              Expanded(
                                child: Text(
                                  subtitleText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isAllDownloaded
                                        ? themeState.primary
                                        : (isDark
                                              ? Colors.grey.shade400
                                              : Colors.grey.shade600),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            const Gap(10),
            BlocBuilder<AudioDownloadCubit, AudioDownloadState>(
              builder: (context, downloadState) {
                final audioDownloadCubit = context.read<AudioDownloadCubit>();
                return ValueListenableBuilder<Map<int, double>>(
                  valueListenable: audioDownloadCubit.activeSurahProgressNotifier,
                  builder: (context, parallelMap, _) {
                    final activeReciterKey =
                        AudioPlayerManager.reciterStorageKey(
                          context.read<ReciterCubit>().state,
                          mode: _effectiveDownloadMode,
                        );
                    final matchesReciter =
                        downloadState.reciterKey.isEmpty ||
                        downloadState.reciterKey == activeReciterKey;
                    final double? parallelFrac = parallelMap[surah.id];
                    final isDownloadingThis =
                        downloadState.isDownloading &&
                        matchesReciter &&
                        (parallelFrac != null ||
                            downloadState.surahNumber == surah.id);
                    final double ringValue =
                        parallelFrac ?? downloadState.progress;

                    if (isAllDownloaded) {
                      final activeReciter = context.read<ReciterCubit>().state;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.filledTonal(
                            key: Key("surah_export_btn_${surah.id}"),
                            visualDensity: VisualDensity.compact,
                            tooltip: "Share or Save Audio",
                            style: IconButton.styleFrom(
                              backgroundColor: themeState.primary.withValues(
                                alpha: 0.15,
                              ),
                              foregroundColor: themeState.primary,
                            ),
                            onPressed: () => showSurahAudioExportSheet(
                              context: context,
                              surah: surah,
                              reciter: activeReciter,
                              preferredMode: _effectiveDownloadMode,
                            ),
                            icon: const Icon(
                              FluentIcons.share_android_20_regular,
                              size: 18,
                            ),
                          ),
                          const Gap(4),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: l10n.delete,
                            onPressed: () =>
                                _confirmDeleteSurah(context, surah, l10n),
                            icon: const Icon(
                              FluentIcons.delete_20_regular,
                              color: Color(0xFFDC2626),
                              size: 20,
                            ),
                          ),
                        ],
                      );
                    }

                    if (isDownloadingThis) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              value: ringValue > 0 ? ringValue : null,
                              color: themeState.primary,
                              backgroundColor: themeState.primary.withValues(
                                alpha: 0.2,
                              ),
                            ),
                          ),
                          const Gap(4),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: l10n.cancel,
                            onPressed: AudioPlayerManager.cancelDownload,
                            icon: const Icon(
                              Icons.cancel_outlined,
                              color: Color(0xFFDC2626),
                              size: 20,
                            ),
                          ),
                        ],
                      );
                    }

                    return IconButton.filledTonal(
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.download,
                      style: IconButton.styleFrom(
                        backgroundColor: themeState.primary.withValues(
                          alpha: 0.15,
                        ),
                        foregroundColor: themeState.primary,
                      ),
                      onPressed: () async {
                        await _onDownloadButtonPressed(context, l10n, surah);
                      },
                      icon: const Icon(
                        FluentIcons.arrow_download_20_regular,
                        size: 20,
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onDownloadAllPressed(
    BuildContext context,
    AppLocalizations l10n,
    List<SurahInfoModel> allSurahs,
  ) async {
    final audioDownloadCubit = context.read<AudioDownloadCubit>();
    if (audioDownloadCubit.state.isDownloading ||
        AudioPlayerManager.isBulkDownloading) {
      Fluttertoast.showToast(msg: l10n.waitForCurrentDownloadToFinish);
      return;
    }

    final reciter = context.read<ReciterCubit>().state;
    final resolvedMode = await AudioDownloadManager.resolveEffectiveDownloadMode(
      reciter,
      probeSurahId: allSurahs.isEmpty ? 1 : allSurahs.first.id,
    );
    if (mounted && resolvedMode != _effectiveDownloadMode) {
      setState(() {
        _effectiveDownloadMode = resolvedMode;
      });
    }
    final result = await AudioPlayerManager.downloadAllSurahs(
      surahs: allSurahs,
      reciterInfoModel: reciter,
      audioDownloadCubit: audioDownloadCubit,
      modeOverride: resolvedMode,
      onSurahFinished: (surahId, count, bytes) {
        if (mounted) {
          setState(() {
            _downloadedCounts[surahId] = count;
            _downloadedBytes[surahId] = bytes;
          });
        }
      },
    );

    if (!mounted) return;
    await _refreshAllCounts(reciter);
    if (!mounted) return;

    if (result.failed > 0 && !result.cancelled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AudioPlayerManager.lastDownloadError ?? l10n.downloadFailed,
          ),
        ),
      );
    }
  }

  Future<void> _confirmDeleteAll(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final reciter = context.read<ReciterCubit>().state;
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(l10n.areYouSure),
          content: Text(
            "Delete all downloaded audio files for ${reciter.name}?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
              ),
              onPressed: () async {
                await AudioPlayerManager.deleteReciterDownloads(
                  reciter,
                  mode: _effectiveDownloadMode,
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                await _refreshAllCounts(reciter);
              },
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDeleteSurah(
    BuildContext context,
    SurahInfoModel surah,
    AppLocalizations l10n,
  ) async {
    final reciter = context.read<ReciterCubit>().state;
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(l10n.areYouSure),
          content: Text(
            "Delete downloaded audio files for ${getSurahName(context, surah.id)}?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
              ),
              onPressed: () async {
                await AudioStorageHelper.deleteSurahDownloads(
                  reciter,
                  surah,
                  mode: _effectiveDownloadMode,
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                await _refreshSingleSurahCount(reciter, surah);
              },
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
  }

  Future<void> _onDownloadButtonPressed(
    BuildContext context,
    AppLocalizations l10n,
    SurahInfoModel surah,
  ) async {
    final audioDownloadCubit = context.read<AudioDownloadCubit>();
    if (audioDownloadCubit.state.isDownloading) {
      Fluttertoast.showToast(msg: l10n.waitForCurrentDownloadToFinish);
      return;
    }

    final reciter = context.read<ReciterCubit>().state;
    final resolvedMode = await AudioDownloadManager.resolveEffectiveDownloadMode(
      reciter,
      probeSurahId: surah.id,
    );
    if (mounted && resolvedMode != _effectiveDownloadMode) {
      setState(() {
        _effectiveDownloadMode = resolvedMode;
      });
    }
    log("Downloading Audio Files for Surah ${surah.id}", name: "Audio");

    final success = await AudioPlayerManager.downloadSurah(
      surahInfoModel: surah,
      reciterInfoModel: reciter,
      audioDownloadCubit: audioDownloadCubit,
      modeOverride: resolvedMode,
    );

    if (!success &&
        !AudioPlayerManager.lastDownloadCancelled &&
        context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AudioPlayerManager.lastDownloadError ?? l10n.downloadFailed,
            ),
          ),
        );
    }

    if (mounted) {
      await _refreshSingleSurahCount(reciter, surah);
    }
  }

  Widget _buildActiveDownloadBanner({
    required BuildContext context,
    required AppLocalizations l10n,
    required ThemeState themeState,
    required bool isDark,
  }) {
    return BlocBuilder<AudioDownloadCubit, AudioDownloadState>(
      builder: (context, state) {
        if (!state.isDownloading) {
          return const SizedBox.shrink();
        }
        final pct = (state.progress * 100).clamp(0, 100).round();
        final surahLabel = state.surahName.isNotEmpty
            ? state.surahName
            : "Surah ${state.surahNumber}";
        final activeParallelCount = context
            .read<AudioDownloadCubit>()
            .activeSurahProgress
            .length;
        final title = state.isBulkDownloading
            ? "Downloading (${state.bulkCompletedSurahs}/${state.bulkTotalSurahs}) • $surahLabel"
            : "Downloading $surahLabel";
        final subtitle = state.totalAyahs > 0
            ? "${state.reciterName} • ${state.downloadedAyahs}/${state.totalAyahs} ($pct%)"
            : (state.isBulkDownloading && activeParallelCount > 1
                  ? "${state.reciterName} • $activeParallelCount parallel ($pct%)"
                  : "${state.reciterName} ($pct%)");

        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(roundedRadius),
              color: themeState.primary.withValues(alpha: isDark ? 0.14 : 0.08),
              border: Border.all(
                color: themeState.primary.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    value: state.progress > 0 ? state.progress : null,
                    color: themeState.primary,
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.grey.shade900,
                        ),
                      ),
                      const Gap(2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark
                              ? Colors.grey.shade300
                              : Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.cancel,
                  onPressed: AudioPlayerManager.cancelDownload,
                  icon: const Icon(
                    Icons.cancel_outlined,
                    color: Color(0xFFDC2626),
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
