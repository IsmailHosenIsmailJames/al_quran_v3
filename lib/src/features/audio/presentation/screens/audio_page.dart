import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/theme/values/values.dart";
import "package:al_quran_v3/src/core/utils/get_localized_ayah_key.dart";
import "package:al_quran_v3/src/features/audio/data/models/audio_player_position_model.dart";
import "package:al_quran_v3/src/features/audio/data/models/ayahkey_management_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/audio/data/player/playback_resume_store.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_loop_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_sleep_timer_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/widgets/popup_ayah_range_selector.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/ayah_key_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/player_position_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/player_state_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/widgets/reciter_view_widget.dart";
import "package:al_quran_v3/src/features/audio/presentation/widgets/sleep_timer_sheet.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/get_translation_with_word_by_word.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_translation_function.dart";
import "package:al_quran_v3/src/features/quran_script_view/data/processor/script_processor.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/script_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/utils/gen_ayahs_key.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_state.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/widgets/jump_to_ayah/popup_jump_to_ayah.dart";
import "package:al_quran_v3/src/features/surah_info/presentation/widgets/surah_info_header_builder.dart";
import "package:audio_video_progress_bar/audio_video_progress_bar.dart";
import "package:dartx/dartx.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_html/flutter_html.dart";
import "package:gap/gap.dart";
import "package:just_audio/just_audio.dart" hide PlayerState;

class AudioPage extends StatefulWidget {
  const AudioPage({super.key});

  @override
  State<AudioPage> createState() => _AudioPageState();
}

class _AudioPageState extends State<AudioPage> {
  String? _cachedTranslationKey;
  Future<List<TranslationOfAyah>>? _cachedTranslationFuture;

  @override
  void initState() {
    super.initState();
    if (surahNameLocalization.isEmpty || surahMeaningLocalization.isEmpty) {
      loadMetaSurah().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  Future<List<TranslationOfAyah>> _getTranslationFuture(String ayahKey) {
    if (_cachedTranslationKey != ayahKey || _cachedTranslationFuture == null) {
      _cachedTranslationKey = ayahKey;
      _cachedTranslationFuture = QuranTranslationFunction.getTranslation(
        ayahKey,
      );
    }
    return _cachedTranslationFuture!;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final isLandscape = width > 900 || (height < 600 && width > 500);
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (surahNameLocalization.isEmpty || surahMeaningLocalization.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        return BlocBuilder<AyahKeyCubit, AyahKeyManagement>(
          builder: (context, ayahKeyState) {
            final playlistIndex = ayahKeyState.ayahList.indexOf(
              ayahKeyState.current,
            );
            final currentIndex = playlistIndex >= 0 ? playlistIndex : 0;

            return SafeArea(
              left: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: isLandscape
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Left Panel: Reciter, Surah Selector & Controls
                          Expanded(
                            flex: 5,
                            child: SingleChildScrollView(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: height >= 600 ? 24 : 0,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    getReciterViewWidget(
                                      context,
                                      ayahKeyState,
                                      currentIndex,
                                    ),
                                    const Gap(14),
                                    _buildSurahSelectorBar(
                                      context,
                                      ayahKeyState,
                                      themeState,
                                    ),
                                    Gap(height >= 600 ? 32 : 20),
                                    _buildProgressBar(themeState),
                                    Gap(height >= 600 ? 20 : 12),
                                    _buildPlaybackControls(
                                      context,
                                      currentIndex,
                                      ayahKeyState,
                                      themeState,
                                      l10n,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const Gap(16),
                          // Right Panel: Ayah & Translation Card
                          Expanded(
                            flex: 6,
                            child: Column(
                              children: [
                                _buildRangeStatusBanner(
                                  context,
                                  themeState,
                                  isDark,
                                ),
                                _buildSleepTimerBanner(
                                  context,
                                  themeState,
                                  isDark,
                                ),
                                Expanded(
                                  child: _buildAyahCard(
                                    context,
                                    ayahKeyState,
                                    themeState,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          // Reciter Profile
                          getReciterViewWidget(
                            context,
                            ayahKeyState,
                            currentIndex,
                          ),
                          const Gap(10),
                          // Surah Selector
                          _buildSurahSelectorBar(
                            context,
                            ayahKeyState,
                            themeState,
                          ),
                          const Gap(8),
                          // Range & Sleep Status Banners (if active)
                          _buildResumeBanner(context, themeState, isDark),
                          _buildRangeStatusBanner(context, themeState, isDark),
                          _buildSleepTimerBanner(context, themeState, isDark),
                          // Listening Ayah Card
                          Expanded(
                            child: _buildAyahCard(
                              context,
                              ayahKeyState,
                              themeState,
                            ),
                          ),
                          const Gap(16),
                          // Audio Scrubber
                          _buildProgressBar(themeState),
                          const Gap(8),
                          // Audio Controls Cluster
                          _buildPlaybackControls(
                            context,
                            currentIndex,
                            ayahKeyState,
                            themeState,
                            l10n,
                          ),
                          const Gap(8),
                        ],
                      ),
              ),
            );
          },
        );
      },
    );
  }

  /// Modern Surah & Ayah selector bar with back/forward quick navigation
  Widget _buildSurahSelectorBar(
    BuildContext context,
    AyahKeyManagement ayahKeyState,
    ThemeState themeState,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surahNumber = ayahKeyState.current.split(":")[0].toInt();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(roundedRadius + 2),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          // Previous Surah Button
          IconButton(
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            onPressed: surahNumber > 1
                ? () {
                    final prevSurah = surahNumber - 1;
                    final ayahList = getListOfAyahKey(
                      startAyahKey: "$prevSurah:1",
                      endAyahKey: getEndAyahKeyFromSurahNumber(prevSurah),
                    )..removeWhere((e) => e.runtimeType != String);

                    AudioPlayerManager.playMultipleAyahAsPlaylist(
                      startAyahKey: ayahList.first as String,
                      endAyahKey: ayahList.last as String,
                      isInsideQuran: false,
                      reciterInfoModel: context.read<ReciterCubit>().state,
                    );
                  }
                : null,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
          ),

          // Central Surah / Ayah Trigger
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(roundedRadius),
                onTap: () async {
                  final ayahNumber = ayahKeyState.current.split(":")[1].toInt();
                  await popupJumpToAyah(
                    context: context,
                    initAyahKey: "$surahNumber:$ayahNumber",
                    isAudioPlayer: true,
                    onPlaySelected: (ayahKey) {
                      final startSurah = ayahKey.split(":")[0];
                      final startAyahKey = "$startSurah:1";
                      final endAyahKey = getEndAyahKeyFromSurahNumber(
                        int.parse(startSurah),
                      );
                      final toStartIndex = ayahKey.split(":")[1].toInt() - 1;

                      AudioPlayerManager.playMultipleAyahAsPlaylist(
                        startAyahKey: startAyahKey,
                        endAyahKey: endAyahKey,
                        isInsideQuran: false,
                        instantPlay: true,
                        initialIndex: toStartIndex,
                        reciterInfoModel: context.read<ReciterCubit>().state,
                        includePreambleOverride: false,
                      );
                    },
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        FluentIcons.book_open_20_regular,
                        size: 18,
                        color: themeState.primary,
                      ),
                      const Gap(8),
                      Flexible(
                        child: Text(
                          "${getSurahName(context, surahNumber)} • ${getAyahLocalized(context, ayahKeyState.current)}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Gap(4),
                      Icon(
                        Icons.unfold_more_rounded,
                        size: 18,
                        color: theme.hintColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Next Surah Button
          IconButton(
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            onPressed: surahNumber < 114
                ? () {
                    final nextSurah = surahNumber + 1;
                    final ayahList = getListOfAyahKey(
                      startAyahKey: "$nextSurah:1",
                      endAyahKey: getEndAyahKeyFromSurahNumber(nextSurah),
                    )..removeWhere((e) => e.runtimeType != String);

                    AudioPlayerManager.playMultipleAyahAsPlaylist(
                      startAyahKey: ayahList.first as String,
                      endAyahKey: ayahList.last as String,
                      isInsideQuran: false,
                      reciterInfoModel: context.read<ReciterCubit>().state,
                    );
                  }
                : null,
            icon: const Icon(Icons.arrow_forward_ios_rounded),
          ),
        ],
      ),
    );
  }

  Widget _buildResumeBanner(
    BuildContext context,
    ThemeState themeState,
    bool isDark,
  ) {
    return BlocBuilder<PlayerStateCubit, PlayerState>(
      builder: (context, playerState) {
        if (AudioPlayerManager.hasActivePlayer) {
          return const SizedBox.shrink();
        }
        final snapshot = PlaybackResumeStore.load();
        if (snapshot == null ||
            snapshot.mode != AudioPlaybackMode.continuous ||
            ReciterCubit.currentPlaybackMode != AudioPlaybackMode.continuous) {
          return const SizedBox.shrink();
        }
        final pos = Duration(milliseconds: snapshot.positionMs);
        final mins = pos.inMinutes.toString().padLeft(2, "0");
        final secs = (pos.inSeconds % 60).toString().padLeft(2, "0");

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: themeState.primary.withValues(alpha: isDark ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: themeState.primary.withValues(alpha: 0.28),
            ),
          ),
          child: Row(
            children: [
              Icon(
                FluentIcons.history_20_regular,
                size: 18,
                color: themeState.primary,
              ),
              const Gap(8),
              Expanded(
                child: Text(
                  "Resume ${getSurahName(context, snapshot.surahNumber)} • ${snapshot.ayahKey} ($mins:$secs)",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              const Gap(8),
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  backgroundColor: themeState.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => AudioPlayerManager.resumeLastPlayback(),
                child: const Text(
                  "Resume",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Banner indicating active Range & Repetition mode
  Widget _buildRangeStatusBanner(
    BuildContext context,
    ThemeState themeState,
    bool isDark,
  ) {
    return BlocBuilder<AudioLoopCubit, AudioLoopState>(
      builder: (context, loopState) {
        if (!loopState.isRangeActive) return const SizedBox.shrink();

        final cycleText = loopState.repeatTargetCount == -1
            ? "Cycle ${loopState.currentRangeCycle}/∞"
            : "Cycle ${loopState.currentRangeCycle}/${loopState.repeatTargetCount}";
        final repeatText = loopState.repeatEachAyah > 1
            ? " • Ayah ${loopState.currentAyahRepeat}/${loopState.repeatEachAyah}"
            : "";
        final pauseText = loopState.pauseBetweenAyahsSeconds > 0
            ? " • ${loopState.pauseBetweenAyahsSeconds}s pause"
            : "";
        final rangeText = loopState.startAyah == loopState.endAyah
            ? "${loopState.startAyah}"
            : "${loopState.startAyah}–${loopState.endAyah}";

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: themeState.primary.withValues(alpha: isDark ? 0.2 : 0.1),
            borderRadius: BorderRadius.circular(roundedRadius),
            border: Border.all(
              color: themeState.primary.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              Icon(
                FluentIcons.arrow_repeat_all_20_filled,
                color: themeState.primary,
                size: 16,
              ),
              const Gap(8),
              Expanded(
                child: Text(
                  "Memorizing: ${getSurahName(context, loopState.startSurah)} $rangeText • $cycleText$repeatText$pauseText",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: themeState.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                iconSize: 16,
                tooltip: "Adjust Range",
                onPressed: () => popupAyahRangeSelector(context),
                icon: const Icon(Icons.tune_rounded),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                iconSize: 16,
                tooltip: "Stop Range",
                onPressed: () => context.read<AudioLoopCubit>().clearRange(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Banner indicating active Sleep Timer countdown or stop boundary
  Widget _buildSleepTimerBanner(
    BuildContext context,
    ThemeState themeState,
    bool isDark,
  ) {
    return BlocBuilder<AudioSleepTimerCubit, AudioSleepTimerState>(
      builder: (context, sleepState) {
        if (!sleepState.isActive) return const SizedBox.shrink();

        final String label;
        switch (sleepState.mode) {
          case SleepTimerMode.timed:
            label =
                "Sleep Timer: ${formatSleepCountdown(sleepState.remainingSeconds)}";
            break;
          case SleepTimerMode.endOfAyah:
            label = "Sleep Timer: Stops after current Ayah";
            break;
          case SleepTimerMode.endOfSurah:
            label = "Sleep Timer: Stops after current Surah";
            break;
          case SleepTimerMode.off:
            return const SizedBox.shrink();
        }

        return InkWell(
          borderRadius: BorderRadius.circular(roundedRadius),
          onTap: () => showSleepTimerSheet(context),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: themeState.primary.withValues(alpha: isDark ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(roundedRadius),
              border: Border.all(
                color: themeState.primary.withValues(alpha: 0.22),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  FluentIcons.weather_moon_20_filled,
                  color: themeState.primary,
                  size: 15,
                ),
                const Gap(8),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: themeState.primary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  iconSize: 16,
                  tooltip: "Turn Off Timer",
                  onPressed: () =>
                      context.read<AudioSleepTimerCubit>().cancel(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Modern Ayah and Translation Card with smooth styling and typography
  Widget _buildAyahCard(
    BuildContext context,
    AyahKeyManagement ayahKeyState,
    ThemeState themeState,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(roundedRadius + 4),
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : Colors.grey.shade200,
        ),
      ),
      child: FutureBuilder<List<TranslationOfAyah>>(
        future: _getTranslationFuture(ayahKeyState.current),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done &&
              !snapshot.hasData) {
            return Center(
              child: SizedBox(
                height: 32,
                width: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: themeState.primary,
                ),
              ),
            );
          }

          final String translation =
              snapshot.data?.firstOrNull?.translation?["t"]?.toString() ??
              AppLocalizations.of(context).translationNotFound;
          final String formattedTranslation = translation.replaceAll(">", "> ");

          return ShaderMask(
            shaderCallback: (Rect rect) {
              return const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  Colors.white,
                  Colors.transparent,
                ],
                stops: [0.0, 0.93, 1.0],
              ).createShader(rect);
            },
            blendMode: BlendMode.dstIn,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                  // Arabic Script
                  BlocBuilder<QuranViewCubit, QuranViewState>(
                    builder: (context, state) {
                      return ScriptProcessor(
                        scriptInfo: ScriptInfo(
                          surahNumber: ayahKeyState.current
                              .split(":")[0]
                              .toInt(),
                          ayahNumber: ayahKeyState.current
                              .split(":")[1]
                              .toInt(),
                          quranScriptType: state.quranScriptType,
                          textStyle: TextStyle(
                            fontSize: state.fontSize,
                            height: state.lineHeight,
                          ),
                          textAlign: TextAlign.center,
                          skipWordTap: true,
                          showWordHighlights: false,
                        ),
                        themeState: themeState,
                        tajweedColorEnable:
                            state.quranScriptType == QuranScriptType.uthmani
                            ? state.useTajweedOnUthmani
                            : state.useTajweedOnIndopak,
                      );
                    },
                  ),
                  const Gap(14),
                  // Subtle Decorative Divider
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : themeState.primary.withValues(alpha: 0.15),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          FluentIcons.sparkle_16_filled,
                          size: 12,
                          color: themeState.primary.withValues(alpha: 0.5),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : themeState.primary.withValues(alpha: 0.15),
                        ),
                      ),
                    ],
                  ),
                  const Gap(12),
                  // Translation Text
                  BlocBuilder<QuranViewCubit, QuranViewState>(
                    builder: (context, state) {
                      return Html(
                        data: formattedTranslation.capitalize(),
                        style: {
                          "*": Style(
                            fontSize: FontSize(state.translationFontSize),
                            lineHeight: const LineHeight(1.5),
                            margin: Margins.zero,
                            padding: HtmlPaddings.zero,
                            alignment: Alignment.center,
                            textAlign: TextAlign.center,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade800,
                          ),
                        },
                      );
                    },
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

  /// Modern Audio Progress Bar
  Widget _buildProgressBar(ThemeState themeState) {
    return BlocBuilder<PlayerPositionCubit, AudioPlayerPositionModel>(
      builder: (context, state) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        var progress = state.currentDuration ?? Duration.zero;
        var buffered = state.bufferDuration ?? Duration.zero;
        var total = state.totalDuration ?? Duration.zero;

        if (progress < Duration.zero) progress = Duration.zero;
        if (total < Duration.zero) total = Duration.zero;
        if (buffered < Duration.zero) buffered = Duration.zero;
        if (progress > total) progress = total;
        if (buffered > total) buffered = total;

        return ProgressBar(
          progress: progress,
          buffered: buffered,
          total: total,
          thumbCanPaintOutsideBar: false,
          barHeight: 5,
          thumbRadius: 7,
          thumbGlowRadius: 18,
          baseBarColor: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.08),
          bufferedBarColor: isDark
              ? Colors.white.withValues(alpha: 0.2)
              : themeState.primary.withValues(alpha: 0.2),
          progressBarColor: themeState.primary,
          thumbColor: themeState.primary,
          thumbGlowColor: themeState.primary.withValues(alpha: 0.2),
          timeLabelLocation: TimeLabelLocation.sides,
          timeLabelTextStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          onSeek: (duration) {
            AudioPlayerManager.seekToPosition(duration);
          },
        );
      },
    );
  }

  /// Balanced, tactile playback control cluster
  Widget _buildPlaybackControls(
    BuildContext context,
    int currentIndex,
    AyahKeyManagement ayahKeyState,
    ThemeState themeState,
    AppLocalizations l10n,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Loop Mode Quick-Toggle
          BlocBuilder<AudioLoopCubit, AudioLoopState>(
            builder: (context, loopState) {
              IconData loopIcon;
              Color? loopColor;
              String tooltip;

              switch (loopState.loopMode) {
                case LoopMode.off:
                  loopIcon = Icons.repeat_rounded;
                  loopColor = isDark
                      ? Colors.grey.shade600
                      : Colors.grey.shade400;
                  tooltip = "Loop: Off";
                  break;
                case LoopMode.all:
                  loopIcon = Icons.repeat_rounded;
                  loopColor = themeState.primary;
                  tooltip = "Loop: All (Range/Playlist)";
                  break;
                case LoopMode.one:
                  loopIcon = Icons.repeat_one_rounded;
                  loopColor = themeState.primary;
                  tooltip = "Loop: Single Ayah";
                  break;
              }

              return IconButton(
                tooltip: tooltip,
                iconSize: 22,
                visualDensity: VisualDensity.compact,
                icon: Icon(loopIcon, color: loopColor),
                onPressed: () =>
                    context.read<AudioLoopCubit>().toggleQuickLoopMode(),
              );
            },
          ),
          const Gap(4),

          // Previous Ayah
          IconButton(
            tooltip: "Previous Ayah",
            iconSize: 26,
            icon: const Icon(Icons.skip_previous_rounded),
            onPressed: currentIndex > 0
                ? () {
                    if (!AudioPlayerManager.hasActivePlayer) {
                      AudioPlayerManager.playMultipleAyahAsPlaylist(
                        startAyahKey: ayahKeyState.ayahList.first,
                        endAyahKey: ayahKeyState.ayahList.last,
                        isInsideQuran: false,
                        reciterInfoModel: context.read<ReciterCubit>().state,
                        instantPlay: true,
                        initialIndex: currentIndex - 1,
                        preserveRange: context
                            .read<AudioLoopCubit>()
                            .state
                            .isRangeActive,
                      );
                    } else {
                      AudioPlayerManager.seekToPreviousAyah();
                    }
                  }
                : null,
          ),
          const Gap(4),

          // Replay 5s
          BlocBuilder<PlayerStateCubit, PlayerState>(
            builder: (context, _) {
              return IconButton(
                tooltip: "Replay 5s",
                iconSize: 22,
                icon: const Icon(Icons.replay_5_rounded),
                onPressed: !AudioPlayerManager.hasActivePlayer
                    ? null
                    : () => AudioPlayerManager.seekRelative(
                        const Duration(seconds: -5),
                      ),
              );
            },
          ),
          const Gap(8),

          // Hero Play / Pause Button
          BlocBuilder<PlayerStateCubit, PlayerState>(
            builder: (context, state) {
              final isLoading =
                  state.state == ProcessingState.loading ||
                  state.state == ProcessingState.buffering;

              return Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: themeState.primary,
                  boxShadow: [
                    BoxShadow(
                      color: themeState.primary.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () async {
                      if (!AudioPlayerManager.hasActivePlayer) {
                        final loopState = context.read<AudioLoopCubit>().state;
                        if (loopState.isRangeActive) {
                          await AudioPlayerManager.playMultipleAyahAsPlaylist(
                            startAyahKey:
                                "${loopState.startSurah}:${loopState.startAyah}",
                            endAyahKey:
                                "${loopState.endSurah}:${loopState.endAyah}",
                            isInsideQuran: false,
                            initialIndex: 0,
                            instantPlay: true,
                            preserveRange: true,
                            reciterInfoModel: context.read<ReciterCubit>().state,
                          );
                          return;
                        }
                        var ayahKeysToPlay = ayahKeyState.ayahList;
                        var targetIndex = currentIndex;
                        if (ayahKeysToPlay.length <= 1) {
                          final surahNumber =
                              int.tryParse(
                                ayahKeyState.current.split(":")[0],
                              ) ??
                              1;
                          final ayahNum =
                              int.tryParse(
                                ayahKeyState.current.split(":")[1],
                              ) ??
                              1;
                          final startAyahKey = "$surahNumber:1";
                          final endAyahKey = getEndAyahKeyFromSurahNumber(
                            surahNumber,
                          );
                          final temList = getListOfAyahKey(
                            startAyahKey: startAyahKey,
                            endAyahKey: endAyahKey,
                          )..removeWhere((e) => e is! String);
                          ayahKeysToPlay = List<String>.from(temList);
                          targetIndex = (ayahNum - 1).clamp(
                            0,
                            ayahKeysToPlay.length - 1,
                          );
                        }

                        await AudioPlayerManager.playMultipleAyahAsPlaylist(
                          startAyahKey: ayahKeysToPlay.first,
                          endAyahKey: ayahKeysToPlay.last,
                          isInsideQuran: false,
                          initialIndex: targetIndex,
                          instantPlay: true,
                          preserveRange: loopState.isRangeActive,
                          reciterInfoModel: context.read<ReciterCubit>().state,
                        );
                        return;
                      }

                      await AudioPlayerManager.togglePlayPause();
                    },
                    child: Center(
                      child: isLoading
                          ? const SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Icon(
                              state.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 38,
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
          const Gap(8),

          // Forward 5s
          BlocBuilder<PlayerStateCubit, PlayerState>(
            builder: (context, _) {
              return IconButton(
                tooltip: "Forward 5s",
                iconSize: 22,
                icon: const Icon(Icons.forward_5_rounded),
                onPressed: !AudioPlayerManager.hasActivePlayer
                    ? null
                    : () => AudioPlayerManager.seekRelative(
                        const Duration(seconds: 5),
                      ),
              );
            },
          ),
          const Gap(4),

          // Next Ayah
          IconButton(
            tooltip: "Next Ayah",
            iconSize: 26,
            icon: const Icon(Icons.skip_next_rounded),
            onPressed: currentIndex < (ayahKeyState.ayahList.length - 1)
                ? () {
                    if (!AudioPlayerManager.hasActivePlayer) {
                      AudioPlayerManager.playMultipleAyahAsPlaylist(
                        startAyahKey: ayahKeyState.ayahList.first,
                        endAyahKey: ayahKeyState.ayahList.last,
                        isInsideQuran: false,
                        reciterInfoModel: context.read<ReciterCubit>().state,
                        instantPlay: true,
                        initialIndex: currentIndex + 1,
                        preserveRange: context
                            .read<AudioLoopCubit>()
                            .state
                            .isRangeActive,
                      );
                    } else {
                      AudioPlayerManager.seekToNextAyah();
                    }
                  }
                : null,
          ),
          const Gap(4),

          // Sleep Timer
          BlocBuilder<AudioSleepTimerCubit, AudioSleepTimerState>(
            builder: (context, sleepState) {
              return IconButton(
                tooltip: sleepState.mode == SleepTimerMode.timed
                    ? "Sleep in ${formatSleepCountdown(sleepState.remainingSeconds)}"
                    : "Sleep Timer",
                iconSize: 21,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  sleepState.isActive
                      ? FluentIcons.weather_moon_20_filled
                      : FluentIcons.weather_moon_20_regular,
                  color: sleepState.isActive
                      ? themeState.primary
                      : (isDark ? Colors.grey.shade600 : Colors.grey.shade400),
                ),
                onPressed: () => showSleepTimerSheet(context),
              );
            },
          ),
        ],
      ),
    );
  }
}
