import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/features/notifications/domain/usecases/get_unread_notifications_count_use_case.dart';
import 'package:netsales/features/notifications/presentation/bindings/notification_binding.dart';
import 'package:netsales/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:netsales/features/workspace/presentation/bindings/workspace_coordinator_binding.dart';

void main() {
  setUp(() async {
    await Get.reset();
  });

  tearDown(() async {
    await Get.reset();
  });

  test('workspace coordination registers notification badge dependencies', () {
    WorkspaceCoordinatorBinding().dependencies();

    expect(Get.isRegistered<NotificationController>(), isTrue);
    expect(
      Get.isRegistered<GetUnreadNotificationsCountUseCase>(),
      isTrue,
    );
  });

  test('notification route binding can safely reuse workspace registrations', () {
    WorkspaceCoordinatorBinding().dependencies();

    expect(() => NotificationBinding().dependencies(), returnsNormally);
    expect(Get.isRegistered<NotificationController>(), isTrue);
  });
}
