import "dart:async";
import "dart:io";

import "package:adhan_dart/adhan_dart.dart";
import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/core/audio/audio_session_coordinator.dart";
import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/core/utils/navigator_key.dart";
import "package:al_quran_v3/src/core/utils/number_localization.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/background_notification_scheduler.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/ringtone_service.dart";
import "package:al_quran_v3/src/features/prayer_time/presentation/helpers/prayer_time_helper.dart";
import "package:awesome_notifications/awesome_notifications.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:hive_ce/hive.dart";
import "package:intl/intl.dart";
import "package:material_ui/material_ui.dart";
import "package:wakelock_plus/wakelock_plus.dart";

bool _isPrayerAlarmScreenOpen = false;
VoidCallback? _activeAlarmScreenCloseCallback;

/// Closes the currently active [PrayerAlarmScreen] if one is open
/// (e.g. when the user taps Dismiss or Snooze from the notification shade).
void dismissActivePrayerAlarmScreen() {
  _activeAlarmScreenCloseCallback?.call();
}

void navigateToPrayerAlarmScreen(
  Prayer prayer,
  DateTime scheduledTime,
  int notificationId,
) {
  if (_isPrayerAlarmScreenOpen) return;
  final nav = navigatorKey.currentState;
  if (nav == null) return;

  _isPrayerAlarmScreenOpen = true;
  nav
      .push(
        MaterialPageRoute(
          builder: (context) => PrayerAlarmScreen(
            prayer: prayer,
            scheduledTime: scheduledTime,
            notificationId: notificationId,
          ),
        ),
      )
      .whenComplete(() {
        _isPrayerAlarmScreenOpen = false;
      });
}

class PrayerAlarmScreen extends StatefulWidget {
  final Prayer prayer;
  final DateTime scheduledTime;
  final int notificationId;

  const PrayerAlarmScreen({
    super.key,
    required this.prayer,
    required this.scheduledTime,
    required this.notificationId,
  });

  @override
  State<PrayerAlarmScreen> createState() => _PrayerAlarmScreenState();
}

class _PrayerAlarmScreenState extends State<PrayerAlarmScreen>
    with SingleTickerProviderStateMixin {
  late Timer _clockTimer;
  Timer? _safetySilenceTimer;
  late DateTime _currentTime;
  late AnimationController _pulseController;
  int _selectedSnoozeMinutes = 10;
  double _slideProgress = 0.0;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _isPrayerAlarmScreenOpen = true;
    _activeAlarmScreenCloseCallback = _closeFromExternalAction;

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    // Keep screen awake while alarm screen is visible
    if (!Platform.environment.containsKey("FLUTTER_TEST")) {
      try {
        WakelockPlus.enable().catchError((_) {});
      } catch (_) {}
    }

    // Replace notification channel sound with silent ongoing notification and
    // start single looping alarm audio via RingtoneService.
    _startAlarmAudio();
  }

  void _closeFromExternalAction() {
    if (_isClosing || !mounted) return;
    _isClosing = true;
    _safetySilenceTimer?.cancel();
    Navigator.of(context).maybePop();
  }

  Future<void> _startAlarmAudio() async {
    if (Platform.environment.containsKey("FLUTTER_TEST")) return;
    try {
      await ReminderScheduler.init();

      // Silence the ringing notification channel immediately so only
      // RingtoneService plays — preventing double overlapping audio.
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        await ReminderScheduler.replaceWithSilentOngoingAlarmNotification(
          id: widget.notificationId,
          prayer: widget.prayer,
          scheduledTime: widget.scheduledTime,
        );
      }

      final inCall = await RingtoneService.isInCall();
      if (inCall) return; // Prevent playing over active or incoming calls

      try {
        if (getIt.isRegistered<AudioSessionCoordinator>()) {
          await getIt<AudioSessionCoordinator>().releaseCurrentOwner();
        }
      } catch (_) {}

      final soundType = ReminderScheduler.getSelectedRingtoneType();
      final soundUri = ReminderScheduler.getSelectedRingtoneUri();
      final enforce = ReminderScheduler.getEnforceAlarmSound();
      final volume = enforce ? ReminderScheduler.getSoundVolume() : 1.0;

      final uriToPlay = soundType == "adhan"
          ? "resource://raw/adhan"
          : (soundType == "default_sound"
                ? "resource://raw/notification_sound"
                : (soundUri ?? soundType));

      await RingtoneService.playRingtone(
        uriToPlay,
        isAlarm: true,
        loop: true,
        volume: volume,
        enforceVolume: enforce,
      );

      // Auto-silence safety timer after 5 minutes to protect battery & restore stream volume
      _safetySilenceTimer?.cancel();
      _safetySilenceTimer = Timer(const Duration(minutes: 5), () {
        RingtoneService.stopRingtone();
      });
    } catch (e) {
      debugPrint("Error starting alarm audio: $e");
    }
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _safetySilenceTimer?.cancel();
    _pulseController.dispose();
    if (identical(_activeAlarmScreenCloseCallback, _closeFromExternalAction)) {
      _activeAlarmScreenCloseCallback = null;
    }
    _isPrayerAlarmScreenOpen = false;
    if (!Platform.environment.containsKey("FLUTTER_TEST")) {
      try {
        final keepGlobalWakeLock =
            Hive.isBoxOpen("user") &&
            Hive.box("user").get("keep_wake_lock", defaultValue: false) == true;
        if (!keepGlobalWakeLock) {
          WakelockPlus.disable().catchError((_) {});
        }
        RingtoneService.stopRingtone();
      } catch (_) {}
    }
    super.dispose();
  }

  Future<void> _dismissAlarm() async {
    if (_isClosing) return;
    _isClosing = true;
    HapticFeedback.mediumImpact();
    _safetySilenceTimer?.cancel();
    try {
      await RingtoneService.stopRingtone();
      await AwesomeNotifications().cancel(widget.notificationId);
    } catch (_) {}
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _snoozeAlarm() async {
    if (_isClosing) return;
    _isClosing = true;
    HapticFeedback.lightImpact();
    _safetySilenceTimer?.cancel();
    try {
      await RingtoneService.stopRingtone();
      await AwesomeNotifications().cancel(widget.notificationId);
      await ReminderScheduler.snoozePrayerAlarm(
        widget.prayer,
        minutes: _selectedSnoozeMinutes,
      );
    } catch (_) {}
    if (mounted) {
      final l10n = AppLocalizations.of(context);
      final snoozeText = _selectedSnoozeMinutes == 10
          ? l10n.snoozed10Min
          : "${l10n.snooze}: ${localizedNumber(context, _selectedSnoozeMinutes)} ${l10n.minutes.toLowerCase()}";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(snoozeText),
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  List<Color> _getThemeGradient() {
    switch (widget.prayer) {
      case Prayer.fajr:
        return const [
          Color(0xFF070B19),
          Color(0xFF0F1A34),
          Color(0xFF1E284E),
          Color(0xFF2D234A),
        ];
      case Prayer.sunrise:
        return const [
          Color(0xFF1E1408),
          Color(0xFF38230D),
          Color(0xFF5E3A14),
          Color(0xFF8C531B),
        ];
      case Prayer.dhuhr:
        return const [
          Color(0xFF081C2E),
          Color(0xFF0F314D),
          Color(0xFF134E6F),
          Color(0xFF1F6E8C),
        ];
      case Prayer.asr:
        return const [
          Color(0xFF21140A),
          Color(0xFF3E2310),
          Color(0xFF633718),
          Color(0xFF8B4D20),
        ];
      case Prayer.maghrib:
        return const [
          Color(0xFF1B0C1E),
          Color(0xFF33143A),
          Color(0xFF521C4A),
          Color(0xFF6E2346),
        ];
      case Prayer.isha:
        return const [
          Color(0xFF050814),
          Color(0xFF0B1124),
          Color(0xFF121B38),
          Color(0xFF1A264D),
        ];
      default:
        return const [Color(0xFF0B1424), Color(0xFF13223D), Color(0xFF1E355B)];
    }
  }

  Color _getAccentColor() {
    switch (widget.prayer) {
      case Prayer.fajr:
        return const Color(0xFF818CF8);
      case Prayer.sunrise:
        return const Color(0xFFFBBF24);
      case Prayer.dhuhr:
        return const Color(0xFF38BDF8);
      case Prayer.asr:
        return const Color(0xFFFB923C);
      case Prayer.maghrib:
        return const Color(0xFFF472B6);
      case Prayer.isha:
        return const Color(0xFFA78BFA);
      default:
        return const Color(0xFF38BDF8);
    }
  }

  String _getIslamicQuote() {
    if (widget.prayer == Prayer.fajr) {
      return "الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ\nPrayer is better than sleep";
    }
    return "إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَوْقُوتًا\nIndeed, prayer is a prescribed duty at appointed times";
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gradient = _getThemeGradient();
    final accentColor = _getAccentColor();
    final prayerName =
        PrayerTimeHelper.localizedPrayerName(context, widget.prayer) ??
        widget.prayer.name;
    final arabicName = PrayerTimeHelper.arabicPrayerName(widget.prayer);
    final formattedTime = DateFormat("hh:mm", l10n.localeName).format(_currentTime);
    final formattedSeconds = localizedNumber(
      context,
      _currentTime.second,
    ).padLeft(2, localizedNumber(context, 0));
    final amPm = DateFormat("a", l10n.localeName).format(_currentTime);
    final scheduledStr = DateFormat.jm(
      l10n.localeName,
    ).format(widget.scheduledTime.toLocal());

    return PopScope(
      canPop: _isClosing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("${l10n.stopAlarm} / ${l10n.snooze}"),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: gradient.first,
        ),
        child: Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradient,
              ),
            ),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bool isCompact = constraints.maxHeight < 620;
                  final double archSize = isCompact ? 96.0 : 144.0;
                  final double clockFontSize = isCompact ? 50.0 : 64.0;
                  final double slideTrackWidth =
                      (constraints.maxWidth - 48).clamp(200.0, 520.0);

                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: isCompact ? 12 : 20,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              children: [
                                // Top Status Pill
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.15,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.alarm,
                                        color: accentColor,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        l10n.fullScreenAlarmModeTitle
                                            .toUpperCase(),
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.9,
                                          ),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                SizedBox(height: isCompact ? 10 : 18),

                                // Mosque Dome Arch Illustration with Pulsing Celestial Halo
                                AnimatedBuilder(
                                  animation: _pulseController,
                                  builder: (context, child) {
                                    return CustomPaint(
                                      size: Size(archSize, archSize),
                                      painter: MosqueArchPainter(
                                        accentColor: accentColor,
                                        pulseValue: _pulseController.value,
                                      ),
                                    );
                                  },
                                ),

                                SizedBox(height: isCompact ? 8 : 16),

                                // Arabic Prayer Name
                                Text(
                                      arabicName,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isCompact ? 30 : 38,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.5,
                                        shadows: const [
                                          Shadow(
                                            color: Colors.black45,
                                            blurRadius: 10,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                    )
                                    .animate()
                                    .fadeIn(duration: 400.ms)
                                    .slideY(begin: 0.15, end: 0),

                                const SizedBox(height: 4),

                                // Localized Prayer Name
                                Text(
                                  prayerName,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: isCompact ? 17 : 19,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                // Scheduled for
                                Text(
                                  l10n.actualTime(scheduledStr),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),

                            Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: isCompact ? 10 : 16,
                              ),
                              child: Column(
                                children: [
                                  // Live Digital Clock
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        formattedTime,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: clockFontSize,
                                          fontWeight: FontWeight.w200,
                                          letterSpacing: 2,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            amPm,
                                            style: TextStyle(
                                              color: accentColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            formattedSeconds,
                                            style: TextStyle(
                                              color: Colors.white.withValues(
                                                alpha: 0.5,
                                              ),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: isCompact ? 10 : 14),

                                  // Islamic Quote / Hadith
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.08,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      _getIslamicQuote(),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.78,
                                        ),
                                        fontSize: 12,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: slideTrackWidth,
                              ),
                              child: Column(
                                children: [
                                  // Slide-to-Dismiss Stop Control (prevents accidental sleepy taps)
                                  _buildSlideToDismissControl(
                                    l10n,
                                    trackWidth: slideTrackWidth,
                                  ),

                                  const SizedBox(height: 12),

                                  // Snooze Duration Selector Chips (5m / 10m / 15m)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [5, 10, 15].map((mins) {
                                      final isSelected =
                                          _selectedSnoozeMinutes == mins;
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        child: ChoiceChip(
                                          label: Text(
                                            "${localizedNumber(context, mins)}m",
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: isSelected
                                                  ? FontWeight.bold
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? Colors.white
                                                  : Colors.white70,
                                            ),
                                          ),
                                          selected: isSelected,
                                          selectedColor: accentColor.withValues(
                                            alpha: 0.45,
                                          ),
                                          backgroundColor: Colors.white
                                              .withValues(alpha: 0.08),
                                          side: BorderSide(
                                            color: isSelected
                                                ? accentColor
                                                : Colors.white24,
                                          ),
                                          showCheckmark: false,
                                          onSelected: (_) {
                                            setState(
                                              () =>
                                                  _selectedSnoozeMinutes = mins,
                                            );
                                          },
                                        ),
                                      );
                                    }).toList(),
                                  ),

                                  const SizedBox(height: 8),

                                  // Snooze Button
                                  SizedBox(
                                    width: double.infinity,
                                    height: 48,
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        backgroundColor: Colors.white
                                            .withValues(alpha: 0.08),
                                        side: BorderSide(
                                          color: Colors.white.withValues(
                                            alpha: 0.25,
                                          ),
                                          width: 1.2,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),
                                      ),
                                      onPressed: _snoozeAlarm,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            FluentIcons.snooze_24_regular,
                                            size: 18,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            "${l10n.snooze} (${localizedNumber(context, _selectedSnoozeMinutes)}m)",
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlideToDismissControl(
    AppLocalizations l10n, {
    required double trackWidth,
  }) {
    const double trackHeight = 60.0;
    const double knobSize = 52.0;
    final double maxDrag = (trackWidth - knobSize - 8).clamp(40.0, 600.0);
    final double knobOffset = 4.0 + (_slideProgress * maxDrag);

    return Semantics(
      button: true,
      label: l10n.stopAlarm,
      onTap: _dismissAlarm,
      child: Container(
        width: trackWidth,
        height: trackHeight,
        decoration: BoxDecoration(
          color: const Color(0xFFE11D48).withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: const Color(0xFFE11D48).withValues(alpha: 0.65),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE11D48).withValues(alpha: 0.25),
              blurRadius: 12,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Track fill progress
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: knobOffset + knobSize / 2,
                height: trackHeight,
                decoration: BoxDecoration(
                  color: const Color(0xFFE11D48).withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(32),
                ),
              ),
            ),

            // Centered Prompt Text
            Opacity(
              opacity: (1.0 - _slideProgress * 1.4).clamp(0.0, 1.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 28),
                  Text(
                    l10n.stopAlarm,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.keyboard_double_arrow_right_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                ],
              ),
            ),

            // Draggable Knob
            Positioned(
              left: knobOffset,
              top: 4,
              child: GestureDetector(
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    _slideProgress =
                        (_slideProgress + (details.delta.dx / maxDrag)).clamp(
                          0.0,
                          1.0,
                        );
                  });
                },
                onHorizontalDragEnd: (_) {
                  if (_slideProgress >= 0.78) {
                    setState(() => _slideProgress = 1.0);
                    _dismissAlarm();
                  } else {
                    setState(() => _slideProgress = 0.0);
                  }
                },
                child: Container(
                  width: knobSize,
                  height: knobSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE11D48),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    FluentIcons.dismiss_24_filled,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MosqueArchPainter extends CustomPainter {
  final Color accentColor;
  final double pulseValue;

  const MosqueArchPainter({
    required this.accentColor,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // 1. Soft radial ambient glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: 0.35 + 0.15 * pulseValue),
          accentColor.withValues(alpha: 0.12 * pulseValue),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: w * 0.55));
    canvas.drawCircle(center, w * 0.55, glowPaint);

    // 2. Circular celestial background disc
    final discPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF16203D), Color(0xFF090D1A)],
      ).createShader(Rect.fromCircle(center: center, radius: w * 0.42));
    canvas.drawCircle(center, w * 0.42, discPaint);

    // Border ring around disc
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18 + 0.1 * pulseValue)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, w * 0.42, ringPaint);

    // 3. Crescent Moon inside disk
    final moonCenter = Offset(w * 0.5, h * 0.28);
    final moonRadius = w * 0.10;
    final moonPath = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: moonRadius));
    final moonCut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            moonCenter.dx + moonRadius * 0.35,
            moonCenter.dy - moonRadius * 0.2,
          ),
          radius: moonRadius * 0.85,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, moonPath, moonCut);
    final crescentPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    canvas.drawPath(crescent, crescentPaint);

    // 4. Mosque silhouette (base, minarets, central dome)
    final silhouettePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..style = PaintingStyle.fill;

    final mosquePath = Path();
    final baseY = h * 0.76;

    // Base ground line
    mosquePath.moveTo(w * 0.18, baseY);

    // Left Minaret
    mosquePath.lineTo(w * 0.24, baseY);
    mosquePath.lineTo(w * 0.24, h * 0.44);
    mosquePath.lineTo(w * 0.22, h * 0.44);
    mosquePath.lineTo(w * 0.22, h * 0.42);
    mosquePath.lineTo(w * 0.255, h * 0.34); // Spire peak
    mosquePath.lineTo(w * 0.29, h * 0.42);
    mosquePath.lineTo(w * 0.29, h * 0.44);
    mosquePath.lineTo(w * 0.27, h * 0.44);
    mosquePath.lineTo(w * 0.27, baseY);

    // Left Wall
    mosquePath.lineTo(w * 0.34, baseY);
    mosquePath.lineTo(w * 0.34, h * 0.58);

    // Central Dome (onion / oriental dome)
    mosquePath.cubicTo(
      w * 0.34,
      h * 0.46,
      w * 0.42,
      h * 0.38,
      w * 0.50,
      h * 0.34, // Dome apex
    );
    mosquePath.cubicTo(
      w * 0.58,
      h * 0.38,
      w * 0.66,
      h * 0.46,
      w * 0.66,
      h * 0.58,
    );

    // Right Wall
    mosquePath.lineTo(w * 0.66, baseY);
    mosquePath.lineTo(w * 0.73, baseY);

    // Right Minaret
    mosquePath.lineTo(w * 0.73, h * 0.44);
    mosquePath.lineTo(w * 0.71, h * 0.44);
    mosquePath.lineTo(w * 0.71, h * 0.42);
    mosquePath.lineTo(w * 0.745, h * 0.34); // Spire peak
    mosquePath.lineTo(w * 0.78, h * 0.42);
    mosquePath.lineTo(w * 0.78, h * 0.44);
    mosquePath.lineTo(w * 0.76, h * 0.44);
    mosquePath.lineTo(w * 0.76, baseY);
    mosquePath.lineTo(w * 0.82, baseY);

    mosquePath.close();
    canvas.drawPath(mosquePath, silhouettePaint);

    // Central Arched Doorway (cutout)
    final doorPaint = Paint()
      ..color = const Color(0xFF0D1426)
      ..style = PaintingStyle.fill;
    final doorPath = Path()
      ..moveTo(w * 0.46, baseY)
      ..lineTo(w * 0.46, h * 0.66)
      ..arcToPoint(
        Offset(w * 0.54, h * 0.66),
        radius: Radius.circular(w * 0.04),
      )
      ..lineTo(w * 0.54, baseY)
      ..close();
    canvas.drawPath(doorPath, doorPaint);
  }

  @override
  bool shouldRepaint(covariant MosqueArchPainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue ||
        oldDelegate.accentColor != accentColor;
  }
}
