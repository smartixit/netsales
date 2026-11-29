import 'package:flutter/foundation.dart';

/// Defers sheet-owned resource disposal until active submissions have finished.
class MembershipSheetLifecycle {
  MembershipSheetLifecycle({required List<VoidCallback> disposers})
    : _disposers = List<VoidCallback>.unmodifiable(disposers);

  final List<VoidCallback> _disposers;

  int _activeOperations = 0;
  bool _isClosed = false;
  bool _isDisposed = false;

  bool get isClosed => _isClosed;

  Future<void> run(Future<void> Function() operation) async {
    if (_isClosed) return;

    _activeOperations++;
    try {
      await operation();
    } finally {
      _activeOperations--;
      _disposeIfReady();
    }
  }

  void close() {
    if (_isClosed) return;
    _isClosed = true;
    _disposeIfReady();
  }

  void _disposeIfReady() {
    if (!_isClosed || _activeOperations > 0 || _isDisposed) return;

    _isDisposed = true;
    for (final dispose in _disposers) {
      dispose();
    }
  }
}
