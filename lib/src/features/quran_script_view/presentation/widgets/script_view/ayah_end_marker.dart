import "dart:math" as math;

import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:intl/intl.dart" show NumberFormat;
import "package:material_ui/material_ui.dart";

/// Formats [ayahNumber] using the numeral system of [languageCode].
///
/// CLDR 48 in intl-0.20.3 uses Western digits for bare `"ar"`, so `"ar"` is
/// mapped to `"ar_EG"` to preserve Eastern Arabic-Indic digits (`١`, `٢`, `٣`)
/// for Arabic app users while keeping `"en"` (`1`, `2`, `3`), `"bn"` (`১`, `২`, `৩`),
/// `"fa"`/`"ps"` (`۱`, `۲`, `۳`), etc.
String formatLocalizedAyahNumber(int ayahNumber, String languageCode) {
  final normalized = languageCode.toLowerCase();
  final effectiveLocale = normalized == "ar" ? "ar_EG" : normalized;
  try {
    return NumberFormat.decimalPattern(effectiveLocale).format(ayahNumber);
  } catch (_) {
    return ayahNumber.toString();
  }
}

String _resolveLanguageCode(BuildContext context) {
  try {
    return BlocProvider.of<LanguageCubit>(
      context,
      listen: true,
    ).state.locale.languageCode;
  } catch (_) {
    return Localizations.maybeLocaleOf(context)?.languageCode ?? "en";
  }
}

Color? _tryReadThemePrimary(BuildContext context) {
  try {
    return BlocProvider.of<ThemeCubit>(context, listen: true).state.primary;
  } catch (_) {
    return null;
  }
}

/// Builds an inline [WidgetSpan] containing a calligraphic [AyahEndMarker]
/// aligned to the middle of surrounding Quranic text.
WidgetSpan buildAyahEndMarkerSpan({
  required int ayahNumber,
  required double fontSize,
  Color? textColor,
  Color? accentColor,
  Color? backgroundColor,
}) {
  return WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    child: AyahEndMarker(
      ayahNumber: ayahNumber,
      fontSize: fontSize,
      textColor: textColor,
      accentColor: accentColor,
      backgroundColor: backgroundColor,
    ),
  );
}

/// Calligraphic Mushaf-style end-of-ayah floral rosette displaying the localized
/// ayah number according to the app's selected language.
class AyahEndMarker extends StatelessWidget {
  final int ayahNumber;
  final double fontSize;
  final Color? textColor;
  final Color? accentColor;
  final Color? backgroundColor;
  final String? languageCodeOverride;

  const AyahEndMarker({
    super.key,
    required this.ayahNumber,
    required this.fontSize,
    this.textColor,
    this.accentColor,
    this.backgroundColor,
    this.languageCodeOverride,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.brightnessOf(context) == Brightness.dark;
    final String langCode =
        languageCodeOverride ?? _resolveLanguageCode(context);
    final String localizedNumber = formatLocalizedAyahNumber(
      ayahNumber,
      langCode,
    );

    final Color effectiveAccent =
        accentColor ??
        _tryReadThemePrimary(context) ??
        Theme.of(context).colorScheme.primary;
    final Color effectiveInk =
        textColor ??
        (isDark ? Colors.white.withValues(alpha: 0.94) : Colors.black87);

    final Color ringColor = Color.lerp(
      effectiveInk,
      effectiveAccent,
      isDark ? 0.50 : 0.45,
    )!.withValues(alpha: isDark ? 0.92 : 0.88);
    final Color innerRingColor = ringColor.withValues(
      alpha: isDark ? 0.58 : 0.52,
    );
    final Color fillColor = effectiveAccent.withValues(
      alpha: isDark ? 0.14 : 0.08,
    );
    final Color dotColor = effectiveAccent.withValues(
      alpha: isDark ? 0.80 : 0.72,
    );

    final double markerSize = (fontSize * 1.24).clamp(24.0, 74.0);
    final double hPad = (fontSize * 0.14).clamp(2.5, 8.0);

    return Semantics(
      label: localizedNumber,
      excludeSemantics: true,
      child: Container(
        color: backgroundColor,
        padding: EdgeInsets.symmetric(horizontal: hPad),
        child: SizedBox(
          width: markerSize,
          height: markerSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(markerSize),
                painter: _CalligraphicAyahEndPainter(
                  ringColor: ringColor,
                  innerRingColor: innerRingColor,
                  fillColor: fillColor,
                  dotColor: dotColor,
                ),
              ),
              SizedBox(
                width: markerSize * 0.54,
                height: markerSize * 0.54,
                child: Center(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        localizedNumber,
                        maxLines: 1,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontSize: markerSize * 0.36,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                          color: effectiveInk,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalligraphicAyahEndPainter extends CustomPainter {
  final Color ringColor;
  final Color innerRingColor;
  final Color fillColor;
  final Color dotColor;

  const _CalligraphicAyahEndPainter({
    required this.ringColor,
    required this.innerRingColor,
    required this.fillColor,
    required this.dotColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double minDim = math.min(size.width, size.height);
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double baseR = (minDim / 2) * 0.84;
    final double valleyR = baseR * 0.84;

    const int petalCount = 8;
    const double step = (math.pi * 2) / petalCount;
    const double halfStep = step / 2;

    Offset pointAt(double angle, double radius) => Offset(
      center.dx + math.cos(angle) * radius,
      center.dy + math.sin(angle) * radius,
    );

    final Path rosettePath = Path();
    for (int i = 0; i < petalCount; i++) {
      final double peakAngle = -math.pi / 2 + i * step;
      final double prevValleyAngle = peakAngle - halfStep;
      final double nextValleyAngle = peakAngle + halfStep;

      final bool isVerticalCrown = i == 0 || i == 4;
      final double peakR = isVerticalCrown ? baseR * 1.13 : baseR * 1.02;

      final Offset prevValley = pointAt(prevValleyAngle, valleyR);
      final Offset peak = pointAt(peakAngle, peakR);
      final Offset nextValley = pointAt(nextValleyAngle, valleyR);

      if (i == 0) {
        rosettePath.moveTo(prevValley.dx, prevValley.dy);
      }

      if (isVerticalCrown) {
        // Pointed ogee finial crown at 12 and 6 o'clock like classic Mushafs.
        final Offset c1 = pointAt(peakAngle - halfStep * 0.55, baseR * 0.94);
        final Offset c2 = pointAt(peakAngle - halfStep * 0.16, peakR * 0.95);
        final Offset c3 = pointAt(peakAngle + halfStep * 0.16, peakR * 0.95);
        final Offset c4 = pointAt(peakAngle + halfStep * 0.55, baseR * 0.94);
        rosettePath.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, peak.dx, peak.dy);
        rosettePath.cubicTo(
          c3.dx,
          c3.dy,
          c4.dx,
          c4.dy,
          nextValley.dx,
          nextValley.dy,
        );
      } else {
        final Offset c1 = pointAt(peakAngle - halfStep * 0.45, peakR * 1.03);
        final Offset c2 = pointAt(peakAngle + halfStep * 0.45, peakR * 1.03);
        rosettePath.quadraticBezierTo(c1.dx, c1.dy, peak.dx, peak.dy);
        rosettePath.quadraticBezierTo(
          c2.dx,
          c2.dy,
          nextValley.dx,
          nextValley.dy,
        );
      }
    }
    rosettePath.close();

    final double outerStroke = (minDim * 0.048).clamp(1.0, 2.4);

    final Paint fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(rosettePath, fillPaint);

    final Paint outerPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerStroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(rosettePath, outerPaint);

    final Paint innerPaint = Paint()
      ..color = innerRingColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerStroke * 0.62;
    canvas.drawCircle(center, baseR * 0.67, innerPaint);

    final Paint dotPaint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill;
    final double dotRadius = (minDim * 0.022).clamp(0.7, 1.5);
    for (int i = 0; i < petalCount; i++) {
      final double peakAngle = -math.pi / 2 + i * step;
      final double dotDist = (i == 0 || i == 4) ? baseR * 0.89 : baseR * 0.83;
      canvas.drawCircle(pointAt(peakAngle, dotDist), dotRadius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CalligraphicAyahEndPainter oldDelegate) {
    return oldDelegate.ringColor != ringColor ||
        oldDelegate.innerRingColor != innerRingColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.dotColor != dotColor;
  }
}
