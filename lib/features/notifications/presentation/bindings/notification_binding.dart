import 'package:get/get.dart';
import 'package:netsales/core/di/register_lazy_if_absent.dart';
import 'package:netsales/features/notifications/data/datasources/notification_remote_data_source.dart';
import 'package:netsales/features/notifications/data/datasources/notification_remote_data_source_impl.dart';
import 'package:netsales/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:netsales/features/notifications/domain/repositories/notification_repository.dart';
import 'package:netsales/features/notifications/domain/usecases/get_my_notifications_use_case.dart';
import 'package:netsales/features/notifications/domain/usecases/get_unread_notifications_count_use_case.dart';
import 'package:netsales/features/notifications/domain/usecases/mark_all_notifications_as_read_use_case.dart';
import 'package:netsales/features/notifications/domain/usecases/mark_notification_as_read_use_case.dart';
import 'package:netsales/features/notifications/presentation/controllers/notification_controller.dart';

class NotificationBinding extends Bindings {
  @override
  void dependencies() {
    // Data Source
    registerLazyIfAbsent<NotificationRemoteDataSource>(
      () => const NotificationRemoteDataSourceImpl(),
      fenix: true,
    );

    // Repository
    registerLazyIfAbsent<NotificationRepository>(
      () =>
          NotificationRepositoryImpl(Get.find<NotificationRemoteDataSource>()),
      fenix: true,
    );

    // Use Cases
    registerLazyIfAbsent<GetMyNotificationsUseCase>(
      () => GetMyNotificationsUseCase(Get.find<NotificationRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<GetUnreadNotificationsCountUseCase>(
      () => GetUnreadNotificationsCountUseCase(
        Get.find<NotificationRepository>(),
      ),
      fenix: true,
    );
    registerLazyIfAbsent<MarkNotificationAsReadUseCase>(
      () => MarkNotificationAsReadUseCase(Get.find<NotificationRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<MarkAllNotificationsAsReadUseCase>(
      () =>
          MarkAllNotificationsAsReadUseCase(Get.find<NotificationRepository>()),
      fenix: true,
    );

    // Controller
    registerLazyIfAbsent<NotificationController>(
      () => NotificationController(
        getMyNotificationsUseCase: Get.find<GetMyNotificationsUseCase>(),
        getUnreadNotificationsCountUseCase:
            Get.find<GetUnreadNotificationsCountUseCase>(),
        markNotificationAsReadUseCase:
            Get.find<MarkNotificationAsReadUseCase>(),
        markAllNotificationsAsReadUseCase:
            Get.find<MarkAllNotificationsAsReadUseCase>(),
      ),
      fenix: true,
    );
  }
}
