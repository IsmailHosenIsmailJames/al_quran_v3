import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/resources/quran_resources/quran_ayah_count.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/theme/values/values.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_loop_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";

Future<void> popupAyahRangeSelector(
  BuildContext context, {
  int? initialSurah,
  int? initialStartAyah,
  int? initialEndAyah,
  bool isInsideQuran = false,
}) async {
  final height = MediaQuery.of(context).size.height;
  final width = MediaQuery.of(context).size.width;
  final isLargeScreen = width >= 600;

  if (isLargeScreen) {
    await showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 40,
            vertical: 24,
          ),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 520,
              maxHeight: height * 0.85,
            ),
            child: AyahRangeSelectorSheet(
              initialSurah: initialSurah,
              initialStartAyah: initialStartAyah,
              initialEndAyah: initialEndAyah,
              isInsideQuran: isInsideQuran,
            ),
          ),
        );
      },
    );
  } else {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AyahRangeSelectorSheet(
          initialSurah: initialSurah,
          initialStartAyah: initialStartAyah,
          initialEndAyah: initialEndAyah,
          isInsideQuran: isInsideQuran,
        );
      },
    );
  }
}

class AyahRangeSelectorSheet extends StatefulWidget {
  final int? initialSurah;
  final int? initialStartAyah;
  final int? initialEndAyah;
  final bool isInsideQuran;

  const AyahRangeSelectorSheet({
    super.key,
    this.initialSurah,
    this.initialStartAyah,
    this.initialEndAyah,
    this.isInsideQuran = false,
  });

  @override
  State<AyahRangeSelectorSheet> createState() => _AyahRangeSelectorSheetState();
}

class _AyahRangeSelectorSheetState extends State<AyahRangeSelectorSheet> {
  late int _selectedSurah;
  late int _startAyah;
  late int _endAyah;
  int _repeatCount = -1; // -1 for infinite (infinity)
  int _repeatEachAyah = 1;
  int _pauseBetweenSeconds = 0;

  static const List<int> _repeatPresets = [-1, 1, 3, 5, 10, 20];
  static const List<int> _eachAyahPresets = [1, 2, 3, 5, 10];
  static const List<int> _pausePresets = [0, 2, 5, 10];

  @override
  void initState() {
    super.initState();
    final loopState = context.read<AudioLoopCubit>().state;
    final bool preserveActiveRange =
        loopState.isRangeActive && widget.initialEndAyah == null;

    _selectedSurah = preserveActiveRange
        ? loopState.startSurah
        : (widget.initialSurah ?? 1);
    final totalVerses = quranAyahCount[_selectedSurah - 1];

    _startAyah = preserveActiveRange
        ? loopState.startAyah
        : (widget.initialStartAyah ?? 1);
    _endAyah = preserveActiveRange
        ? loopState.endAyah
        : (widget.initialEndAyah ?? (_startAyah + 9).clamp(1, totalVerses));

    _repeatCount = loopState.isRangeActive ? loopState.repeatTargetCount : -1;
    _repeatEachAyah = loopState.isRangeActive ? loopState.repeatEachAyah : 1;
    _pauseBetweenSeconds = loopState.isRangeActive
        ? loopState.pauseBetweenAyahsSeconds
        : 0;

    // Safety checks
    if (_startAyah < 1) _startAyah = 1;
    if (_startAyah > totalVerses) _startAyah = totalVerses;
    if (_endAyah < _startAyah) _endAyah = _startAyah;
    if (_endAyah > totalVerses) _endAyah = totalVerses;
  }

  int get _currentSurahVerses => quranAyahCount[_selectedSurah - 1];

  void _onSurahChanged(int newSurah) {
    setState(() {
      _selectedSurah = newSurah;
      final maxV = _currentSurahVerses;
      _startAyah = 1;
      _endAyah = (10).clamp(1, maxV);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeState = context.watch<ThemeCubit>().state;
    final isDark = theme.brightness == Brightness.dark;
    final totalVerses = _currentSurahVerses;
    final selectedCount = (_endAyah - _startAyah) + 1;
    final maxHeight = MediaQuery.of(context).size.height * 0.88;
    final isRangeActive = context.watch<AudioLoopCubit>().state.isRangeActive;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pinned Header
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.grey.shade700
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const Gap(12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: themeState.primary.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            FluentIcons.arrow_repeat_all_24_filled,
                            color: themeState.primary,
                            size: 20,
                          ),
                        ),
                        const Gap(10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Ayah Range & Memorization",
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "Loop a specific range of verses for Hifz practice",
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.hintColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200,
              ),

              // Scrollable Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Verse Range Card
                      _buildSectionCard(
                        icon: FluentIcons.book_open_20_regular,
                        title: "Verse Range",
                        themeState: themeState,
                        isDark: isDark,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Surah Dropdown Selector
                            Text(
                              "Select Surah",
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Gap(6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  roundedRadius,
                                ),
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.05)
                                    : Colors.grey.shade50,
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.grey.shade300,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: _selectedSurah,
                                  isExpanded: true,
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                  ),
                                  items: List.generate(114, (index) {
                                    final surahNum = index + 1;
                                    return DropdownMenuItem<int>(
                                      value: surahNum,
                                      child: Text(
                                        "$surahNum. ${getSurahName(context, surahNum)} (${quranAyahCount[index]} ayahs)",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }),
                                  onChanged: (val) {
                                    if (val != null) _onSurahChanged(val);
                                  },
                                ),
                              ),
                            ),

                            const Gap(14),

                            // Range Summary Banner
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  roundedRadius,
                                ),
                                color: themeState.primary.withValues(
                                  alpha: isDark ? 0.16 : 0.08,
                                ),
                                border: Border.all(
                                  color: themeState.primary.withValues(
                                    alpha: 0.25,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    FluentIcons.book_letter_24_regular,
                                    color: themeState.primary,
                                    size: 20,
                                  ),
                                  const Gap(10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _startAyah == _endAyah
                                              ? "${getSurahName(context, _selectedSurah)}: Ayah $_startAyah"
                                              : "${getSurahName(context, _selectedSurah)}: Ayah $_startAyah – $_endAyah",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13.5,
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                        ),
                                        Text(
                                          selectedCount == 1
                                              ? "1 verse selected out of $totalVerses"
                                              : "$selectedCount verses selected out of $totalVerses",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: themeState.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Gap(14),

                            // Start & End Steppers
                            Row(
                              children: [
                                Expanded(
                                  child: _buildAyahStepper(
                                    title: "From Ayah",
                                    value: _startAyah,
                                    min: 1,
                                    max: _endAyah,
                                    onChanged: (val) =>
                                        setState(() => _startAyah = val),
                                    themeState: themeState,
                                    isDark: isDark,
                                  ),
                                ),
                                const Gap(12),
                                Expanded(
                                  child: _buildAyahStepper(
                                    title: "To Ayah",
                                    value: _endAyah,
                                    min: _startAyah,
                                    max: totalVerses,
                                    onChanged: (val) =>
                                        setState(() => _endAyah = val),
                                    themeState: themeState,
                                    isDark: isDark,
                                  ),
                                ),
                              ],
                            ),

                            // Range Slider
                            if (totalVerses > 1) ...[
                              const Gap(6),
                              SliderTheme(
                                data: SliderThemeData(
                                  activeTrackColor: themeState.primary,
                                  inactiveTrackColor: themeState.primary
                                      .withValues(alpha: isDark ? 0.2 : 0.15),
                                  thumbColor: themeState.primary,
                                  trackHeight: 3.5,
                                  rangeThumbShape:
                                      const RoundRangeSliderThumbShape(
                                        enabledThumbRadius: 8,
                                      ),
                                ),
                                child: RangeSlider(
                                  values: RangeValues(
                                    _startAyah.toDouble(),
                                    _endAyah.toDouble(),
                                  ),
                                  min: 1.0,
                                  max: totalVerses.toDouble(),
                                  divisions: totalVerses > 1
                                      ? totalVerses - 1
                                      : 1,
                                  labels: RangeLabels(
                                    "Ayah $_startAyah",
                                    "Ayah $_endAyah",
                                  ),
                                  onChanged: (RangeValues values) {
                                    setState(() {
                                      _startAyah = values.start.round();
                                      _endAyah = values.end.round();
                                    });
                                  },
                                ),
                              ),
                            ] else
                              const Gap(10),

                            // Quick Presets
                            Text(
                              "Quick Presets",
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Gap(6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                if (widget.initialStartAyah != null &&
                                    _selectedSurah ==
                                        (widget.initialSurah ??
                                            _selectedSurah))
                                  _buildStyledChoiceChip(
                                    label: "This Ayah",
                                    isSelected:
                                        _startAyah == widget.initialStartAyah &&
                                        _endAyah == widget.initialStartAyah,
                                    themeState: themeState,
                                    isDark: isDark,
                                    onSelected: () {
                                      final target = widget.initialStartAyah!
                                          .clamp(1, totalVerses);
                                      setState(() {
                                        _startAyah = target;
                                        _endAyah = target;
                                      });
                                    },
                                  ),
                                _buildStyledChoiceChip(
                                  label: "Full Surah",
                                  isSelected:
                                      _startAyah == 1 &&
                                      _endAyah == totalVerses,
                                  themeState: themeState,
                                  isDark: isDark,
                                  onSelected: () {
                                    setState(() {
                                      _startAyah = 1;
                                      _endAyah = totalVerses;
                                    });
                                  },
                                ),
                                for (final count in [5, 10, 20])
                                  if (totalVerses > count)
                                    _buildStyledChoiceChip(
                                      label: "First $count",
                                      isSelected:
                                          _startAyah == 1 && _endAyah == count,
                                      themeState: themeState,
                                      isDark: isDark,
                                      onSelected: () {
                                        setState(() {
                                          _startAyah = 1;
                                          _endAyah = count;
                                        });
                                      },
                                    ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const Gap(14),

                      // 2. Repetition & Pacing Card
                      _buildSectionCard(
                        icon: FluentIcons.arrow_repeat_all_20_regular,
                        title: "Repetition & Pacing",
                        themeState: themeState,
                        isDark: isDark,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Repeat Range
                            Text(
                              "Repeat Range",
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Gap(2),
                            Text(
                              "How many times to loop the selected range",
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                            const Gap(8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: _repeatPresets.map((count) {
                                final isSelected = _repeatCount == count;
                                final label = count == -1
                                    ? "Continuous (∞)"
                                    : "${count}x";

                                return _buildStyledChoiceChip(
                                  label: label,
                                  isSelected: isSelected,
                                  themeState: themeState,
                                  isDark: isDark,
                                  onSelected: () =>
                                      setState(() => _repeatCount = count),
                                );
                              }).toList(),
                            ),

                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Divider(
                                height: 1,
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.06)
                                    : Colors.grey.shade200,
                              ),
                            ),

                            // Repeat Each Ayah
                            Text(
                              "Repeat Each Ayah",
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Gap(2),
                            Text(
                              "Repeat each verse before moving on",
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                            const Gap(8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: _eachAyahPresets.map((count) {
                                return _buildStyledChoiceChip(
                                  label: "${count}x",
                                  isSelected: _repeatEachAyah == count,
                                  themeState: themeState,
                                  isDark: isDark,
                                  onSelected: () =>
                                      setState(() => _repeatEachAyah = count),
                                );
                              }).toList(),
                            ),

                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Divider(
                                height: 1,
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.06)
                                    : Colors.grey.shade200,
                              ),
                            ),

                            // Inter-Ayah Pause
                            Text(
                              "Pause Between Ayahs",
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Gap(2),
                            Text(
                              "Silence gap after each verse to recite along",
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                            const Gap(8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: _pausePresets.map((sec) {
                                return _buildStyledChoiceChip(
                                  label: sec == 0 ? "None" : "${sec}s",
                                  isSelected: _pauseBetweenSeconds == sec,
                                  themeState: themeState,
                                  isDark: isDark,
                                  onSelected: () => setState(
                                    () => _pauseBetweenSeconds = sec,
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Pinned Bottom Action Bar with Live Hifz Summary
              Container(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.grey.shade200,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          FluentIcons.sparkle_16_regular,
                          size: 13,
                          color: themeState.primary,
                        ),
                        const Gap(6),
                        Flexible(
                          child: Text(
                            _buildHifzSummaryText(selectedCount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(10),
                    Row(
                      children: [
                        if (isRangeActive)
                          Expanded(
                            flex: 2,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.redAccent,
                                side: const BorderSide(color: Colors.redAccent),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    roundedRadius,
                                  ),
                                ),
                              ),
                              onPressed: () async {
                                await context
                                    .read<AudioLoopCubit>()
                                    .clearRange();
                                if (context.mounted) Navigator.pop(context);
                              },
                              child: const Text("Stop Range"),
                            ),
                          ),
                        if (isRangeActive) const Gap(10),

                        Expanded(
                          flex: 3,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: themeState.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  roundedRadius,
                                ),
                              ),
                            ),
                            onPressed: () async {
                              final audioLoopCubit = context
                                  .read<AudioLoopCubit>();
                              final reciter = context.read<ReciterCubit>().state;
                              await audioLoopCubit.setRange(
                                startSurah: _selectedSurah,
                                startAyah: _startAyah,
                                endSurah: _selectedSurah,
                                endAyah: _endAyah,
                                repeatTargetCount: _repeatCount,
                                repeatEachAyah: _repeatEachAyah,
                                pauseBetweenAyahsSeconds: _pauseBetweenSeconds,
                              );

                              final startKey = "$_selectedSurah:$_startAyah";
                              final endKey = "$_selectedSurah:$_endAyah";

                              if (context.mounted) Navigator.pop(context);

                              await AudioPlayerManager.playMultipleAyahAsPlaylist(
                                startAyahKey: startKey,
                                endAyahKey: endKey,
                                isInsideQuran: widget.isInsideQuran,
                                instantPlay: true,
                                preserveRange: true,
                                reciterInfoModel: reciter,
                              );
                            },
                            icon: const Icon(Icons.play_arrow_rounded, size: 22),
                            label: Text(
                              _repeatCount == -1
                                  ? "Loop Range (∞)"
                                  : "Play Range (${_repeatCount}x)",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildHifzSummaryText(int selectedCount) {
    final verseLabel = selectedCount == 1
        ? "1 verse"
        : "$selectedCount verses";
    final parts = <String>[verseLabel];
    if (_repeatEachAyah > 1) {
      parts.add("Each ${_repeatEachAyah}x");
    }
    if (_pauseBetweenSeconds > 0) {
      parts.add("${_pauseBetweenSeconds}s pause");
    }
    parts.add(_repeatCount == -1 ? "Loop ∞" : "Loop ${_repeatCount}x");
    return parts.join(" • ");
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required ThemeState themeState,
    required bool isDark,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: themeState.primary.withValues(
                    alpha: isDark ? 0.2 : 0.1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: themeState.primary),
              ),
              const Gap(8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Gap(12),
          child,
        ],
      ),
    );
  }

  Widget _buildStyledChoiceChip({
    required String label,
    required bool isSelected,
    required ThemeState themeState,
    required bool isDark,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: themeState.primary,
      checkmarkColor: Colors.white,
      showCheckmark: true,
      backgroundColor: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.white,
      side: BorderSide(
        color: isSelected
            ? Colors.transparent
            : (isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.grey.shade300),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        color: isSelected
            ? Colors.white
            : isDark
            ? Colors.grey.shade300
            : Colors.grey.shade800,
      ),
      onSelected: (selected) {
        if (selected) onSelected();
      },
    );
  }

  Widget _buildAyahStepper({
    required String title,
    required int value,
    required int min,
    required int max,
    required Function(int val) onChanged,
    required ThemeState themeState,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(roundedRadius),
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.grey.shade100,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          const Gap(4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStepperIconButton(
                icon: Icons.remove_rounded,
                onPressed: value > min ? () => onChanged(value - 1) : null,
                isDark: isDark,
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      "$value",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              _buildStepperIconButton(
                icon: Icons.add_rounded,
                onPressed: value < max ? () => onChanged(value + 1) : null,
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildStepperIconButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required bool isDark,
  }) {
    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.grey.shade200.withValues(alpha: 0.7),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 18,
            color: onPressed == null
                ? (isDark ? Colors.grey.shade700 : Colors.grey.shade400)
                : (isDark ? Colors.grey.shade200 : Colors.grey.shade800),
          ),
        ),
      ),
    );
  }
}
