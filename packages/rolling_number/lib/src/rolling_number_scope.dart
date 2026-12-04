import 'package:flutter/widgets.dart';

import 'rolling_number_config.dart';

/// Inherited configuration for all rolling numbers below this widget.
///
/// A local RollingNumber property can override the corresponding scope
/// setting. Without a scope, the package defaults to RollingNumberConfig.
class RollingNumberScope extends InheritedWidget {
  const RollingNumberScope({
    required this.config,
    required super.child,
    super.key,
  });

  final RollingNumberConfig config;

  static RollingNumberConfig configOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<RollingNumberScope>()
            ?.config ??
        const RollingNumberConfig();
  }

  @override
  bool updateShouldNotify(RollingNumberScope oldWidget) {
    return config != oldWidget.config;
  }
}
