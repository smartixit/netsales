import 'package:get/get.dart';
import 'package:netsales/core/di/register_lazy_if_absent.dart';
import 'package:netsales/core/services/app_exit_service.dart';
import 'package:netsales/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:netsales/features/auth/data/datasources/auth_remote_data_source_impl.dart';
import 'package:netsales/core/services/credential_service.dart';
import 'package:netsales/core/services/date_picker_service.dart';
import 'package:netsales/core/services/file_picker_service.dart';
import 'package:netsales/core/services/package_info_service.dart';
import 'package:netsales/core/services/server_task_runner_service.dart';
import 'package:netsales/features/notifications/presentation/bindings/notification_binding.dart';

/// ============================================================================
/// حقن الاعتماديات العام الموحد للتطبيق (Global Application Bindings)
/// ============================================================================
/// مخصص حصرياً للخدمات العامة المشتركة عبر التطبيق التي لا تعيق الإقلاع الأولي
/// في main()، مع منع تكرار حقن الخدمات السيادية المحقونة مسبقاً (Zero Duplication).
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // 0. AuthRemoteDataSource (global, fenix) — prevents "not found" in profile/auth flows
    registerLazyIfAbsent<AuthRemoteDataSource>(
      () => const AuthRemoteDataSourceImpl(),
      fenix: true,
    );

    // 1. خدمة الخروج الآمن بالنقر المزدوج
    Get.lazyPut<AppExitService>(() => AppExitService.instance, fenix: true);

    // 2. خدمة منتقي التاريخ والوقت الموحدة
    Get.lazyPut<DatePickerService>(
      () => DatePickerService.instance,
      fenix: true,
    );

    // 3. خدمة اختيار المرفقات والملفات الموحدة
    Get.lazyPut<FilePickerService>(
      () => FilePickerService.instance,
      fenix: true,
    );

    // 4. خدمة إدارة الاعتماد المشفرة والمصادقة الحيوية
    Get.lazyPut<CredentialService>(
      () => CredentialService.instance,
      fenix: true,
    );

    // 5. مركز الإشعارات والتنبيهات الموجهة
    NotificationBinding().dependencies();

    // 6. خدمة مشغل مهام السيرفر ومحرك الاستدراك الذكي
    Get.lazyPut<ServerTaskRunnerService>(
      () => ServerTaskRunnerService.instance,
      fenix: true,
    );

    // 7. خدمة معلومات حزمة التطبيق والإصدار
    Get.lazyPut<PackageInfoService>(
      () => PackageInfoService.instance,
      fenix: true,
    );
  }
}
