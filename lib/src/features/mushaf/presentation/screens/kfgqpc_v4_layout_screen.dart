import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/mushaf_type.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_state.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/mushaf_download_view.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/mushaf_reader_view.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:material_ui/material_ui.dart";

/// Main entry point for the KFGQPC V4 Mushaf feature.
class KfgqpcV4LayoutScreen extends StatefulWidget {
  final int? initialPage;
  final bool autoDownload;

  const KfgqpcV4LayoutScreen({
    super.key,
    this.initialPage,
    this.autoDownload = false,
  });

  @override
  State<KfgqpcV4LayoutScreen> createState() => _KfgqpcV4LayoutScreenState();
}

class _KfgqpcV4LayoutScreenState extends State<KfgqpcV4LayoutScreen> {
  late final MushafCubit _cubit;
  bool _provideLocally = false;

  @override
  void initState() {
    super.initState();
    MushafCubit? ancestorCubit;
    try {
      ancestorCubit = context.read<MushafCubit>();
    } catch (_) {
      ancestorCubit = null;
    }

    if (ancestorCubit != null) {
      _cubit = ancestorCubit;
      _provideLocally = false;
    } else {
      _cubit = getIt<MushafCubit>();
      _provideLocally = true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cubit.prepareForOpen(
          initialPage: widget.initialPage,
          autoDownload: widget.autoDownload,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const view = _MushafViewOrchestrator();
    if (_provideLocally) {
      return BlocProvider<MushafCubit>.value(value: _cubit, child: view);
    }
    return view;
  }
}

class _MushafViewOrchestrator extends StatelessWidget {
  const _MushafViewOrchestrator();

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final isDark = Theme.brightnessOf(context) == Brightness.dark;

    return BlocBuilder<MushafCubit, MushafState>(
      buildWhen: (prev, curr) =>
          prev.isChecking != curr.isChecking ||
          prev.dataReady != curr.dataReady ||
          prev.baseDirPath != curr.baseDirPath ||
          (curr.dataReady && prev.currentPage != curr.currentPage),
      builder: (context, state) {
        if (state.isChecking && !state.isDownloading && !state.isExtracting) {
          return Scaffold(
            backgroundColor: isDark
                ? const Color(0xFF121212)
                : const Color(0xFFFAF9F6),
            body: Center(
              child: SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(themeState.primary),
                ),
              ),
            ),
          );
        }

        if (state.dataReady) {
          return MushafReaderView(
            baseDirPath: state.baseDirPath,
            initialPage: state.currentPage,
            onPageChanged: (page) {
              context.read<MushafCubit>().setPage(page);
            },
            onDeleteData: () {
              context.read<MushafCubit>().deleteMushaf();
            },
          );
        }

        return const MushafDownloadView(initialFocusType: MushafType.uthmani);
      },
    );
  }
}
