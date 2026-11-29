import 'dart:async';

import 'package:flutter/widgets.dart';

/// Signals notification-count invalidations and application resume events.
class NotificationCountChangeNotifier with WidgetsBindingObserver {
  NotificationCountChangeNotifier._();

  static final NotificationCountChangeNotifier instance =
      NotificationCountChangeNotifier._();

  final StreamController<void> _changes =
      StreamController<void>.broadcast(sync: true);

  bool _observingAppLifecycle = false;

  Stream<void> get changes => _changes.stream;

  void startObservingAppLifecycle() {
    if (_observingAppLifecycle) return;
    WidgetsBinding.instance.addObserver(this);
    _observingAppLifecycle = true;
  }

  void notifyChanged() {
    if (!_changes.isClosed) _changes.add(null);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) notifyChanged();
  }
}
