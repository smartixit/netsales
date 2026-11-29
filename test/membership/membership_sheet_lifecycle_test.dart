import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/membership/presentation/flows/membership_sheet_lifecycle.dart';

void main() {
  group('MembershipSheetLifecycle', () {
    test('defers disposal until an active submission completes after close', () async {
      final submission = Completer<void>();
      var disposeCount = 0;
      final lifecycle = MembershipSheetLifecycle(
        disposers: [() => disposeCount++],
      );

      final operation = lifecycle.run(() async {
        await submission.future;
      });

      lifecycle.close();

      expect(lifecycle.isClosed, isTrue);
      expect(disposeCount, 0);

      submission.complete();
      await operation;

      expect(disposeCount, 1);
      lifecycle.close();
      expect(disposeCount, 1);
    });

    test('disposes immediately when closed without active submissions', () {
      var disposed = false;
      final lifecycle = MembershipSheetLifecycle(
        disposers: [() => disposed = true],
      );

      lifecycle.close();

      expect(disposed, isTrue);
    });

    test('does not start work after the sheet has closed', () async {
      var wasStarted = false;
      final lifecycle = MembershipSheetLifecycle(disposers: []);
      lifecycle.close();

      await lifecycle.run(() async {
        wasStarted = true;
      });

      expect(wasStarted, isFalse);
    });

    test('disposes resources when an active submission throws', () async {
      var disposed = false;
      final lifecycle = MembershipSheetLifecycle(
        disposers: [() => disposed = true],
      );

      final operation = lifecycle.run(() async {
        throw StateError('request failed');
      });
      lifecycle.close();

      await expectLater(operation, throwsStateError);
      expect(disposed, isTrue);
    });
  });
}
