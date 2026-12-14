import "dart:io";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/audio/background_audio_helper.dart";
import "package:al_quran_v3/src/core/audio/quran_audio_handler.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/theme/values/values.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_storage_helper.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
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

class _AudioSettingsState extends State<AudioSettings>
    with WidgetsBindingObserver {
  Future<Map<String, List<Map<String, dynamic>>>>? _cacheFuture;
  Future<int>? _cacheSizeFuture;
  Future<({int fileCount, int totalBytes})>? _legacyDownloadsFuture;
  bool _cacheInitialized = false;
  NotificationQuickControlMode _quickControlMode =
      BackgroundAudioHelper.getQuickControlMode();
  DevicePowerInfo? _devicePowerInfo;
  bool _notifGranted = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadBackgroundStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadBackgroundStatus();
    }
  }

  Future<void> _loadBackgroundStatus() async {
    final powerInfo = await BackgroundAudioHelper.getDevicePowerInfo();
    final notif = await BackgroundAudioHelper.hasNotificationPermission();
    if (!mounted) return;
    setState(() {
      _devicePowerInfo = powerInfo;
      _notifGranted = notif;
      _quickControlMode = BackgroundAudioHelper.getQuickControlMode();
    });
  }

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
    _legacyDownloadsFuture = AudioStorageHelper.getLegacyAyahDownloadsStats();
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

    final playbackModeCard = _buildSectionCard(
      context,
      isDark: isDark,
      title: "Recitation Engine",
      icon: FluentIcons.music_note_2_20_regular,
      child: _buildPlaybackModeSection(context, themeState, isDark),
    );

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

    final notificationControlsCard = QuranAudioHandler.isSupportedPlatform
        ? _buildSectionCard(
            context,
            isDark: isDark,
            title: "Notification Panel Controls",
            icon: FluentIcons.control_button_24_regular,
            child: _buildNotificationControlsSection(themeState, isDark),
          )
        : null;

    final backgroundReliabilityCard = BackgroundAudioHelper.isAndroid
        ? _buildSectionCard(
            context,
            isDark: isDark,
            title: "Background & Vivo Playback Fix",
            icon: FluentIcons.battery_charge_24_regular,
            child: _buildBackgroundReliabilitySection(themeState, isDark),
          )
        : null;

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
                child: Column(
                  children: [
                    playbackModeCard,
                    const Gap(16),
                    speedCard,
                    const Gap(16),
                    streamCard,
                    if (notificationControlsCard != null) ...[
                      const Gap(16),
                      notificationControlsCard,
                    ],
                    if (backgroundReliabilityCard != null) ...[
                      const Gap(16),
                      backgroundReliabilityCard,
                    ],
                  ],
                ),
              ),
              const Gap(16),
              Expanded(flex: 6, child: cacheCard),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            playbackModeCard,
            const Gap(16),
            speedCard,
            const Gap(16),
            streamCard,
            if (notificationControlsCard != null) ...[
              const Gap(16),
              notificationControlsCard,
            ],
            if (backgroundReliabilityCard != null) ...[
              const Gap(16),
              backgroundReliabilityCard,
            ],
            const Gap(16),
            cacheCard,
          ],
        );
      },
    );
  }

  Widget _buildNotificationControlsSection(
    ThemeState themeState,
    bool isDark,
  ) {
    final options =
        <({NotificationQuickControlMode mode, String label, IconData icon})>[
      (
        mode: NotificationQuickControlMode.seek5s,
        label: "Rewind / Forward 5s",
        icon: Icons.replay_5,
      ),
      (
        mode: NotificationQuickControlMode.loopToggle,
        label: "Loop Toggle",
        icon: FluentIcons.arrow_repeat_all_24_regular,
      ),
      (
        mode: NotificationQuickControlMode.speedCycle,
        label: "Speed Cycle",
        icon: FluentIcons.top_speed_24_regular,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Previous, Play/Pause, Next, and Stop are shown in the media notification. Choose the extra quick control:",
          style: TextStyle(
            fontSize: 12.5,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
          ),
        ),
        const Gap(10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((opt) {
            final selected = _quickControlMode == opt.mode;
            return ChoiceChip(
              avatar: Icon(
                opt.icon,
                size: 16,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
              ),
              label: Text(opt.label),
              selected: selected,
              showCheckmark: false,
              selectedColor: themeState.primary,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.grey.shade100,
              labelStyle: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.grey.shade200 : Colors.grey.shade800),
              ),
              onSelected: (isSel) async {
                if (!isSel) return;
                setState(() => _quickControlMode = opt.mode);
                await BackgroundAudioHelper.setQuickControlMode(opt.mode);
                QuranAudioHandler.instance?.refreshNotificationState();
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBackgroundReliabilitySection(
    ThemeState themeState,
    bool isDark,
  ) {
    final powerInfo = _devicePowerInfo;
    final bool batteryOk = powerInfo?.ignoringBatteryOptimizations ?? true;
    final bool isVivo = powerInfo?.isVivoFamily ?? false;
    final String brandLabel = powerInfo?.displayBrand ?? "Android";

    final String guidance = isVivo
        ? "On $brandLabel (FuntouchOS / OriginOS), set Battery to \"High background power usage\" / \"Unrestricted\" and allow Autostart in iManager so notification controls stay responsive when paused or screen is locked."
        : (powerInfo?.isStrictOem ?? false)
        ? "On $brandLabel devices, allow Unrestricted battery and Autostart so background playback and notification controls are never suspended."
        : "Allow notifications and Unrestricted battery if your phone pauses or removes audio controls in the background.";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatusRow(
          label: "Notification Permission",
          ok: _notifGranted,
          okText: "Allowed",
          actionText: "Allow",
          themeState: themeState,
          isDark: isDark,
          onTap: () async {
            await BackgroundAudioHelper.ensureNotificationPermission();
            await _loadBackgroundStatus();
          },
        ),
        const Gap(8),
        _buildStatusRow(
          label: "Unrestricted Battery",
          ok: batteryOk,
          okText: "Unrestricted",
          actionText: "Allow",
          themeState: themeState,
          isDark: isDark,
          onTap: () async {
            await BackgroundAudioHelper.requestIgnoreBatteryOptimizations();
            await _loadBackgroundStatus();
          },
        ),
        const Gap(10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (isVivo ? Colors.amber : themeState.primary).withValues(
              alpha: isDark ? 0.14 : 0.08,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            guidance,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
            ),
          ),
        ),
        const Gap(10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              final target =
                  await BackgroundAudioHelper.openOemBackgroundSettings();
              if (target == "failed" && mounted) {
                Fluttertoast.showToast(
                  msg: "Open Settings > Apps > Al-Quran > Battery to allow background usage.",
                );
              }
            },
            icon: const Icon(FluentIcons.settings_20_regular, size: 17),
            label: Text(
              isVivo
                  ? "Open Vivo Background / Autostart Settings"
                  : "Open App Battery & Background Settings",
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusRow({
    required String label,
    required bool ok,
    required String okText,
    required String actionText,
    required ThemeState themeState,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Row(
      children: [
        Icon(
          ok
              ? FluentIcons.checkmark_circle_20_filled
              : FluentIcons.warning_20_filled,
          size: 18,
          color: ok ? Colors.green : Colors.orange,
        ),
        const Gap(8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
          ),
        ),
        if (ok)
          Text(
            okText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.green.shade700,
            ),
          )
        else
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: themeState.primary,
              visualDensity: VisualDensity.compact,
            ),
            child: Text(actionText),
          ),
      ],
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
            const Gap(12),
            FutureBuilder<({int fileCount, int totalBytes})>(
              future: _legacyDownloadsFuture,
              builder: (context, legacySnap) {
                final legacy = legacySnap.data;
                if (legacy == null || legacy.totalBytes <= 0) {
                  return const SizedBox.shrink();
                }
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Legacy Ayah-by-Ayah Downloads",
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Gap(2),
                            Text(
                              "${legacy.fileCount} files • ${AudioStorageHelper.formatAudioStorageBytes(legacy.totalBytes)}",
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFDC2626),
                        ),
                        onPressed: () => _confirmCleanLegacyDownloads(
                          context,
                          l10n,
                          legacy.totalBytes,
                        ),
                        icon: const Icon(
                          FluentIcons.delete_16_regular,
                          size: 16,
                        ),
                        label: Text(l10n.clean),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildPlaybackModeSection(
    BuildContext context,
    ThemeState themeState,
    bool isDark,
  ) {
    return BlocBuilder<QuranViewCubit, QuranViewState>(
      buildWhen: (prev, curr) =>
          prev.audioPlaybackMode != curr.audioPlaybackMode ||
          prev.includeSurahPreamble != curr.includeSurahPreamble,
      builder: (context, viewState) {
        final mode = viewState.audioPlaybackMode;
        final isContinuous = mode == AudioPlaybackMode.continuous;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildModeOptionTile(
              title: "Continuous Surah (Recommended)",
              subtitle:
                  "Gapless surah recitation with precise word sync & instant seeking (6 R2 reciters).",
              icon: FluentIcons.play_circle_20_filled,
              selected: isContinuous,
              themeState: themeState,
              isDark: isDark,
              onTap: () async {
                if (isContinuous) return;
                await AudioPlayerManager.stopPlayback(hideUi: true);
                if (!context.mounted) return;
                await context.read<ReciterCubit>().switchPlaybackMode(
                  AudioPlaybackMode.continuous,
                );
                if (!context.mounted) return;
                context.read<QuranViewCubit>().setViewOptions(
                  audioPlaybackMode: AudioPlaybackMode.continuous,
                );
                Fluttertoast.showToast(
                  msg: "Switched to Continuous Surah recitation",
                );
              },
            ),
            const Gap(8),
            _buildModeOptionTile(
              title: "Ayah-by-Ayah (Classic EveryAyah)",
              subtitle:
                  "Traditional per-ayah MP3 playback with all 43 reciters.",
              icon: FluentIcons.text_bullet_list_square_20_regular,
              selected: !isContinuous,
              themeState: themeState,
              isDark: isDark,
              onTap: () async {
                if (!isContinuous) return;
                await AudioPlayerManager.stopPlayback(hideUi: true);
                if (!context.mounted) return;
                await context.read<ReciterCubit>().switchPlaybackMode(
                  AudioPlaybackMode.ayahByAyah,
                );
                if (!context.mounted) return;
                context.read<QuranViewCubit>().setViewOptions(
                  audioPlaybackMode: AudioPlaybackMode.ayahByAyah,
                );
                Fluttertoast.showToast(
                  msg: "Switched to Ayah-by-Ayah (EveryAyah) recitation",
                );
              },
            ),
            if (isContinuous) ...[
              const Gap(12),
              Divider(
                height: 1,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200,
              ),
              const Gap(10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Include Surah Intro (Basmala / Isti'adha)",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          "Play reciter's natural Basmala/Isti'adha before Ayah 1 when starting a Surah.",
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(10),
                  Switch.adaptive(
                    value: viewState.includeSurahPreamble,
                    activeThumbColor: Colors.white,
                    activeTrackColor: themeState.primary,
                    onChanged: (value) {
                      context.read<QuranViewCubit>().setViewOptions(
                        includeSurahPreamble: value,
                      );
                    },
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildModeOptionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required ThemeState themeState,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: selected
              ? themeState.primary.withValues(alpha: isDark ? 0.16 : 0.08)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.03)
                    : Colors.grey.shade50),
          border: Border.all(
            color: selected
                ? themeState.primary
                : (isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.grey.shade300),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: selected
                  ? themeState.primary
                  : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                      color: selected ? themeState.primary : null,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const Gap(8),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 20,
              color: selected
                  ? themeState.primary
                  : (isDark ? Colors.grey.shade600 : Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCleanLegacyDownloads(
    BuildContext context,
    AppLocalizations l10n,
    int totalBytes,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(l10n.areYouSure),
          content: Text(
            "Delete old Ayah-by-Ayah downloaded MP3 files (${AudioStorageHelper.formatAudioStorageBytes(totalBytes)})? Continuous Surah downloads will not be affected.",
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
                await AudioStorageHelper.deleteAllLegacyAyahDownloads();
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (mounted) {
                  setState(() {
                    _reloadCacheFutures();
                  });
                }
              },
              child: Text(l10n.delete),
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
