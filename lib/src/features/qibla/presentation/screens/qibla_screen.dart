import "dart:math" as math;

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:al_quran_v3/src/features/location/data/utils/location_geocoding.dart";
import "package:al_quran_v3/src/features/location/presentation/cubit/location_data_qibla_data_cubit.dart";
import "package:al_quran_v3/src/features/location/presentation/models/lat_lon.dart";
import "package:al_quran_v3/src/features/location/presentation/models/location_data_qibla_data_state.dart";
import "package:al_quran_v3/src/features/location/presentation/screens/location_acquire_screen.dart";
import "package:al_quran_v3/src/features/qibla/domain/utils/qibla_math.dart";
import "package:al_quran_v3/src/features/qibla/presentation/cubit/qibla_cubit.dart";
import "package:al_quran_v3/src/features/qibla/presentation/cubit/qibla_state.dart";
import "package:al_quran_v3/src/features/qibla/presentation/widgets/compass_painter.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:gap/gap.dart";
import "package:intl/intl.dart";
import "package:material_ui/material_ui.dart";
import "package:vector_math/vector_math.dart" as vector;

class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QiblaCubit>(
      create: (context) {
        final cubit = getIt<QiblaCubit>();
        final locationState = context
            .read<LocationQiblaPrayerDataCubit>()
            .state;
        if (locationState.latLon != null) {
          cubit.init(
            latitude: locationState.latLon!.latitude,
            longitude: locationState.latLon!.longitude,
            preCalculatedKaabaAngle: locationState.kaabaAngle,
          );
        }
        return cubit;
      },
      child: const _QiblaView(),
    );
  }
}

class _QiblaView extends StatefulWidget {
  const _QiblaView();

  @override
  State<_QiblaView> createState() => _QiblaViewState();
}

class _QiblaViewState extends State<_QiblaView> {
  bool _calibrationDismissed = false;

  @override
  Widget build(BuildContext context) {
    final ThemeState themeState = context.watch<ThemeCubit>().state;
    final double width = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;
    final bool isLandscape = width > height || height < 500;
    final AppLocalizations appLocalizations = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child:
            BlocListener<
              LocationQiblaPrayerDataCubit,
              LocationQiblaPrayerDataState
            >(
              listener: (context, locationState) {
                if (locationState.latLon != null) {
                  context.read<QiblaCubit>().updateLocation(
                    latitude: locationState.latLon!.latitude,
                    longitude: locationState.latLon!.longitude,
                    preCalculatedKaabaAngle: locationState.kaabaAngle,
                  );
                } else if (locationState.kaabaAngle != null) {
                  context.read<QiblaCubit>().updateKaabaAngle(
                    locationState.kaabaAngle!,
                  );
                }
              },
              child:
                  BlocBuilder<
                    LocationQiblaPrayerDataCubit,
                    LocationQiblaPrayerDataState
                  >(
                    builder: (context, locationState) {
                      if (locationState.latLon == null) {
                        return const LocationAcquire();
                      }

                      if (locationState.kaabaAngle == null) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: themeState.primary,
                            backgroundColor: themeState.primaryShade100,
                          ),
                        );
                      }

                      return BlocBuilder<QiblaCubit, QiblaState>(
                        builder: (context, qiblaState) {
                          if (qiblaState.hasError) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  appLocalizations.unableToGetCompassData,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                            );
                          }

                          if (qiblaState.isLoading &&
                              qiblaState.compassHeading == null) {
                            return Center(
                              child: CircularProgressIndicator(
                                color: themeState.primary,
                                backgroundColor: themeState.primaryShade100,
                              ),
                            );
                          }

                          if (!qiblaState.isSensorSupported ||
                              qiblaState.compassHeading == null) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  appLocalizations.deviceDoesNotHaveSensors,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                            );
                          }

                          final double heading = qiblaState.compassHeading!;
                          final double kaabaAngle =
                              qiblaState.kaabaAngle ??
                              locationState.kaabaAngle!;
                          final bool isAligned = qiblaState.isAligned;
                          final bool isAtKaaba = qiblaState.isAtKaaba;
                          final double distanceKm =
                              qiblaState.distanceToKaabaKm ??
                              QiblaMath.calculateDistanceToKaabaKm(
                                locationState.latLon!.latitude,
                                locationState.latLon!.longitude,
                              );

                          if (isLandscape) {
                            final double compassDiameter = math.min(
                              (height - 56) * 0.78,
                              width * 0.42,
                            );

                            final Widget compassView = SizedBox(
                              width: compassDiameter,
                              height: compassDiameter,
                              child: CustomPaint(
                                painter: CompassPainter(
                                  themeState,
                                  context: context,
                                  kaabaAngle: kaabaAngle,
                                  isAligned: isAligned,
                                  appLocalizations: appLocalizations,
                                ),
                              ),
                            );

                            return Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 920,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 5,
                                        child: SingleChildScrollView(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              _buildLocationPill(
                                                context: context,
                                                latLon: locationState.latLon!,
                                                themeState: themeState,
                                                l10n: appLocalizations,
                                                isLandscape: true,
                                              ),
                                              const Gap(10),
                                              _buildHeaderMetrics(
                                                context: context,
                                                themeState: themeState,
                                                heading: heading,
                                                kaabaAngle: kaabaAngle,
                                                distanceKm: distanceKm,
                                                isAtKaaba: isAtKaaba,
                                                isAligned: isAligned,
                                                isLandscape: true,
                                              ),
                                              if (qiblaState.needsCalibration &&
                                                  !_calibrationDismissed) ...[
                                                const Gap(10),
                                                _buildCalibrationBanner(
                                                  context: context,
                                                  themeState: themeState,
                                                  isLandscape: true,
                                                ),
                                              ],
                                              const Gap(12),
                                              _buildAlignmentBadge(
                                                context: context,
                                                themeState: themeState,
                                                isAligned: isAligned,
                                                isAtKaaba: isAtKaaba,
                                                heading: heading,
                                                kaabaAngle: kaabaAngle,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const Gap(20),
                                      Expanded(
                                        flex: 5,
                                        child: Center(
                                          child: _CompassRotationContainer(
                                            heading: heading,
                                            isAligned: isAligned,
                                            compassView: compassView,
                                            themeState: themeState,
                                            diameter: compassDiameter,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }

                          // Portrait Mode
                          final double compassDiameter = math.min(
                            width * 0.80,
                            height * 0.43,
                          );

                          final Widget compassView = SizedBox(
                            width: compassDiameter,
                            height: compassDiameter,
                            child: CustomPaint(
                              painter: CompassPainter(
                                themeState,
                                context: context,
                                kaabaAngle: kaabaAngle,
                                isAligned: isAligned,
                                appLocalizations: appLocalizations,
                              ),
                            ),
                          );

                          return Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Gap(6),
                              _buildLocationPill(
                                context: context,
                                latLon: locationState.latLon!,
                                themeState: themeState,
                                l10n: appLocalizations,
                                isLandscape: false,
                              ),

                              _buildHeaderMetrics(
                                context: context,
                                themeState: themeState,
                                heading: heading,
                                kaabaAngle: kaabaAngle,
                                distanceKm: distanceKm,
                                isAtKaaba: isAtKaaba,
                                isAligned: isAligned,
                                isLandscape: false,
                              ),

                              if (qiblaState.needsCalibration &&
                                  !_calibrationDismissed)
                                _buildCalibrationBanner(
                                  context: context,
                                  themeState: themeState,
                                  isLandscape: false,
                                ),

                              Center(
                                child: _CompassRotationContainer(
                                  heading: heading,
                                  isAligned: isAligned,
                                  compassView: compassView,
                                  themeState: themeState,
                                  diameter: compassDiameter,
                                ),
                              ),

                              _buildAlignmentBadge(
                                context: context,
                                themeState: themeState,
                                isAligned: isAligned,
                                isAtKaaba: isAtKaaba,
                                heading: heading,
                                kaabaAngle: kaabaAngle,
                              ),
                              const Gap(8),
                            ],
                          );
                        },
                      );
                    },
                  ),
            ),
      ),
    );
  }

  Widget _buildLocationPill({
    required BuildContext context,
    required LatLon latLon,
    required ThemeState themeState,
    required AppLocalizations l10n,
    required bool isLandscape,
  }) {
    final isDark = Theme.brightnessOf(context) == Brightness.dark;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isLandscape ? 0 : 24),
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const LocationAcquire(backToPage: true),
            ),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.grey.shade200,
            ),
          ),
          child: Row(
            children: [
              Icon(
                FluentIcons.location_24_filled,
                size: 16,
                color: themeState.primary,
              ),
              const Gap(8),
              Expanded(
                child: FutureBuilder<String>(
                  future: locationName(context, latLon),
                  builder: (context, snapshot) {
                    final coordFmt = NumberFormat("0.00", l10n.localeName);
                    final text = (snapshot.data?.trim().isNotEmpty ?? false)
                        ? snapshot.data!
                        : "${coordFmt.format(latLon.latitude)}°, ${coordFmt.format(latLon.longitude)}°";
                    return Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.grey.shade900,
                      ),
                    );
                  },
                ),
              ),
              const Gap(6),
              Icon(
                FluentIcons.edit_16_regular,
                size: 14,
                color: themeState.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalibrationBanner({
    required BuildContext context,
    required ThemeState themeState,
    required bool isLandscape,
  }) {
    final isDark = Theme.brightnessOf(context) == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isLandscape ? 0 : 24),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: isDark ? 0.18 : 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.amber.shade700.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.screen_rotation_rounded,
            size: 18,
            color: isDark ? Colors.amber.shade300 : Colors.amber.shade800,
          ),
          const Gap(8),
          Expanded(
            child: Text(
              l10n.lowCompassAccuracyCalibration,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.amber.shade200 : Colors.amber.shade900,
              ),
            ),
          ),
          InkWell(
            onTap: () => setState(() => _calibrationDismissed = true),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                FluentIcons.dismiss_16_regular,
                size: 14,
                color: isDark ? Colors.amber.shade200 : Colors.amber.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderMetrics({
    required BuildContext context,
    required ThemeState themeState,
    required double heading,
    required double kaabaAngle,
    required double distanceKm,
    required bool isAtKaaba,
    required bool isAligned,
    required bool isLandscape,
  }) {
    final bool isDark = Theme.brightnessOf(context) == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isLandscape ? 0 : 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.grey.shade900.withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isAligned
              ? themeState.primary.withValues(alpha: 0.5)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            child: _buildMetricColumn(
              label: l10n.heading,
              value: "${localizedNumber(context, heading.round())}°",
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          Container(
            height: 30,
            width: 1,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
          Expanded(
            child: _buildMetricColumn(
              label: l10n.qibla,
              value: isAtKaaba
                  ? "${localizedNumber(context, 0)}°"
                  : "${localizedNumber(context, kaabaAngle.round())}°",
              color: themeState.primary,
            ),
          ),
          Container(
            height: 30,
            width: 1,
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
          Expanded(
            child: _buildMetricColumn(
              label: l10n.distanceLabel,
              value: "${localizedNumber(context, distanceKm.round())} km",
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricColumn({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
        const Gap(4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAlignmentBadge({
    required BuildContext context,
    required ThemeState themeState,
    required bool isAligned,
    required bool isAtKaaba,
    required double heading,
    required double kaabaAngle,
  }) {
    final double diff = QiblaMath.shortestAngularDifference(
      heading,
      kaabaAngle,
    );

    final l10n = AppLocalizations.of(context);
    final String guidanceText;
    final IconData iconData;

    if (isAligned || isAtKaaba) {
      guidanceText = l10n.alignedWithKaaba;
      iconData = Icons.check_circle_rounded;
    } else if (diff > 0) {
      guidanceText = l10n.turnRight(
        localizedNumber(context, diff.abs().round()),
      );
      iconData = Icons.arrow_circle_right_rounded;
    } else {
      guidanceText = l10n.turnLeft(
        localizedNumber(context, diff.abs().round()),
      );
      iconData = Icons.arrow_circle_left_rounded;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: (isAligned || isAtKaaba)
            ? themeState.primary
            : Theme.brightnessOf(context) == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(30),
        boxShadow: (isAligned || isAtKaaba)
            ? [
                BoxShadow(
                  color: themeState.primary.withValues(alpha: 0.4),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            iconData,
            color: (isAligned || isAtKaaba)
                ? Colors.white
                : Theme.brightnessOf(context) == Brightness.dark
                ? Colors.white70
                : Colors.black87,
            size: 20,
          ),
          const Gap(8),
          Text(
            guidanceText,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: (isAligned || isAtKaaba)
                  ? Colors.white
                  : Theme.brightnessOf(context) == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompassRotationContainer extends StatefulWidget {
  final double heading;
  final bool isAligned;
  final Widget compassView;
  final ThemeState themeState;
  final double diameter;

  const _CompassRotationContainer({
    required this.heading,
    required this.isAligned,
    required this.compassView,
    required this.themeState,
    required this.diameter,
  });

  @override
  State<_CompassRotationContainer> createState() =>
      _CompassRotationContainerState();
}

class _CompassRotationContainerState extends State<_CompassRotationContainer> {
  late double _accumulatedAngle;
  late double _lastTarget;

  @override
  void initState() {
    super.initState();
    _lastTarget = vector.radians(360 - widget.heading);
    _accumulatedAngle = _lastTarget;
  }

  @override
  void didUpdateWidget(covariant _CompassRotationContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final double newTarget = vector.radians(360 - widget.heading);
    double diff = (newTarget - _lastTarget + math.pi) % (2 * math.pi) - math.pi;
    if (diff < -math.pi) diff += 2 * math.pi;
    _accumulatedAngle += diff;
    _lastTarget = newTarget;
  }

  @override
  Widget build(BuildContext context) {
    final Color kaabaColor = widget.isAligned
        ? widget.themeState.primary
        : (Theme.brightnessOf(context) == Brightness.light
              ? Colors.black
              : Colors.white);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Stationary top lubber-line indicator showing where the top of the phone points
        Icon(
          Icons.arrow_drop_down_rounded,
          size: 32,
          color: widget.isAligned
              ? widget.themeState.primary
              : (Theme.brightnessOf(context) == Brightness.dark
                    ? Colors.white70
                    : Colors.black54),
        ),
        Stack(
          alignment: Alignment.center,
          children: [
            // Smooth unrolled continuous rotation animation
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: _accumulatedAngle),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              builder: (context, angle, child) {
                return Transform.rotate(angle: angle, child: child);
              },
              child: widget.compassView,
            ),

            // Central Kaaba Icon Container with alignment pulse glow
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.brightnessOf(context) == Brightness.dark
                    ? Colors.grey.shade900
                    : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: widget.isAligned
                        ? widget.themeState.primary.withValues(alpha: 0.5)
                        : Colors.black.withValues(alpha: 0.1),
                    blurRadius: widget.isAligned ? 16 : 8,
                    spreadRadius: widget.isAligned ? 4 : 0,
                  ),
                ],
                border: Border.all(
                  color: widget.isAligned
                      ? widget.themeState.primary
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Center(
                child: SizedBox(
                  height: 32,
                  width: 32,
                  child: SvgPicture.asset(
                    "assets/img/kaaba.svg",
                    colorFilter: ColorFilter.mode(kaabaColor, BlendMode.srcIn),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
