import "dart:io";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/theme/values/values.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/audio/presentation/helpers/audio_functions.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_state.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";

class AudioSettings extends StatefulWidget {
  final bool needAppBar;
  final bool scrollable;
  const AudioSettings({
    super.key,
    this.needAppBar = false,
    this.scrollable = true,
  });

  @override
  State<AudioSettings> createState() => _AudioSettingsState();
}

class _AudioSettingsState extends State<AudioSettings> {
  Future<Map<String, List<Map<String, dynamic>>>>? _cacheFuture;
  Future<int>? _cacheSizeFuture;
  bool _cacheInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_cacheInitialized) {
      _cacheInitialized = true;
      _reloadCacheFutures();
    }
  }

  void _reloadCacheFutures() {
    final l10n = AppLocalizations.of(context);
    _cacheFuture = getCategorizedCacheFilesWithSize(context, l10n);
    _cacheSizeFuture = justAudioCache();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final content = _buildMainUI(context, l10n);

    if (widget.needAppBar) {
      return Scaffold(
        backgroundColor: isDark
            ? const Color(0xFF121212)
            : const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            l10n.audioSettings,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 800;
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 24 : 16,
                  vertical: 14,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: isWide ? 960 : 650),
                    child: content,
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    return widget.scrollable
        ? LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 800;
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 24 : 16,
                  vertical: 14,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: isWide ? 960 : 650),
                    child: content,
                  ),
                ),
              );
            },
          )
        : content;
  }

  Widget _buildMainUI(BuildContext context, AppLocalizations l10n) {
    final themeState = context.watch<ThemeCubit>().state;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final speedCard = _buildSectionCard(
      context,
      isDark: isDark,
      title: l10n.playbackSpeed,
      icon: FluentIcons.play_circle_20_regular,
      child: const PlayBackSpeedWidget(),
    );

    final streamCard = _buildSectionCard(
      context,
      isDark: isDark,
      title: l10n.streamingAndNetwork,
      icon: FluentIcons.cellular_data_1_20_regular,
      child: BlocBuilder<QuranViewCubit, QuranViewState>(
        builder: (context, quranViewState) {
          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.useAudioStream,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                    ),
                    const Gap(4),
                    Text(
                      l10n.useAudioStreamDesc,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(12),
              Switch.adaptive(
                value: quranViewState.useAudioStream,
                activeThumbColor: Colors.white,
                activeTrackColor: themeState.primary,
                onChanged: (value) {
                  context.read<QuranViewCubit>().setViewOptions(
                    useAudioStream: value,
                  );
                  if (value) {
                    Fluttertoast.showToast(msg: l10n.useAudioStreamDesc);
                  } else {
                    Fluttertoast.showToast(msg: l10n.notUseAudioStreamDesc);
                  }
                  AudioPlayerManager.stopPlayback(hideUi: true);
                },
              ),
            ],
          );
        },
      ),
    );

    final cacheCard = _buildSectionCard(
      context,
      isDark: isDark,
      title: l10n.audioCached,
      icon: FluentIcons.storage_20_regular,
      child: _buildCacheSection(context, l10n, themeState, isDark),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 800;

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(children: [speedCard, const Gap(16), streamCard]),
              ),
              const Gap(16),
              Expanded(flex: 6, child: cacheCard),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            speedCard,
            const Gap(16),
            streamCard,
            const Gap(16),
            cacheCard,
          ],
        );
      },
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required bool isDark,
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    final themeState = context.watch<ThemeCubit>().state;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.grey.shade200,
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: themeState.primary.withValues(
                    alpha: isDark ? 0.2 : 0.1,
                  ),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 17, color: themeState.primary),
              ),
              const Gap(10),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Gap(12),
          Divider(
            height: 1,
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.grey.shade200,
          ),
          const Gap(12),
          Material(color: Colors.transparent, child: child),
        ],
      ),
    );
  }

  Widget _buildCacheSection(
    BuildContext context,
    AppLocalizations l10n,
    ThemeState themeState,
    bool isDark,
  ) {
    return FutureBuilder<Map<String, List<Map<String, dynamic>>>>(
      future: _cacheFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: themeState.primary,
                ),
              ),
            ),
          );
        }

        final data = snapshot.data ?? {};
        final keys = data.keys.toList();

        return Column(
          children: [
            // Overall Cache Status & Clear All
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(roundedRadius - 2),
                color: isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.grey.shade100,
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.grey.shade300,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.cacheSize,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Gap(2),
                        FutureBuilder<int>(
                          future: _cacheSizeFuture,
                          builder: (context, sizeSnapshot) {
                            final bytes = sizeSnapshot.data ?? 0;
                            return Text(
                              formatBytes(bytes),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: themeState.primary,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    onPressed: keys.isEmpty
                        ? null
                        : () => _confirmClearAllCache(context, data, l10n),
                    icon: const Icon(FluentIcons.delete_16_regular, size: 15),
                    label: Text(
                      l10n.clean,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (keys.isNotEmpty) ...[
              const Gap(10),
              for (int i = 0; i < keys.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : Colors.grey.shade200,
                  ),
                Builder(
                  builder: (context) {
                    final timeKey = keys[i];
                    final fileList = data[timeKey] ?? [];
                    var categorySize = 0;
                    for (final f in fileList) {
                      categorySize += (f["size"] ?? 0) as int;
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              timeKey,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            formatBytes(categorySize, 2),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                          const Gap(12),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            iconSize: 18,
                            tooltip: l10n.clean,
                            onPressed: () async {
                              await AudioPlayerManager.stopPlayback(hideUi: true);
                              for (final element in fileList) {
                                final path = element["path"] as String;
                                await _deleteCacheEntryWithSidecars(path);
                              }
                              if (mounted) {
                                setState(() {
                                  _reloadCacheFutures();
                                });
                              }
                            },
                            icon: const Icon(
                              FluentIcons.delete_16_regular,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  l10n.cacheNotFound,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _confirmClearAllCache(
    BuildContext context,
    Map<String, List<Map<String, dynamic>>> data,
    AppLocalizations l10n,
  ) async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(l10n.areYouSure),
          content: const Text(
            "This will delete all temporarily cached audio files to free up space.",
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
                await AudioPlayerManager.stopPlayback(hideUi: true);
                for (final key in data.keys) {
                  final list = data[key] ?? [];
                  for (final el in list) {
                    await _deleteCacheEntryWithSidecars(el["path"] as String);
                  }
                }
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (mounted) {
                  setState(() {
                    _reloadCacheFutures();
                  });
                }
              },
              child: Text(l10n.clean),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteCacheEntryWithSidecars(String filePath) async {
    for (final candidate in [filePath, "$filePath.mime", "$filePath.part"]) {
      final f = File(candidate);
      try {
        if (await f.exists()) {
          await f.delete();
        }
      } catch (_) {}
    }
  }
}

class PlayBackSpeedWidget extends StatelessWidget {
  const PlayBackSpeedWidget({super.key});

  static const List<double> _speedPresets = [0.75, 1.0, 1.25, 1.5, 1.75, 2.0];

  String _formatPresetSpeed(double speed) {
    final int decimals = speed % 1 == 0
        ? 0
        : (speed * 10 % 1 == 0 ? 1 : 2);
    return "${speed.toStringAsFixed(decimals)}x";
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeState = context.watch<ThemeCubit>().state;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<QuranViewCubit, QuranViewState>(
      builder: (context, quranViewState) {
        final currentSpeed = quranViewState.playbackSpeed;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.playbackSpeedDesc,
                    style: TextStyle(
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Gap(8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: themeState.primary.withValues(
                      alpha: isDark ? 0.2 : 0.1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "${currentSpeed.toStringAsFixed(2)}x",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: themeState.primary,
                    ),
                  ),
                ),
              ],
            ),
            const Gap(12),

            // Speed Preset Chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _speedPresets.map((speed) {
                final isSelected = (currentSpeed - speed).abs() < 0.04;
                return ChoiceChip(
                  label: Text(_formatPresetSpeed(speed)),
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : isDark
                        ? Colors.grey.shade300
                        : Colors.grey.shade800,
                  ),
                  onSelected: (selected) async {
                    if (selected) {
                      context.read<QuranViewCubit>().setViewOptions(
                        playbackSpeed: speed,
                      );
                      await AudioPlayerManager.setSpeed(speed);
                    }
                  },
                );
              }).toList(),
            ),

            const Gap(14),

            // Fine-tuning Slider
            Row(
              children: [
                IconButton.filledTonal(
                  onPressed: currentSpeed > 0.5
                      ? () async {
                          final value = double.parse(
                            (currentSpeed - 0.05)
                                .clamp(0.5, 2.0)
                                .toStringAsFixed(2),
                          );
                          context.read<QuranViewCubit>().setViewOptions(
                            playbackSpeed: value,
                          );
                          await AudioPlayerManager.setSpeed(value);
                        }
                      : null,
                  style: IconButton.styleFrom(
                    backgroundColor: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.grey.shade100,
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(FluentIcons.subtract_16_regular, size: 16),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: themeState.primary,
                      thumbColor: themeState.primary,
                      inactiveTrackColor: themeState.primary.withValues(
                        alpha: isDark ? 0.2 : 0.15,
                      ),
                      trackHeight: 3,
                    ),
                    child: Slider(
                      value: currentSpeed.clamp(0.5, 2.0),
                      min: 0.5,
                      max: 2.0,
                      divisions: 30,
                      onChanged: (value) {
                        final parsed = double.parse(value.toStringAsFixed(2));
                        context.read<QuranViewCubit>().setViewOptions(
                          playbackSpeed: parsed,
                        );
                      },
                      onChangeEnd: (value) async {
                        final parsed = double.parse(value.toStringAsFixed(2));
                        await AudioPlayerManager.setSpeed(parsed);
                      },
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: currentSpeed < 2.0
                      ? () async {
                          final value = double.parse(
                            (currentSpeed + 0.05)
                                .clamp(0.5, 2.0)
                                .toStringAsFixed(2),
                          );
                          context.read<QuranViewCubit>().setViewOptions(
                            playbackSpeed: value,
                          );
                          await AudioPlayerManager.setSpeed(value);
                        }
                      : null,
                  style: IconButton.styleFrom(
                    backgroundColor: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.grey.shade100,
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(FluentIcons.add_16_regular, size: 16),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

Future<Map<String, List<Map<String, dynamic>>>>
getCategorizedCacheFilesWithSize(
  BuildContext context,
  AppLocalizations l10n,
) async {
  final Map<String, List<Map<String, dynamic>>> categorizedFiles = {};
  final cacheDir = await getJustAudioCacheDirectory();

  if (!await cacheDir.exists()) return categorizedFiles;

  final now = DateTime.now();

  await for (final entity in cacheDir.list(followLinks: false)) {
    if (entity is! File) continue;
    // Group main cached audio tracks (sidecar .mime/.part are cleaned together)
    if (entity.path.endsWith(".mime") || entity.path.endsWith(".part")) {
      continue;
    }
    try {
      final stat = await entity.stat();
      final differenceInDays = now.difference(stat.modified).inDays;
      final fileInfo = {"path": entity.path, "size": stat.size};
      final timeKey = getTheTimeKey(context, l10n, differenceInDays);
      final tem = categorizedFiles[timeKey] ?? [];
      tem.add(fileInfo);
      categorizedFiles[timeKey] = tem;
    } catch (_) {}
  }

  return categorizedFiles;
}

String getTheTimeKey(
  BuildContext context,
  AppLocalizations l10n,
  int distanceInDay,
) {
  if (distanceInDay > 365) return l10n.oneYearAgo;
  if (distanceInDay > 182) return l10n.monthsAgo(localizedNumber(context, 6));
  if (distanceInDay > 91) return l10n.monthsAgo(localizedNumber(context, 3));
  if (distanceInDay > 60) return l10n.monthsAgo(localizedNumber(context, 2));
  if (distanceInDay > 30) return l10n.monthsAgo(localizedNumber(context, 1));
  if (distanceInDay > 21) return l10n.weeksAgo(localizedNumber(context, 3));
  if (distanceInDay > 14) return l10n.weeksAgo(localizedNumber(context, 2));
  if (distanceInDay > 7) return l10n.weeksAgo(localizedNumber(context, 1));
  if (distanceInDay > 1) {
    return l10n.daysAgo(localizedNumber(context, distanceInDay));
  }
  return l10n.today;
}
