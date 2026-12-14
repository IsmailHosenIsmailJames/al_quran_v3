import "dart:io";

import "package:al_quran_v3/src/core/resources/quran_resources/meaning_of_surah.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/theme/values/values.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_storage_helper.dart";
import "package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart";
import "package:al_quran_v3/src/features/audio/domain/services/audio_export_service.dart";
import "package:al_quran_v3/src/features/surah_list/data/models/surah_info_model.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:material_ui/material_ui.dart";

/// Shows a bottom sheet allowing users to share a downloaded Surah audio file
/// (e.g. WhatsApp, Telegram) or save it directly to Downloads / File Manager.
Future<void> showSurahAudioExportSheet({
  required BuildContext context,
  required SurahInfoModel surah,
  required ReciterInfoModel reciter,
  required AudioPlaybackMode preferredMode,
}) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? const Color(0xFF171717) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => SurahExportSheet(
      surah: surah,
      reciter: reciter,
      preferredMode: preferredMode,
    ),
  );
}

class SurahExportSheet extends StatefulWidget {
  final SurahInfoModel surah;
  final ReciterInfoModel reciter;
  final AudioPlaybackMode preferredMode;

  const SurahExportSheet({
    super.key,
    required this.surah,
    required this.reciter,
    required this.preferredMode,
  });

  @override
  State<SurahExportSheet> createState() => _SurahExportSheetState();
}

enum _ExportAction { share, downloads, customFolder }

class _SurahExportSheetState extends State<SurahExportSheet> {
  PreparedSurahExport? _prepared;
  bool _preparing = true;
  bool _busy = false;
  _ExportAction? _activeAction;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _prepareAudio();
  }

  Future<void> _prepareAudio() async {
    setState(() {
      _preparing = true;
      _statusMessage = null;
      _statusIsError = false;
    });
    try {
      final prepared = await AudioExportService.prepareSurahAudio(
        surah: widget.surah,
        reciter: widget.reciter,
        preferredMode: widget.preferredMode,
      );
      if (!mounted) return;
      setState(() {
        _prepared = prepared;
        _preparing = false;
        if (prepared == null) {
          _statusMessage = "Downloaded audio files not found for this Surah.";
          _statusIsError = true;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _preparing = false;
        _statusMessage = "Unable to prepare audio file: $e";
        _statusIsError = true;
      });
    }
  }

  Future<void> _handleShare(BuildContext btnContext) async {
    final prepared = _prepared;
    if (prepared == null || _busy) return;
    setState(() {
      _busy = true;
      _activeAction = _ExportAction.share;
      _statusMessage = null;
      _statusIsError = false;
    });
    try {
      await AudioExportService.shareSurahAudio(
        context: btnContext,
        prepared: prepared,
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _activeAction = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _activeAction = null;
        _statusMessage = "Unable to open share sheet: $e";
        _statusIsError = true;
      });
    }
  }

  Future<void> _handleSaveToDownloads() async {
    final prepared = _prepared;
    if (prepared == null || _busy) return;
    setState(() {
      _busy = true;
      _activeAction = _ExportAction.downloads;
      _statusMessage = null;
      _statusIsError = false;
    });
    final outcome = await AudioExportService.saveToDownloadsFolder(prepared);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _activeAction = null;
      if (outcome.saved) {
        _statusMessage =
            "Saved to ${outcome.destinationLabel ?? "Downloads/Al-Quran"}";
        _statusIsError = false;
      } else if (!outcome.cancelled) {
        _statusMessage = outcome.error ?? "Failed to save to Downloads.";
        _statusIsError = true;
      }
    });
  }

  Future<void> _handleSaveCustomLocation() async {
    final prepared = _prepared;
    if (prepared == null || _busy) return;
    setState(() {
      _busy = true;
      _activeAction = _ExportAction.customFolder;
      _statusMessage = null;
      _statusIsError = false;
    });
    final outcome = await AudioExportService.saveToCustomLocation(
      context,
      prepared,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _activeAction = null;
      if (outcome.saved) {
        _statusMessage = outcome.destinationLabel != null
            ? "Saved as ${outcome.destinationLabel}"
            : "Saved successfully.";
        _statusIsError = false;
      } else if (!outcome.cancelled) {
        _statusMessage = outcome.error ?? "Failed to save audio file.";
        _statusIsError = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surahTitle = getSurahName(context, widget.surah.id);
    final bool hasPublicDownloads =
        Platform.isAndroid ||
        Platform.isLinux ||
        Platform.isWindows ||
        Platform.isMacOS;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const Gap(14),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: themeState.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    FluentIcons.music_note_2_24_filled,
                    color: themeState.primary,
                    size: 22,
                  ),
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
                              surahTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? Colors.white
                                    : Colors.grey.shade900,
                              ),
                            ),
                          ),
                          const Gap(8),
                          Text(
                            "surah${widget.surah.id.toString().padLeft(3, '0')}",
                            style: TextStyle(
                              fontFamily: "surah-name-v1",
                              fontSize: 22,
                              color: themeState.primary,
                            ),
                          ),
                        ],
                      ),
                      const Gap(2),
                      Text(
                        _prepared != null
                            ? "${widget.reciter.name} • ${_prepared!.formatExtension} • ${AudioStorageHelper.formatAudioStorageBytes(_prepared!.sizeBytes)}"
                            : "${widget.reciter.name} • ${_preparing ? "Preparing audio file..." : "Audio unavailable"}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
              ],
            ),
            const Gap(14),
            if (_preparing) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: themeState.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(roundedRadius),
                  border: Border.all(
                    color: themeState.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: themeState.primary,
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: Text(
                        "Preparing single Surah audio file for sharing & saving...",
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.white : Colors.grey.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(10),
            ],
            if (_statusMessage != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: _statusIsError
                      ? const Color(0xFFDC2626).withValues(alpha: 0.12)
                      : themeState.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _statusIsError
                        ? const Color(0xFFDC2626).withValues(alpha: 0.35)
                        : themeState.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _statusIsError
                          ? Icons.error_outline_rounded
                          : Icons.check_circle_rounded,
                      size: 18,
                      color: _statusIsError
                          ? const Color(0xFFDC2626)
                          : themeState.primary,
                    ),
                    const Gap(10),
                    Expanded(
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white : Colors.grey.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Builder(
              builder: (shareCtx) => _buildActionTile(
                key: const Key("export_action_share"),
                themeState: themeState,
                isDark: isDark,
                icon: FluentIcons.share_android_24_regular,
                title: "Share Audio File",
                subtitle: "Send directly to WhatsApp, Telegram, or other apps",
                accentFill: true,
                enabled: !_preparing && _prepared != null && !_busy,
                loading: _busy && _activeAction == _ExportAction.share,
                onTap: () => _handleShare(shareCtx),
              ),
            ),
            if (hasPublicDownloads) ...[
              const Gap(10),
              _buildActionTile(
                key: const Key("export_action_downloads"),
                themeState: themeState,
                isDark: isDark,
                icon: FluentIcons.folder_arrow_right_24_regular,
                title: "Save to Downloads Folder",
                subtitle: "Save into Downloads/Al-Quran for File Manager access",
                enabled: !_preparing && _prepared != null && !_busy,
                loading: _busy && _activeAction == _ExportAction.downloads,
                onTap: _handleSaveToDownloads,
              ),
            ],
            const Gap(10),
            _buildActionTile(
              key: const Key("export_action_picker"),
              themeState: themeState,
              isDark: isDark,
              icon: FluentIcons.folder_open_24_regular,
              title: Platform.isIOS
                  ? "Save to Files"
                  : "Save As / Choose Folder",
              subtitle: Platform.isIOS
                  ? "Export to iCloud Drive or On My iPhone"
                  : "Pick any destination folder in File Manager",
              enabled: !_preparing && _prepared != null && !_busy,
              loading: _busy && _activeAction == _ExportAction.customFolder,
              onTap: _handleSaveCustomLocation,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile({
    Key? key,
    required ThemeState themeState,
    required bool isDark,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool enabled,
    required bool loading,
    required VoidCallback onTap,
    bool accentFill = false,
  }) {
    final bgColor = accentFill
        ? themeState.primary.withValues(alpha: isDark ? 0.16 : 0.10)
        : (isDark
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.grey.shade100);
    final borderColor = accentFill
        ? themeState.primary.withValues(alpha: 0.40)
        : (isDark ? Colors.white12 : Colors.grey.shade300);

    return Opacity(
      opacity: enabled || loading ? 1.0 : 0.5,
      child: Material(
        key: key,
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accentFill
                        ? themeState.primary
                        : themeState.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: loading
                      ? Padding(
                          padding: const EdgeInsets.all(9),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: accentFill
                                ? Colors.white
                                : themeState.primary,
                          ),
                        )
                      : Icon(
                          icon,
                          size: 20,
                          color: accentFill ? Colors.white : themeState.primary,
                        ),
                ),
                const Gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.grey.shade900,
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
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
