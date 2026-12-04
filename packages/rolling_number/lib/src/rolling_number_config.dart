import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Global defaults for rolling-number presentation.
@immutable
class RollingNumberConfig {
  const RollingNumberConfig({
    this.enabled = true,
    this.duration = const Duration(milliseconds: 420),
    this.curve = Curves.easeOutCubic,
  }) : assert(duration.inMicroseconds >= 0);

  /// Whether RollingNumber animates unless locally overridden.
  final bool enabled;

  /// Duration of each digit transition.
  final Duration duration;

  /// Easing curve applied to each digit transition.
  final Curve curve;

  RollingNumberConfig copyWith({
    bool? enabled,
    Duration? duration,
    Curve? curve,
  }) {
    return RollingNumberConfig(
      enabled: enabled ?? this.enabled,
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RollingNumberConfig &&
        other.enabled == enabled &&
        other.duration == duration &&
        other.curve == curve;
  }

  @override
  int get hashCode => Object.hash(enabled, duration, curve);
}
