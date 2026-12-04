import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'rolling_number_scope.dart';

/// Displays formatted text while rolling each supported decimal digit
/// vertically when the value changes.
///
/// The widget only animates the supplied string. It never parses, calculates,
/// rounds, or reformats the value. Separators, signs, currency symbols, units,
/// and all other characters remain ordinary static text.
///
/// Supported numeral sets:
/// - Latin: 0–9
/// - Arabic-Indic: ٠–٩
/// - Eastern Arabic-Indic: ۰–۹
///
/// The widget is opt-in at the call site. Do not use it for identifiers,
/// phone numbers, dates, codes, or other values that should not be animated.
class RollingNumber extends StatelessWidget {
  const RollingNumber({
    required this.value,
    this.style,
    this.enabled,
    this.duration,
    this.curve,
    this.textAlign = TextAlign.start,
    this.overflow = TextOverflow.clip,
    super.key,
  });

  /// The already-formatted value to display.
  final String value;

  /// Text appearance. Defaults to the ambient body style.
  final TextStyle? style;

  /// Overrides the nearest [RollingNumberScope] setting for this value only.
  final bool? enabled;

  /// Overrides the configured transition duration for this value only.
  final Duration? duration;

  /// Overrides the configured transition curve for this value only.
  final Curve? curve;

  final TextAlign textAlign;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    final config = RollingNumberScope.configOf(context);
    final resolvedStyle =
        style ?? Theme.of(context).textTheme.bodyLarge ?? const TextStyle();
    final shouldAnimate =
        (enabled ?? config.enabled) &&
        !MediaQuery.of(context).disableAnimations;

    if (!shouldAnimate) {
      return _accessibleStaticText(resolvedStyle);
    }

    final codePoints = value.runes.toList(growable: false);
    final digitCount = codePoints
        .where((codePoint) => _DigitGlyph.tryParse(codePoint) != null)
        .length;
    if (digitCount == 0) {
      return _accessibleStaticText(resolvedStyle);
    }

    final direction = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final metrics = _measureDigits(
      codePoints: codePoints,
      style: resolvedStyle,
      direction: direction,
      textScaler: textScaler,
    );
    final digitStyle = resolvedStyle.copyWith(
      fontFeatures: <FontFeature>[
        ...?resolvedStyle.fontFeatures,
        const FontFeature.tabularFigures(),
      ],
    );

    final spans = <InlineSpan>[];
    final literal = StringBuffer();
    var digitPositionFromRight = digitCount - 1;

    void flushLiteral() {
      if (literal.isNotEmpty) {
        spans.add(TextSpan(text: literal.toString()));
        literal.clear();
      }
    }

    WidgetSpan digitSpan(_DigitGlyph digit) {
      return WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: SizedBox(
          key: ValueKey<int>(digitPositionFromRight),
          width: metrics.width,
          height: metrics.height,
          child: _RollingDigit(
            digit: digit.value,
            zeroCodePoint: digit.zeroCodePoint,
            width: metrics.width,
            height: metrics.height,
            style: digitStyle,
            duration: duration ?? config.duration,
            curve: curve ?? config.curve,
          ),
        ),
      );
    }

    var index = 0;
    while (index < codePoints.length) {
      final codePoint = codePoints[index];
      final startsWithSign =
          _isNumericSign(codePoint) &&
          index + 1 < codePoints.length &&
          _DigitGlyph.tryParse(codePoints[index + 1]) != null;

      if (_DigitGlyph.tryParse(codePoint) == null && !startsWithSign) {
        literal.writeCharCode(codePoint);
        index++;
        continue;
      }

      flushLiteral();

      // Isolate the complete numeric run from the surrounding paragraph.
      // In RTL layouts, this prevents neutral punctuation such as "," and
      // "." from changing visual position relative to rolling digit widgets.
      spans.add(const TextSpan(text: '\u2066'));

      if (startsWithSign) {
        spans.add(TextSpan(text: String.fromCharCode(codePoint)));
        index++;
      }

      while (index < codePoints.length) {
        final currentCodePoint = codePoints[index];
        final digit = _DigitGlyph.tryParse(currentCodePoint);

        if (digit != null) {
          spans.add(digitSpan(digit));
          digitPositionFromRight--;
          index++;
          continue;
        }

        final nextIsDigit =
            index + 1 < codePoints.length &&
            _DigitGlyph.tryParse(codePoints[index + 1]) != null;

        if (_isNumericSeparator(currentCodePoint) && nextIsDigit) {
          spans.add(TextSpan(text: String.fromCharCode(currentCodePoint)));
          index++;
          continue;
        }

        break;
      }

      spans.add(const TextSpan(text: '\u2069'));
    }

    flushLiteral();

    return Semantics(
      label: value,
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(children: spans),
          style: resolvedStyle,
          textAlign: textAlign,
          softWrap: false,
          overflow: overflow,
          maxLines: 1,
        ),
      ),
    );
  }

  Widget _accessibleStaticText(TextStyle resolvedStyle) {
    return Semantics(
      label: value,
      child: ExcludeSemantics(
        child: Text(
          value,
          style: resolvedStyle,
          textAlign: textAlign,
          softWrap: false,
          overflow: overflow,
          maxLines: 1,
        ),
      ),
    );
  }

  _DigitMetrics _measureDigits({
    required List<int> codePoints,
    required TextStyle style,
    required TextDirection direction,
    required TextScaler textScaler,
  }) {
    final zeroCodePoints = codePoints
        .map(_DigitGlyph.tryParse)
        .whereType<_DigitGlyph>()
        .map((digit) => digit.zeroCodePoint)
        .toSet();

    var maxWidth = 0.0;
    var maxHeight = 0.0;

    for (final zeroCodePoint in zeroCodePoints) {
      for (var digit = 0; digit <= 9; digit++) {
        final painter = TextPainter(
          text: TextSpan(
            text: String.fromCharCode(zeroCodePoint + digit),
            style: style,
          ),
          textDirection: direction,
          textScaler: textScaler,
          maxLines: 1,
        )..layout();

        maxWidth = math.max(maxWidth, painter.width).toDouble();
        maxHeight = math.max(maxHeight, painter.height).toDouble();
      }
    }

    return _DigitMetrics(width: maxWidth, height: maxHeight);
  }

  static bool _isNumericSign(int codePoint) {
    return codePoint == 0x002B || // +
        codePoint == 0x002D || // -
        codePoint == 0x2212; // −
  }

  static bool _isNumericSeparator(int codePoint) {
    return switch (codePoint) {
      0x0020 || // space
      0x0027 || // apostrophe
      0x002C || // comma
      0x002E || // full stop
      0x00A0 || // no-break space
      0x066B || // Arabic decimal separator
      0x066C || // Arabic thousands separator
      0x2007 || // figure space
      0x2009 || // thin space
      0x202F || // narrow no-break space
      0x2019 => true, // right single quotation mark
      _ => false,
    };
  }
}

class _RollingDigit extends StatelessWidget {
  const _RollingDigit({
    required this.digit,
    required this.zeroCodePoint,
    required this.width,
    required this.height,
    required this.style,
    required this.duration,
    required this.curve,
  });

  final int digit;
  final int zeroCodePoint;
  final double width;
  final double height;
  final TextStyle style;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final targetPosition = 10.0 + digit;

    return ClipRect(
      child: TweenAnimationBuilder<double>(
        tween: _CircularDigitTween(begin: targetPosition, end: targetPosition),
        duration: duration,
        curve: curve,
        builder: (context, position, child) {
          final basePosition = position.floor();
          final progress = position - basePosition;

          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              for (
                var relativePosition = -1;
                relativePosition <= 1;
                relativePosition++
              )
                Positioned(
                  top: (relativePosition - progress) * height,
                  left: 0,
                  right: 0,
                  height: height,
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: Text(
                        String.fromCharCode(
                          zeroCodePoint +
                              _positiveModulo(
                                basePosition + relativePosition,
                                10,
                              ),
                        ),
                        style: style,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        softWrap: false,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  static int _positiveModulo(int value, int divisor) {
    final remainder = value % divisor;
    return remainder < 0 ? remainder + divisor : remainder;
  }
}

/// Interpolates over the shortest circular path between two digit positions.
/// Keeping the number line unbounded avoids a visible jump at 9 → 0 or 0 → 9.
class _CircularDigitTween extends Tween<double> {
  _CircularDigitTween({super.begin, super.end});

  @override
  double lerp(double t) {
    final start = begin ?? 0;
    final target = end ?? 0;
    var delta = (target - start) % 10;
    if (delta < 0) delta += 10;
    if (delta > 5) delta -= 10;
    return start + (delta * t);
  }
}

class _DigitGlyph {
  const _DigitGlyph({required this.value, required this.zeroCodePoint});

  final int value;
  final int zeroCodePoint;

  static _DigitGlyph? tryParse(int codePoint) {
    if (codePoint >= 0x30 && codePoint <= 0x39) {
      return _DigitGlyph(value: codePoint - 0x30, zeroCodePoint: 0x30);
    }
    if (codePoint >= 0x0660 && codePoint <= 0x0669) {
      return _DigitGlyph(value: codePoint - 0x0660, zeroCodePoint: 0x0660);
    }
    if (codePoint >= 0x06F0 && codePoint <= 0x06F9) {
      return _DigitGlyph(value: codePoint - 0x06F0, zeroCodePoint: 0x06F0);
    }
    return null;
  }
}

class _DigitMetrics {
  const _DigitMetrics({required this.width, required this.height});

  final double width;
  final double height;
}
