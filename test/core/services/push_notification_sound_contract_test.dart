import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('push notifications use the notification sound, not the success sound', () {
    final service = File('lib/core/services/push_notification_service.dart');
    expect(service.existsSync(), isTrue);

    final source = service.readAsStringSync();

    // Foreground notifications are displayed through the local notification
    // plugin. They must not also invoke SoundService's success.wav default.
    expect(source, isNot(contains('SoundService')));
    expect(
      source,
      contains(
        "RawResourceAndroidNotificationSound('netsales_notification')",
      ),
    );
    expect(source, contains("sound: 'netsales_notification.wav'"));
  });
}
