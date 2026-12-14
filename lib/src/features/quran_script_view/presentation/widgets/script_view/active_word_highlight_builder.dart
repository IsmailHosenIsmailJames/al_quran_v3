import "package:al_quran_v3/src/features/audio/data/models/audio_controller_ui_model.dart";
import "package:al_quran_v3/src/features/audio/data/models/audio_player_position_model.dart";
import "package:al_quran_v3/src/features/audio/data/models/ayahkey_management_model.dart";
import "package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart";
import "package:al_quran_v3/src/features/audio/data/player/audio_player_manager.dart";
import "package:al_quran_v3/src/features/audio/domain/utils/segment_highlight_helper.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_ui_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/ayah_key_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/player_position_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:material_ui/material_ui.dart";

/// Shared reactive builder that tracks the active audio-playing Ayah and
/// word segment key for either a single [ayahKey] or a page of [ayahKeys].
///
/// Only rebuilds on Ayah entry/exit or when the active word index transitions.
class ActiveWordHighlightBuilder extends StatelessWidget {
  final String? ayahKey;
  final List<String>? ayahKeys;
  final bool trackActiveAyah;
  final bool enableWordHighlight;
  final Widget Function(
    BuildContext context,
    String? activeAyahKey,
    String? activeWordKey,
  )
  builder;

  const ActiveWordHighlightBuilder({
    super.key,
    this.ayahKey,
    this.ayahKeys,
    this.trackActiveAyah = true,
    this.enableWordHighlight = true,
    required this.builder,
  }) : assert(ayahKey != null || ayahKeys != null);

  bool _matches(String key) {
    if (ayahKey != null) return key == ayahKey;
    return ayahKeys!.contains(key);
  }

  @override
  Widget build(BuildContext context) {
    if (!trackActiveAyah && !enableWordHighlight) {
      return builder(context, null, null);
    }

    return BlocBuilder<AudioUiCubit, AudioControllerUiState>(
      buildWhen: (prev, curr) =>
          prev.showUi != curr.showUi ||
          prev.isInsideQuranPlayer != curr.isInsideQuranPlayer,
      builder: (context, audioUiState) {
        final bool isPlayerActive =
            audioUiState.showUi && audioUiState.isInsideQuranPlayer;
        if (!isPlayerActive) {
          return builder(context, null, null);
        }

        return BlocBuilder<PlayerPositionCubit, AudioPlayerPositionModel>(
          buildWhen: (prev, curr) =>
              prev.isPreambleActive != curr.isPreambleActive,
          builder: (context, posState) {
            if (posState.isPreambleActive) {
              return builder(context, null, null);
            }

            return BlocBuilder<AyahKeyCubit, AyahKeyManagement>(
              buildWhen: (prev, curr) =>
                  prev.current != curr.current &&
                  (_matches(prev.current) || _matches(curr.current)),
              builder: (context, ayahKeyState) {
                final String? activeAyahKey = _matches(ayahKeyState.current)
                    ? ayahKeyState.current
                    : null;

                if (activeAyahKey == null || !enableWordHighlight) {
                  return builder(context, activeAyahKey, null);
                }

                return BlocBuilder<ReciterCubit, ReciterInfoModel>(
                  buildWhen: (prev, curr) =>
                      prev.link != curr.link ||
                      prev.continuousSlug != curr.continuousSlug ||
                      prev.segmentsUrl != curr.segmentsUrl ||
                      prev.surahSegmentsUrl != curr.surahSegmentsUrl ||
                      prev.isDownloading != curr.isDownloading,
                  builder: (context, reciterState) {
                    final mode =
                        AudioPlayerManager.effectiveSegmentPlaybackMode;
                    final List<List>? segments =
                        reciterState.hasWordSegmentsForMode(mode)
                        ? context.read<ReciterCubit>().getAyahSegments(
                            activeAyahKey,
                            modeOverride: mode,
                          )
                        : null;

                    if (segments == null) {
                      return builder(context, activeAyahKey, null);
                    }

                    return BlocBuilder<
                      PlayerPositionCubit,
                      AudioPlayerPositionModel
                    >(
                      buildWhen: (previous, current) {
                        final prevPos =
                            (previous.currentDuration ?? Duration.zero) +
                            Duration(milliseconds: previous.wordSegmentOffsetMs);
                        final nextPos =
                            (current.currentDuration ?? Duration.zero) +
                            Duration(milliseconds: current.wordSegmentOffsetMs);
                        final prevWord = findActiveWordKeyForSegments(
                          currentAyahKey: activeAyahKey,
                          segments: segments,
                          position: prevPos,
                        );
                        final nextWord = findActiveWordKeyForSegments(
                          currentAyahKey: activeAyahKey,
                          segments: segments,
                          position: nextPos,
                        );
                        return prevWord != nextWord;
                      },
                      builder: (context, positionState) {
                        final effectivePos =
                            (positionState.currentDuration ?? Duration.zero) +
                            Duration(
                              milliseconds: positionState.wordSegmentOffsetMs,
                            );
                        final String? activeWordKey =
                            findActiveWordKeyForSegments(
                              currentAyahKey: activeAyahKey,
                              segments: segments,
                              position: effectivePos,
                            );
                        return builder(context, activeAyahKey, activeWordKey);
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
