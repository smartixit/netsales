import 'dart:async';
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
class RollingNumber extends StatefulWidget {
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
  State<RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<RollingNumber> {
  bool _hasPresentedValue = false;
  int _previousVisibleDigitCount = 0;
  int _visibleDigitCount = 0;
  int _retainedLeadingDigits = 0;
  int _transitionGeneration = 0;
  Timer? _retainedDigitsTimer;
  Map<int, int> _previousDigitValuesByPosition = <int, int>{};

  @override
  void didUpdateWidget(covariant RollingNumber oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.value == widget.value) return;

    _retainedDigitsTimer?.cancel();
    _retainedDigitsTimer = null;

    final previousVisibleCount = _visibleDigitCount == 0
        ? _countDigits(oldWidget.value)
        : _visibleDigitCount;
    final nextDigitCount = _countDigits(widget.value);

    _previousVisibleDigitCount = previousVisibleCount;
    _previousDigitValuesByPosition = _digitValuesByPosition(oldWidget.value);
    _retainedLeadingDigits = math
        .max(0, previousVisibleCount - nextDigitCount)
        .toInt();
    _visibleDigitCount = nextDigitCount + _retainedLeadingDigits;

    final generation = ++_transitionGeneration;
    if (_retainedLeadingDigits > 0) {
      final config = RollingNumberScope.configOf(context);
      final transitionDuration = widget.duration ?? config.duration;
      _retainedDigitsTimer = Timer(transitionDuration, () {
        if (!mounted || generation != _transitionGeneration) return;
        _retainedDigitsTimer = null;
        setState(() {
          _retainedLeadingDigits = 0;
          _visibleDigitCount = nextDigitCount;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = RollingNumberScope.configOf(context);
    final resolvedStyle =
        widget.style ??
        Theme.of(context).textTheme.bodyLarge ??
        const TextStyle();
    final shouldAnimate =
        (widget.enabled ?? config.enabled) &&
        !MediaQuery.of(context).disableAnimations;

    if (!shouldAnimate) {
      _retainedDigitsTimer?.cancel();
      _retainedDigitsTimer = null;
      _hasPresentedValue = true;
      _visibleDigitCount = _countDigits(widget.value);
      _retainedLeadingDigits = 0;
      return _accessibleStaticText(resolvedStyle);
    }

    final codePoints = widget.value.runes.toList(growable: false);
    // A pure numeric value has no surrounding bidi content to isolate. In
    // particular, keeping FSI/PDI around a lone WidgetSpan can make the
    // placeholder's intrinsic placement unreliable in an RTL paragraph.
    final isDigitsOnly = codePoints.every(
      (codePoint) => _DigitGlyph.tryParse(codePoint) != null,
    );
    final digitCount = codePoints
        .where((codePoint) => _DigitGlyph.tryParse(codePoint) != null)
        .length;
    if (digitCount == 0) {
      _retainedDigitsTimer?.cancel();
      _retainedDigitsTimer = null;
      _hasPresentedValue = true;
      _visibleDigitCount = 0;
      _retainedLeadingDigits = 0;
      return _accessibleStaticText(resolvedStyle);
    }

    if (!_hasPresentedValue) {
      _previousVisibleDigitCount = digitCount;
      _visibleDigitCount = digitCount;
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
    var digitPositionFromRight = digitCount + _retainedLeadingDigits - 1;
    var insertedRetainedDigits = false;

    void flushLiteral() {
      if (literal.isNotEmpty) {
        spans.add(TextSpan(text: literal.toString()));
        literal.clear();
      }
    }

    WidgetSpan digitSpan(_DigitGlyph digit, {required int initialDigit}) {
      final position = digitPositionFromRight--;
      return WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: SizedBox(
          key: ValueKey<int>(position),
          width: metrics.width,
          height: metrics.height,
          child: _RollingDigit(
            digit: digit.value,
            initialDigit: initialDigit,
            zeroCodePoint: digit.zeroCodePoint,
            width: metrics.width,
            height: metrics.height,
            style: digitStyle,
            duration: widget.duration ?? config.duration,
            curve: widget.curve ?? config.curve,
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

      // Isolate numeric runs only when they coexist with surrounding text.
      // A digits-only value (including a single digit) needs no bidi controls.
      if (!isDigitsOnly) {
        spans.add(const TextSpan(text: '\u2066'));
      }

      if (startsWithSign) {
        spans.add(TextSpan(text: String.fromCharCode(codePoint)));
        index++;
      }

      while (index < codePoints.length) {
        final currentCodePoint = codePoints[index];
        final digit = _DigitGlyph.tryParse(currentCodePoint);

        if (digit != null) {
          if (!insertedRetainedDigits) {
            for (
              var retained = 0;
              retained < _retainedLeadingDigits;
              retained++
            ) {
              final retainedPosition = digitPositionFromRight;
              spans.add(
                digitSpan(
                  _DigitGlyph(value: 0, zeroCodePoint: digit.zeroCodePoint),
                  initialDigit:
                      _previousDigitValuesByPosition[retainedPosition] ?? 0,
                ),
              );
            }
            insertedRetainedDigits = true;
          }

          final position = digitPositionFromRight;
          final initialDigit =
              _hasPresentedValue && position >= _previousVisibleDigitCount
              ? 0
              : digit.value;
          spans.add(digitSpan(digit, initialDigit: initialDigit));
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

      if (!isDigitsOnly) {
        spans.add(const TextSpan(text: '\u2069'));
      }
    }

    flushLiteral();
    _hasPresentedValue = true;
    _visibleDigitCount = digitCount + _retainedLeadingDigits;

    return Semantics(
      label: widget.value,
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(children: spans),
          style: resolvedStyle,
          textAlign: widget.textAlign,
          softWrap: false,
          overflow: widget.overflow,
          maxLines: 1,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _transitionGeneration++;
    _retainedDigitsTimer?.cancel();
    _retainedDigitsTimer = null;
    super.dispose();
  }

  Widget _accessibleStaticText(TextStyle resolvedStyle) {
    return Semantics(
      label: widget.value,
      child: ExcludeSemantics(
        child: Text(
          widget.value,
          style: resolvedStyle,
          textAlign: widget.textAlign,
          softWrap: false,
          overflow: widget.overflow,
          maxLines: 1,
        ),
      ),
    );
  }

  int _countDigits(String value) {
    return value.runes
        .where((codePoint) => _DigitGlyph.tryParse(codePoint) != null)
        .length;
  }

  Map<int, int> _digitValuesByPosition(String value) {
    final digits = value.runes
        .map(_DigitGlyph.tryParse)
        .whereType<_DigitGlyph>()
        .toList(growable: false);
    return <int, int>{
      for (var index = 0; index < digits.length; index++)
        digits.length - index - 1: digits[index].value,
    };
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
    return codePoint == 0x002B || codePoint == 0x002D || codePoint == 0x2212;
  }

  static bool _isNumericSeparator(int codePoint) {
    return switch (codePoint) {
      0x0020 ||
      0x0027 ||
      0x002C ||
      0x002E ||
      0x00A0 ||
      0x066B ||
      0x066C ||
      0x2007 ||
      0x2009 ||
      0x202F ||
      0x2019 => true,
      _ => false,
    };
  }
}

class _RollingDigit extends StatefulWidget {
  const _RollingDigit({
    required this.digit,
    required this.initialDigit,
    required this.zeroCodePoint,
    required this.width,
    required this.height,
    required this.style,
    required this.duration,
    required this.curve,
  });

  final int digit;
  final int initialDigit;
  final int zeroCodePoint;
  final double width;
  final double height;
  final TextStyle style;
  final Duration duration;
  final Curve curve;

  @override
  State<_RollingDigit> createState() => _RollingDigitState();
}

class _RollingDigitState extends State<_RollingDigit>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late CurvedAnimation _animation;
  late _CircularDigitTween _positionTween;

  @override
  void initState() {
    super.initState();
    _positionTween = _CircularDigitTween(
      begin: 10.0 + widget.initialDigit,
      end: 10.0 + widget.digit,
    );
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    if (widget.initialDigit != widget.digit) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant _RollingDigit oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;

    if (oldWidget.curve != widget.curve) {
      _animation.dispose();
      _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    }

    if (oldWidget.digit != widget.digit) {
      final currentPosition = _positionTween.lerp(_animation.value);
      _positionTween = _CircularDigitTween(
        begin: currentPosition,
        end: 10.0 + widget.digit,
      );
      _controller
        ..stop()
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final position = _positionTween.lerp(_animation.value);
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
                  top: (relativePosition - progress) * widget.height,
                  left: 0,
                  right: 0,
                  height: widget.height,
                  child: Center(
                    child: SizedBox(
                      width: widget.width,
                      child: Text(
                        String.fromCharCode(
                          widget.zeroCodePoint +
                              _positiveModulo(
                                basePosition + relativePosition,
                                10,
                              ),
                        ),
                        key: relativePosition == 0
                            ? const ValueKey<String>(
                                'rolling-number-current-digit',
                              )
                            : null,
                        style: widget.style,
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
