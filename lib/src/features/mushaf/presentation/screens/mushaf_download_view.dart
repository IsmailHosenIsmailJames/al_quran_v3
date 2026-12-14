import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/hafizi_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/image_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_state.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/madinah_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_state.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/hafizi_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/kfgqpc_v4_layout_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/madinah_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/widgets/mushaf_delete_dialog.dart";
import "package:cached_network_image/cached_network_image.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:material_ui/material_ui.dart";
import "package:shimmer/shimmer.dart";

/// Unified Mushaf library and offline download screen.
///
/// Displays the 15-Line Madani (Uthmani), 13-Line Indo-Pak, and 15-Line Hafizi
/// Mushafs, each with a preview banner, feature badges, and offline download /
/// progress / open / delete controls.
class MushafDownloadView extends StatefulWidget {
  final MushafType? initialFocusType;
  final bool isStandaloneLibrary;
  final MushafType? currentReaderType;

  const MushafDownloadView({
    super.key,
    this.initialFocusType,
    this.isStandaloneLibrary = false,
    this.currentReaderType,
  });

  @override
  State<MushafDownloadView> createState() => _MushafDownloadViewState();
}

class _MushafDownloadViewState extends State<MushafDownloadView> {
  static const String _uthmaniPreviewImageUrl =
      "https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev/mushaf/preview_v2.webp";

  final GlobalKey _indoPakCardKey = GlobalKey();
  final GlobalKey _hafiziCardKey = GlobalKey();
  final GlobalKey _madinahCardKey = GlobalKey();
  MushafCubit? _uthmaniCubit;
  IndoPakMushafCubit? _indoPakCubit;
  HafiziMushafCubit? _hafiziCubit;
  MadinahMushafCubit? _madinahCubit;

  @override
  void initState() {
    super.initState();
    _uthmaniCubit = _resolveUthmaniCubit();
    _indoPakCubit = _resolveIndoPakCubit();
    _hafiziCubit = _resolveHafiziCubit();
    _madinahCubit = _resolveMadinahCubit();

    if (widget.initialFocusType == MushafType.indopak ||
        widget.initialFocusType == MushafType.hafizi ||
        widget.initialFocusType == MushafType.madinah) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final targetKey = widget.initialFocusType == MushafType.hafizi
            ? _hafiziCardKey
            : (widget.initialFocusType == MushafType.madinah
                  ? _madinahCardKey
                  : _indoPakCardKey);
        final ctx = targetKey.currentContext;
        if (mounted && ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            alignment: 0.05,
          );
        }
      });
    }
  }

  MushafCubit? _resolveUthmaniCubit() {
    try {
      return context.read<MushafCubit>();
    } catch (_) {
      try {
        if (getIt.isRegistered<MushafCubit>()) {
          return getIt<MushafCubit>();
        }
      } catch (_) {}
      return null;
    }
  }

  IndoPakMushafCubit? _resolveIndoPakCubit() {
    try {
      return context.read<IndoPakMushafCubit>();
    } catch (_) {
      try {
        if (getIt.isRegistered<IndoPakMushafCubit>()) {
          return getIt<IndoPakMushafCubit>();
        }
      } catch (_) {}
      return null;
    }
  }

  HafiziMushafCubit? _resolveHafiziCubit() {
    try {
      return context.read<HafiziMushafCubit>();
    } catch (_) {
      try {
        if (getIt.isRegistered<HafiziMushafCubit>()) {
          return getIt<HafiziMushafCubit>();
        }
      } catch (_) {}
      return null;
    }
  }

  MadinahMushafCubit? _resolveMadinahCubit() {
    try {
      return context.read<MadinahMushafCubit>();
    } catch (_) {
      try {
        if (getIt.isRegistered<MadinahMushafCubit>()) {
          return getIt<MadinahMushafCubit>();
        }
      } catch (_) {}
      return null;
    }
  }

  void _openMushaf(MushafType type) {
    MushafTypePreference.setPreferredMushafType(type);
    Widget buildScreen() {
      switch (type) {
        case MushafType.indopak:
          return const IndopakMushafScreen();
        case MushafType.hafizi:
          return const HafiziMushafScreen();
        case MushafType.madinah:
          return const MadinahMushafScreen();
        case MushafType.uthmani:
          return const KfgqpcV4LayoutScreen();
      }
    }

    if (widget.isStandaloneLibrary && widget.currentReaderType == type) {
      Navigator.pop(context);
      return;
    }

    if (widget.isStandaloneLibrary && widget.currentReaderType != null) {
      final nav = Navigator.of(context);
      nav.pop();
      nav.pushReplacement(MaterialPageRoute(builder: (_) => buildScreen()));
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => buildScreen()),
    );
  }

  Future<void> _confirmAndDelete({
    required Future<void> Function() onDelete,
  }) async {
    final confirmed = await showMushafDeleteDialog(context);
    if (confirmed == true && mounted) {
      await onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final isDark = Theme.brightnessOf(context) == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.mushaf,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final bool isFourColDesktop = width >= 1320;
          final bool isWideDesktop = width >= 880;
          final bool isMedium = width >= 620;
          final double maxWidth = isFourColDesktop
              ? 1480
              : (isWideDesktop ? 1120 : (isMedium ? 680 : double.infinity));

          final uthmaniCard = _buildUthmaniCard(context, isDark, themeState, l10n);
          final madinahCard = Container(
            key: _madinahCardKey,
            child: _buildMadinahCard(context, isDark, themeState, l10n),
          );
          final indoPakCard = Container(
            key: _indoPakCardKey,
            child: _buildIndoPakCard(context, isDark, themeState, l10n),
          );
          final hafiziCard = Container(
            key: _hafiziCardKey,
            child: _buildHafiziCard(context, isDark, themeState, l10n),
          );

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWideDesktop ? 28 : 14,
              vertical: isWideDesktop ? 18 : 10,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: isFourColDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: uthmaniCard),
                          const Gap(14),
                          Expanded(child: madinahCard),
                          const Gap(14),
                          Expanded(child: indoPakCard),
                          const Gap(14),
                          Expanded(child: hafiziCard),
                        ],
                      )
                    : isWideDesktop
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: uthmaniCard),
                              const Gap(18),
                              Expanded(child: madinahCard),
                            ],
                          ),
                          const Gap(18),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: indoPakCard),
                              const Gap(18),
                              Expanded(child: hafiziCard),
                            ],
                          ),
                          const Gap(20),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          uthmaniCard,
                          const Gap(14),
                          madinahCard,
                          const Gap(14),
                          indoPakCard,
                          const Gap(14),
                          hafiziCard,
                          const Gap(20),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _buildDownloadProgressHint(AppLocalizations l10n) {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return "You can leave this page or minimize the app — downloading continues in the background.";
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      return "You can navigate within the app while downloading continues.";
    }
    return l10n.keepAppOpenDuringDownload;
  }

  Widget _buildUthmaniCard(
    BuildContext context,
    bool isDark,
    dynamic themeState,
    AppLocalizations l10n,
  ) {
    Widget buildWithState(MushafState state) {
      return _buildMushafCardContainer(
        isDark: isDark,
        themeState: themeState,
        isHighlighted: widget.initialFocusType == MushafType.uthmani,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroCard(
              imageUrl: _uthmaniPreviewImageUrl,
              title: l10n.madaniMushafLayout,
              subtitle: l10n.kfgqpcDescription,
              isDark: isDark,
              themeState: themeState,
            ),
            const Gap(10),
            _buildActionSection(
              context: context,
              isDark: isDark,
              themeState: themeState,
              l10n: l10n,
              isDownloading: state.isDownloading,
              isExtracting: state.isExtracting,
              downloadProgress: state.downloadProgress,
              downloadStatus: state.downloadStatus,
              hasError: state.hasError,
              errorMessage: state.errorMessage,
              dataReady: state.dataReady,
              packageSizeLabel: "~49 MB",
              downloadButtonLabel: "${l10n.download} ${l10n.mushaf}",
              downloadingLabel: l10n.downloadingMushafPackage,
              extractingLabel: l10n.extractingAndInstallingData,
              fetchingFallbackLabel: l10n.fetchingLayoutArchive,
              extractingFallbackLabel: l10n.settingUpOfflinePages,
              progressHint: _buildDownloadProgressHint(l10n),
              onDownload: () => _uthmaniCubit?.downloadMushaf(),
              onCancel: () => _uthmaniCubit?.cancelDownload(),
              onOpen: () => _openMushaf(MushafType.uthmani),
              onDelete: () => _confirmAndDelete(
                onDelete: () async => await _uthmaniCubit?.deleteMushaf(),
              ),
            ),
          ],
        ),
      );
    }

    final cubit = _uthmaniCubit;
    if (cubit == null) {
      return buildWithState(const MushafState(isChecking: false));
    }

    return BlocBuilder<MushafCubit, MushafState>(
      bloc: cubit,
      builder: (context, state) => buildWithState(state),
    );
  }

  Widget _buildIndoPakCard(
    BuildContext context,
    bool isDark,
    dynamic themeState,
    AppLocalizations l10n,
  ) {
    return _buildImageMushafCard(
      context: context,
      isDark: isDark,
      themeState: themeState,
      l10n: l10n,
      config: ImageMushafConfig.indoPak13Line,
      cubit: _indoPakCubit,
      title: "Indopak 13 Line",
      subtitle: "847 Pages • Taj Company",
      downloadButtonLabel: "${l10n.download} Indopak 13 Line",
    );
  }

  Widget _buildHafiziCard(
    BuildContext context,
    bool isDark,
    dynamic themeState,
    AppLocalizations l10n,
  ) {
    return _buildImageMushafCard(
      context: context,
      isDark: isDark,
      themeState: themeState,
      l10n: l10n,
      config: ImageMushafConfig.hafizi15Line,
      cubit: _hafiziCubit,
      title: "Indopak 15 Line",
      subtitle: "610 Pages • Hafizi",
      downloadButtonLabel: "${l10n.download} Indopak 15 Line",
    );
  }

  Widget _buildMadinahCard(
    BuildContext context,
    bool isDark,
    dynamic themeState,
    AppLocalizations l10n,
  ) {
    return _buildImageMushafCard(
      context: context,
      isDark: isDark,
      themeState: themeState,
      l10n: l10n,
      config: ImageMushafConfig.madinahColor,
      cubit: _madinahCubit,
      title: "Madinah Mushaf",
      subtitle: "604 Pages • King Fahd Classic",
      downloadButtonLabel: "${l10n.download} Madinah Mushaf",
    );
  }

  /// Reusable card builder for any archive-based [ImageMushafConfig] + [ImageMushafCubit].
  Widget _buildImageMushafCard({
    required BuildContext context,
    required bool isDark,
    required dynamic themeState,
    required AppLocalizations l10n,
    required ImageMushafConfig config,
    required ImageMushafCubit? cubit,
    required String title,
    required String subtitle,
    required String downloadButtonLabel,
  }) {
    Widget buildWithState(IndoPakMushafState state) {
      return _buildMushafCardContainer(
        isDark: isDark,
        themeState: themeState,
        isHighlighted: widget.initialFocusType == config.mushafType,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroCard(
              imageUrl: config.previewImageUrl,
              title: title,
              subtitle: subtitle,
              isDark: isDark,
              themeState: themeState,
            ),
            const Gap(10),
            _buildActionSection(
              context: context,
              isDark: isDark,
              themeState: themeState,
              l10n: l10n,
              isDownloading: state.isDownloading,
              isExtracting: state.isExtracting,
              downloadProgress: state.downloadProgress,
              downloadStatus: state.downloadStatus,
              hasError: state.hasError,
              errorMessage: state.errorMessage,
              dataReady: state.dataReady,
              packageSizeLabel: config.packageSizeLabel,
              downloadButtonLabel: downloadButtonLabel,
              downloadingLabel: "Downloading ${config.downloadTitle}...",
              extractingLabel: l10n.extractingAndInstallingData,
              fetchingFallbackLabel: l10n.fetchingLayoutArchive,
              extractingFallbackLabel: l10n.settingUpOfflinePages,
              progressHint: _buildDownloadProgressHint(l10n),
              onDownload: () => cubit?.downloadMushaf(),
              onCancel: () => cubit?.cancelDownload(),
              onOpen: () => _openMushaf(config.mushafType),
              onDelete: () => _confirmAndDelete(
                onDelete: () async => await cubit?.deleteMushaf(),
              ),
            ),
          ],
        ),
      );
    }

    if (cubit == null) {
      return buildWithState(const IndoPakMushafState(isChecking: false));
    }

    return BlocBuilder<ImageMushafCubit, IndoPakMushafState>(
      bloc: cubit,
      builder: (context, state) => buildWithState(state),
    );
  }

  Widget _buildMushafCardContainer({
    required bool isDark,
    required dynamic themeState,
    required bool isHighlighted,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isHighlighted
              ? themeState.primary.withValues(alpha: 0.45)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200),
          width: isHighlighted ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildHeroCard({
    required String imageUrl,
    required String title,
    required String subtitle,
    required bool isDark,
    required dynamic themeState,
  }) {
    return Container(
      height: 142,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              placeholder: (context, url) => Shimmer.fromColors(
                baseColor: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                highlightColor: isDark
                    ? Colors.grey.shade700
                    : Colors.grey.shade100,
                child: Container(
                  color: isDark ? Colors.grey.shade900 : Colors.white,
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
                child: Center(
                  child: Icon(
                    FluentIcons.book_open_48_regular,
                    size: 56,
                    color: themeState.primary.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.05),
                    Colors.black.withValues(alpha: 0.72),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 14,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const Gap(2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionSection({
    required BuildContext context,
    required bool isDark,
    required dynamic themeState,
    required AppLocalizations l10n,
    required bool isDownloading,
    required bool isExtracting,
    required double downloadProgress,
    required String downloadStatus,
    required bool hasError,
    required String errorMessage,
    required bool dataReady,
    required String packageSizeLabel,
    required String downloadButtonLabel,
    required String downloadingLabel,
    required String extractingLabel,
    required String fetchingFallbackLabel,
    required String extractingFallbackLabel,
    required String progressHint,
    required VoidCallback? onDownload,
    required VoidCallback? onCancel,
    required VoidCallback onOpen,
    required VoidCallback onDelete,
  }) {
    if (isDownloading || isExtracting) {
      final percentage = (downloadProgress * 100).toStringAsFixed(1);

      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: themeState.primary.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    value: downloadProgress > 0 ? downloadProgress : null,
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      themeState.primary,
                    ),
                  ),
                ),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isExtracting ? extractingLabel : downloadingLabel,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.grey.shade900,
                        ),
                      ),
                      const Gap(2),
                      Text(
                        downloadStatus.isNotEmpty
                            ? downloadStatus
                            : (isExtracting
                                  ? extractingFallbackLabel
                                  : fetchingFallbackLabel),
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
                Text(
                  "$percentage%",
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: themeState.primary,
                  ),
                ),
              ],
            ),
            const Gap(14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: downloadProgress > 0 ? downloadProgress : null,
                minHeight: 8,
                backgroundColor: themeState.primary.withValues(
                  alpha: isDark ? 0.15 : 0.1,
                ),
                valueColor: AlwaysStoppedAnimation<Color>(themeState.primary),
              ),
            ),
            const Gap(10),
            Text(
              progressHint,
              style: TextStyle(
                fontSize: 11.5,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            if (!isExtracting && onCancel != null) ...[
              const Gap(12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                  side: BorderSide(
                    color: const Color(0xFFDC2626).withValues(alpha: 0.45),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onCancel,
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: Text(l10n.cancel),
              ),
            ],
          ],
        ),
      );
    }

    if (hasError) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: isDark ? 0.12 : 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(
                  FluentIcons.warning_24_regular,
                  color: Colors.red,
                  size: 22,
                ),
                const Gap(10),
                Expanded(
                  child: Text(
                    l10n.downloadFailed,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                      color: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
            const Gap(8),
            Text(
              errorMessage.isNotEmpty ? errorMessage : downloadStatus,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
              ),
            ),
            const Gap(14),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeState.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onDownload,
                icon: const Icon(
                  FluentIcons.arrow_clockwise_24_regular,
                  size: 18,
                ),
                label: Text(
                  l10n.retryDownload,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (dataReady) {
      return Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 42,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeState.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onOpen,
                icon: const Icon(FluentIcons.book_open_24_filled, size: 18),
                label: Text(
                  l10n.open,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const Gap(8),
          SizedBox(
            height: 42,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFDC2626),
                side: BorderSide(
                  color: const Color(0xFFDC2626).withValues(alpha: 0.35),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: onDelete,
              child: const Icon(FluentIcons.delete_24_regular, size: 18),
            ),
          ),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 42,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: themeState.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onDownload,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(FluentIcons.arrow_download_24_filled, size: 18),
            const Gap(8),
            Flexible(
              child: Text(
                downloadButtonLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Gap(8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                packageSizeLabel,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
