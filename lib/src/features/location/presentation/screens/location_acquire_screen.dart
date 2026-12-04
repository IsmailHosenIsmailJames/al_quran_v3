import "dart:developer";

import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/services/foss_location_service.dart";
import "package:al_quran_v3/src/core/services/platform_services.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/theme/values/values.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:al_quran_v3/src/features/location/data/utils/location_geocoding.dart";
import "package:al_quran_v3/src/features/location/presentation/cubit/location_data_qibla_data_cubit.dart";
import "package:al_quran_v3/src/features/location/presentation/cubit/manual_location_selection_cubit.dart";
import "package:al_quran_v3/src/features/location/presentation/models/lat_lon.dart";
import "package:al_quran_v3/src/features/location/presentation/models/location_data_qibla_data_state.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:fluttertoast/fluttertoast.dart";
import "package:gap/gap.dart";
import "package:geocoding/geocoding.dart";
import "package:intl/intl.dart";
import "package:material_ui/material_ui.dart";

enum _LocationEntryMode { gps, manual, custom }

class LocationAcquire extends StatefulWidget {
  final bool backToPage;

  const LocationAcquire({super.key, this.backToPage = false});

  @override
  State<LocationAcquire> createState() => _LocationAcquireState();
}

class _LocationAcquireState extends State<LocationAcquire> {
  _LocationEntryMode _mode = _LocationEntryMode.gps;
  bool _isGPSLocationLoading = false;
  bool _gpsPermissionDeniedForever = false;
  String? _gpsErrorMessage;

  final _addressController = TextEditingController();
  final _latController = TextEditingController();
  final _lonController = TextEditingController();
  final _labelController = TextEditingController();
  bool _isGeocodingAddress = false;
  String? _customError;

  @override
  void dispose() {
    _addressController.dispose();
    _latController.dispose();
    _lonController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _commitLocation(
    BuildContext context, {
    required double latitude,
    required double longitude,
    String? displayName,
  }) async {
    await context.read<LocationQiblaPrayerDataCubit>().saveLocationData(
      LatLon(latitude: latitude, longitude: longitude),
      save: true,
      displayName: displayName,
    );
    if (!context.mounted) return;
    if (widget.backToPage) {
      Navigator.pop(context);
    }
  }

  Future<void> _handleGpsTap(BuildContext context, AppLocalizations l10n) async {
    if (_isGPSLocationLoading) return;
    setState(() {
      _mode = _LocationEntryMode.gps;
      _isGPSLocationLoading = true;
      _gpsPermissionDeniedForever = false;
      _gpsErrorMessage = null;
    });

    try {
      bool isServiceAvailable =
          await FossLocationService.isLocationServiceEnabled();
      if (!isServiceAvailable) {
        Fluttertoast.showToast(msg: l10n.pleaseEnableLocationService);
        await FossLocationService.openLocationSettings();
        isServiceAvailable =
            await FossLocationService.isLocationServiceEnabled();
        if (!isServiceAvailable) {
          if (mounted) {
            setState(() {
              _isGPSLocationLoading = false;
              _gpsErrorMessage = l10n.pleaseEnableLocationService;
            });
          }
          return;
        }
      }

      FossLocationPermission permission =
          await FossLocationService.checkPermission();
      if (permission == FossLocationPermission.denied) {
        permission = await FossLocationService.requestPermission();
      }

      if (permission == FossLocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _isGPSLocationLoading = false;
            _gpsPermissionDeniedForever = true;
          });
        }
        return;
      }

      if (permission == FossLocationPermission.whileInUse ||
          permission == FossLocationPermission.always) {
        FossPosition? position;
        try {
          position = await FossLocationService.getCurrentPosition().timeout(
            const Duration(seconds: 15),
          );
        } catch (_) {
          position = null;
        }

        if (position == null) {
          if (mounted) {
            setState(() {
              _isGPSLocationLoading = false;
              _gpsErrorMessage = l10n.pleaseEnableLocationService;
            });
          }
          return;
        }

        if (!context.mounted) return;
        await _commitLocation(
          context,
          latitude: position.latitude,
          longitude: position.longitude,
        );
        if (mounted) {
          setState(() {
            _isGPSLocationLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isGPSLocationLoading = false;
          });
        }
      }
    } catch (e) {
      log("GPS location error: $e");
      if (mounted) {
        setState(() {
          _isGPSLocationLoading = false;
          _gpsErrorMessage = l10n.pleaseEnableLocationService;
        });
      }
    }
  }

  Future<void> _lookupAddress(AppLocalizations l10n) async {
    final query = _addressController.text.trim();
    if (query.isEmpty || _isGeocodingAddress) return;
    setState(() {
      _isGeocodingAddress = true;
      _customError = null;
    });
    try {
      final results = await Geocoding().locationFromAddress(query);
      if (results.isNotEmpty && mounted) {
        final first = results.first;
        setState(() {
          _latController.text = first.latitude.toStringAsFixed(5);
          _lonController.text = first.longitude.toStringAsFixed(5);
          if (_labelController.text.trim().isEmpty) {
            _labelController.text = query;
          }
          _isGeocodingAddress = false;
        });
      } else if (mounted) {
        setState(() {
          _isGeocodingAddress = false;
          _customError = l10n.noCalculationMethodWithLocationData;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isGeocodingAddress = false;
          _customError = l10n.noCalculationMethodWithLocationData;
        });
      }
    }
  }

  Future<void> _submitCustomCoordinates(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final lat = double.tryParse(_latController.text.trim());
    final lon = double.tryParse(_lonController.text.trim());
    if (lat == null || lat < -90 || lat > 90) {
      setState(() => _customError = l10n.invalidLatitudeError);
      return;
    }
    if (lon == null || lon < -180 || lon > 180) {
      setState(() => _customError = l10n.invalidLongitudeError);
      return;
    }
    setState(() => _customError = null);
    final label = _labelController.text.trim();
    await _commitLocation(
      context,
      latitude: lat,
      longitude: lon,
      displayName: label.isNotEmpty ? label : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeState = context.watch<ThemeCubit>().state;
    final isDark = Theme.brightnessOf(context) == Brightness.dark;
    final isLinux = platformOwn == PlatformOwn.isLinux;
    if (isLinux && _mode == _LocationEntryMode.gps) {
      _mode = _LocationEntryMode.manual;
    }

    return BlocProvider(
      create: (_) {
        final cubit = ManualLocationSelectionCubit()..preloadLocalIfAvailable();
        if (isLinux) {
          cubit.loadData(context);
        }
        return cubit;
      },
      child: Builder(
        builder: (innerContext) {
          return Scaffold(
            appBar: widget.backToPage
                ? AppBar(
                    title: Text(
                      l10n.selectLocation,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    centerTitle: true,
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                  )
                : null,
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.backToPage)
                          _buildCurrentLocationBanner(
                            innerContext,
                            themeState,
                            isDark,
                            l10n,
                          ),
                        Text(
                          l10n.getPrayerTimesAndQibla,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Gap(8),
                        Text(
                          l10n.getPrayerTimesAndQiblaDescription,
                          style: TextStyle(
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Gap(24),

                        if (!isLinux) ...[
                          _buildAllowLocationCard(
                            innerContext,
                            themeState,
                            isDark,
                            l10n,
                          ),
                          const Gap(14),
                        ],

                        _buildManualLocationCard(
                          innerContext,
                          themeState,
                          isDark,
                          l10n,
                        ),
                        const Gap(14),
                        _buildCustomCoordinatesCard(
                          innerContext,
                          themeState,
                          isDark,
                          l10n,
                        ),
                        const Gap(20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCurrentLocationBanner(
    BuildContext context,
    ThemeState themeState,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return BlocBuilder<
      LocationQiblaPrayerDataCubit,
      LocationQiblaPrayerDataState
    >(
      builder: (context, locationState) {
        final latLon = locationState.latLon;
        if (latLon == null) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: themeState.primary.withValues(alpha: 0.55),
                    width: 3,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        FluentIcons.location_16_regular,
                        color: themeState.primary,
                        size: 14,
                      ),
                      const Gap(6),
                      Text(
                        l10n.selectedLocation,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const Gap(4),
                  FutureBuilder<String>(
                    future: locationName(context, latLon),
                    builder: (context, snapshot) {
                      final coordFmt = NumberFormat("0.00", l10n.localeName);
                      final fallbackCoords =
                          "${coordFmt.format(latLon.latitude)}°, ${coordFmt.format(latLon.longitude)}°";
                      final text = (snapshot.data?.trim().isNotEmpty ?? false)
                          ? snapshot.data!
                          : fallbackCoords;
                      return Text(
                        text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                  const Gap(2),
                  Builder(
                    builder: (context) {
                      final coordFmt = NumberFormat("0.00", l10n.localeName);
                      return Text(
                        "${coordFmt.format(latLon.latitude)}°, ${coordFmt.format(latLon.longitude)}°"
                        "${locationState.kaabaAngle != null ? " • ${l10n.qibla}: ${localizedNumber(context, locationState.kaabaAngle!.round())}°" : ""}",
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            Divider(
              height: 28,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.grey.shade200,
            ),
          ],
        );
      },
    );
  }

  Widget _buildAllowLocationCard(
    BuildContext context,
    ThemeState themeState,
    bool isDark,
    AppLocalizations l10n,
  ) {
    final isSelected = _mode == _LocationEntryMode.gps;
    return InkWell(
      onTap: () => _handleGpsTap(context, l10n),
      borderRadius: BorderRadius.circular(roundedRadius),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected
              ? themeState.primaryShade200.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(roundedRadius),
          border: Border.all(
            color: isSelected
                ? themeState.primaryShade200
                : themeState.mutedGray,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _isGPSLocationLoading
                    ? SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: themeState.primary,
                        ),
                      )
                    : Icon(Icons.gps_fixed, color: themeState.primary),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.allowLocation,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const Gap(4),
                      Text(
                        l10n.allowLocationDescription,
                        style: TextStyle(color: Theme.of(context).hintColor),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle, color: themeState.primary),
              ],
            ),
            if (_gpsPermissionDeniedForever) ...[
              const Gap(12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.pleaseEnableLocationService,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? Colors.amber.shade300
                            : Colors.amber.shade900,
                      ),
                    ),
                  ),
                  const Gap(8),
                  FilledButton.tonal(
                    onPressed: () => FossLocationService.openAppSettingsPage(),
                    child: Text(l10n.goToSettings),
                  ),
                ],
              ),
            ] else if (_gpsErrorMessage != null) ...[
              const Gap(10),
              Text(
                _gpsErrorMessage!,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildManualLocationCard(
    BuildContext context,
    ThemeState themeState,
    bool isDark,
    AppLocalizations l10n,
  ) {
    final isSelected = _mode == _LocationEntryMode.manual;
    return BlocBuilder<
      ManualLocationSelectionCubit,
      ManualLocationSelectionState
    >(
      builder: (context, state) {
        return InkWell(
          onTap: () {
            setState(() {
              _mode = _LocationEntryMode.manual;
            });
            context.read<ManualLocationSelectionCubit>().loadData(context);
          },
          borderRadius: BorderRadius.circular(roundedRadius),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isSelected
                  ? themeState.primaryShade200.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(roundedRadius),
              border: Border.all(
                color: isSelected
                    ? themeState.primaryShade200
                    : themeState.mutedGray,
              ),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.public_rounded,
                      color: themeState.primary,
                    ),
                    const Gap(14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.manualLocation,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const Gap(4),
                          Text(
                            l10n.manualLocationDescription,
                            style: TextStyle(
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(Icons.check_circle, color: themeState.primary),
                  ],
                ),
                if (isSelected) ...[
                  const Gap(18),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).scaffoldBackgroundColor.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(roundedRadius),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (state.isLoading)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: Column(
                                children: [
                                  const CircularProgressIndicator(),
                                  if (state.isDownloading) ...[
                                    const Gap(10),
                                    Text(
                                      l10n.downloadingLocationResources,
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          )
                        else if (state.isError)
                          Center(
                            child: TextButton.icon(
                              onPressed: () {
                                context
                                    .read<ManualLocationSelectionCubit>()
                                    .loadData(context);
                              },
                              icon: const Icon(Icons.refresh),
                              label: Text(l10n.retry),
                            ),
                          )
                        else ...[
                          // Quick Global Search across all countries & cities
                          InkWell(
                            onTap: () => _showGlobalCitySearch(context),
                            borderRadius: BorderRadius.circular(roundedRadius),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: themeState.primary.withValues(
                                  alpha: isDark ? 0.14 : 0.06,
                                ),
                                borderRadius: BorderRadius.circular(
                                  roundedRadius,
                                ),
                                border: Border.all(
                                  color: themeState.primary.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.search,
                                    size: 18,
                                    color: themeState.primary,
                                  ),
                                  const Gap(10),
                                  Expanded(
                                    child: Text(
                                      l10n.searchForACity,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: themeState.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Gap(14),
                          Text(
                            l10n.selectLocation,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const Gap(10),
                          _buildDropdownField(
                            context: context,
                            label: state.country ?? l10n.selectCountry,
                            isPlaceholder: state.country == null,
                            onTap: () => _showCountrySelection(context),
                          ),
                          if (state.country != null &&
                              state.divisions.length > 1) ...[
                            const Gap(10),
                            _buildDropdownField(
                              context: context,
                              label:
                                  state.division ??
                                  "${l10n.searchAll} (${localizedNumber(context, state.divisions.length)})",
                              isPlaceholder: state.division == null,
                              onTap: () => _showDivisionSelection(context),
                            ),
                          ],
                          const Gap(10),
                          _buildDropdownField(
                            context: context,
                            label: state.city ?? l10n.selectCity,
                            isPlaceholder: state.city == null,
                            enabled: state.country != null,
                            onTap: () => _showCitySelection(context),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCustomCoordinatesCard(
    BuildContext context,
    ThemeState themeState,
    bool isDark,
    AppLocalizations l10n,
  ) {
    final isSelected = _mode == _LocationEntryMode.custom;
    return InkWell(
      onTap: () {
        setState(() {
          _mode = _LocationEntryMode.custom;
        });
      },
      borderRadius: BorderRadius.circular(roundedRadius),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected
              ? themeState.primaryShade200.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(roundedRadius),
          border: Border.all(
            color: isSelected
                ? themeState.primaryShade200
                : themeState.mutedGray,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.edit_location_alt_outlined,
                  color: themeState.primary,
                ),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.customCoordinatesOrAddress,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const Gap(4),
                      Text(
                        l10n.customCoordinatesOrAddressDesc,
                        style: TextStyle(color: Theme.of(context).hintColor),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle, color: themeState.primary),
              ],
            ),
            if (isSelected) ...[
              const Gap(16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _addressController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _lookupAddress(l10n),
                      decoration: InputDecoration(
                        hintText: l10n.addressOrTownHint,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const Gap(8),
                  FilledButton.tonal(
                    onPressed: _isGeocodingAddress
                        ? null
                        : () => _lookupAddress(l10n),
                    child: _isGeocodingAddress
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.search),
                  ),
                ],
              ),
              const Gap(10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _latController,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.latitudeRangeLabel,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: TextField(
                      controller: _lonController,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.longitudeRangeLabel,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(10),
              TextField(
                controller: _labelController,
                decoration: InputDecoration(
                  labelText: l10n.location.replaceAll(":", ""),
                  hintText: l10n.optionalCityLabelHint,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              if (_customError != null) ...[
                const Gap(8),
                Text(
                  _customError!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              const Gap(12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _submitCustomCoordinates(context, l10n),
                  style: FilledButton.styleFrom(
                    backgroundColor: themeState.primary,
                  ),
                  child: Text(l10n.save),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required BuildContext context,
    required String label,
    required VoidCallback onTap,
    bool enabled = true,
    bool isPlaceholder = false,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(roundedRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: context.read<ThemeCubit>().state.mutedGray,
          ),
          borderRadius: BorderRadius.circular(roundedRadius),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: (!enabled || isPlaceholder)
                      ? Theme.of(context).hintColor
                      : null,
                  fontWeight: isPlaceholder ? FontWeight.normal : FontWeight.w600,
                ),
              ),
            ),
            const Gap(8),
            Icon(
              Icons.keyboard_arrow_down,
              color: enabled ? null : Theme.of(context).hintColor,
            ),
          ],
        ),
      ),
    );
  }

  void _showGlobalCitySearch(BuildContext parentContext) {
    final cubit = parentContext.read<ManualLocationSelectionCubit>();
    final l10n = AppLocalizations.of(parentContext);
    final themeState = parentContext.read<ThemeCubit>().state;

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Theme.of(parentContext).scaffoldBackgroundColor,
      useSafeArea: true,
      builder: (sheetContext) {
        return _GlobalCitySearchSheet(
          title: l10n.selectCity,
          hint: l10n.searchForACity,
          cubit: cubit,
          themeState: themeState,
          onSelected: (entry) async {
            cubit.selectCityEntry(entry);
            Navigator.pop(sheetContext);
            await _commitLocation(
              parentContext,
              latitude: entry.latitude,
              longitude: entry.longitude,
              displayName: entry.fullDisplayName,
            );
          },
        );
      },
    );
  }

  void _showCountrySelection(BuildContext parentContext) {
    final cubit = parentContext.read<ManualLocationSelectionCubit>();
    final l10n = AppLocalizations.of(parentContext);
    final themeState = parentContext.read<ThemeCubit>().state;

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Theme.of(parentContext).scaffoldBackgroundColor,
      useSafeArea: true,
      builder: (context) {
        return _SelectionList<String>(
          title: l10n.selectCountry,
          hint: l10n.searchForACountry,
          items: cubit.state.countries,
          labelBuilder: (item) => item,
          selectedItem: cubit.state.country,
          themeState: themeState,
          onSelected: (selected) {
            cubit.selectCountry(selected);
            Navigator.pop(context);
          },
        );
      },
    );
  }

  void _showDivisionSelection(BuildContext parentContext) {
    final cubit = parentContext.read<ManualLocationSelectionCubit>();
    final l10n = AppLocalizations.of(parentContext);
    final themeState = parentContext.read<ThemeCubit>().state;
    final items = <String?>[null, ...cubit.state.divisions];

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Theme.of(parentContext).scaffoldBackgroundColor,
      useSafeArea: true,
      builder: (context) {
        return _SelectionList<String?>(
          title: l10n.selectLocation,
          hint: l10n.search,
          items: items,
          labelBuilder: (item) => item ?? l10n.searchAll,
          selectedItem: cubit.state.division,
          themeState: themeState,
          onSelected: (selected) {
            cubit.selectDivision(selected);
            Navigator.pop(context);
          },
        );
      },
    );
  }

  void _showCitySelection(BuildContext parentContext) {
    final cubit = parentContext.read<ManualLocationSelectionCubit>();
    final l10n = AppLocalizations.of(parentContext);
    final themeState = parentContext.read<ThemeCubit>().state;

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Theme.of(parentContext).scaffoldBackgroundColor,
      useSafeArea: true,
      builder: (sheetContext) {
        return _SelectionList<CityEntry>(
          title: l10n.selectCity,
          hint: l10n.searchForACity,
          items: cubit.state.cityList,
          labelBuilder: (entry) => entry.city,
          subtitleBuilder: (entry) =>
              entry.division.isNotEmpty ? entry.division : null,
          selectedItem: cubit.state.selectedCity,
          themeState: themeState,
          onSelected: (entry) async {
            cubit.selectCityEntry(entry);
            Navigator.pop(sheetContext);
            await _commitLocation(
              parentContext,
              latitude: entry.latitude,
              longitude: entry.longitude,
              displayName: entry.fullDisplayName,
            );
          },
        );
      },
    );
  }
}

class _SelectionList<T> extends StatefulWidget {
  final String title;
  final String hint;
  final List<T> items;
  final String Function(T) labelBuilder;
  final String? Function(T)? subtitleBuilder;
  final T? selectedItem;
  final ThemeState themeState;
  final ValueChanged<T> onSelected;

  const _SelectionList({
    required this.title,
    required this.hint,
    required this.items,
    required this.labelBuilder,
    this.subtitleBuilder,
    this.selectedItem,
    required this.themeState,
    required this.onSelected,
  });

  @override
  State<_SelectionList<T>> createState() => _SelectionListState<T>();
}

class _SelectionListState<T> extends State<_SelectionList<T>> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchQuery.toLowerCase().trim();
    final filteredItems = q.isEmpty
        ? widget.items
        : widget.items.where((item) {
            final label = widget.labelBuilder(item).toLowerCase();
            final sub = widget.subtitleBuilder?.call(item)?.toLowerCase() ?? "";
            return label.contains(q) || sub.contains(q);
          }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
              const Gap(12),
              Expanded(
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: SearchBar(
            controller: _searchController,
            hintText: widget.hint,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            elevation: const WidgetStatePropertyAll(0),
            leading: const Icon(Icons.search),
            trailing: [
              if (_searchQuery.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = "");
                  },
                ),
            ],
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(roundedRadius),
                side: BorderSide(color: widget.themeState.mutedGray),
              ),
            ),
            backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          ),
        ),
        const Gap(10),
        Expanded(
          child: filteredItems.isEmpty
              ? Center(
                  child: Text(
                    AppLocalizations.of(context).noResultsFound,
                    style: TextStyle(color: Theme.of(context).hintColor),
                  ),
                )
              : ListView.builder(
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    final label = widget.labelBuilder(item);
                    final subtitle = widget.subtitleBuilder?.call(item);
                    final isSelected = item == widget.selectedItem;

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 26,
                      ),
                      title: Text(
                        label,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      subtitle: subtitle != null ? Text(subtitle) : null,
                      trailing: isSelected
                          ? Icon(Icons.check, color: widget.themeState.primary)
                          : null,
                      onTap: () => widget.onSelected(item),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _GlobalCitySearchSheet extends StatefulWidget {
  final String title;
  final String hint;
  final ManualLocationSelectionCubit cubit;
  final ThemeState themeState;
  final ValueChanged<CityEntry> onSelected;

  const _GlobalCitySearchSheet({
    required this.title,
    required this.hint,
    required this.cubit,
    required this.themeState,
    required this.onSelected,
  });

  @override
  State<_GlobalCitySearchSheet> createState() => _GlobalCitySearchSheetState();
}

class _GlobalCitySearchSheetState extends State<_GlobalCitySearchSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = "";

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = widget.cubit.searchGlobalCities(_query);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
              const Gap(12),
              Expanded(
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: SearchBar(
            controller: _controller,
            hintText: widget.hint,
            autoFocus: true,
            onChanged: (value) {
              setState(() => _query = value);
            },
            elevation: const WidgetStatePropertyAll(0),
            leading: const Icon(Icons.search),
            trailing: [
              if (_query.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    setState(() => _query = "");
                  },
                ),
            ],
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(roundedRadius),
                side: BorderSide(color: widget.themeState.mutedGray),
              ),
            ),
            backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          ),
        ),
        const Gap(10),
        Expanded(
          child: results.isEmpty
              ? Center(
                  child: Text(
                    AppLocalizations.of(context).noResultsFound,
                    style: TextStyle(color: Theme.of(context).hintColor),
                  ),
                )
              : ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final entry = results[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 26,
                      ),
                      title: Text(
                        entry.city,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(entry.subtitleLabel),
                      onTap: () => widget.onSelected(entry),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
