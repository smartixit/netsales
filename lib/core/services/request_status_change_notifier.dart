import 'dart:async';

import 'package:flutter/widgets.dart';

/// Broadcasts request lifecycle changes to workspace-owned badge summaries.
class RequestStatusChangeNotifier with WidgetsBindingObserver {
  RequestStatusChangeNotifier._();

  static final RequestStatusChangeNotifier instance =
      RequestStatusChangeNotifier._();

  final StreamController<void> _changes =
      StreamController<void>.broadcast(sync: true);

  bool _observingAppLifecycle = false;

  Stream<void> get changes => _changes.stream;

  void startObservingAppLifecycle() {
    if (_observingAppLifecycle) return;
    WidgetsBinding.instance.addObserver(this);
    _observingAppLifecycle = true;
  }

  /// Signals that the authoritative request status summary may have changed.
  void notifyChanged() {
    if (!_changes.isClosed) _changes.add(null);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) notifyChanged();
  }
}
