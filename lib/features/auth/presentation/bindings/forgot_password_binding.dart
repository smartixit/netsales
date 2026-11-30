import 'package:get/get.dart';
import 'package:netsales/core/di/register_lazy_if_absent.dart';
import 'package:netsales/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:netsales/features/auth/data/datasources/auth_remote_data_source_impl.dart';
import 'package:netsales/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:netsales/features/auth/domain/repositories/auth_repository.dart';
import 'package:netsales/features/auth/domain/usecases/request_password_reset_use_case.dart';
import 'package:netsales/features/auth/presentation/controllers/forgot_password_controller.dart';

/// تسجيل وحقن اعتماديات شاشة طلب استعادة كلمة المرور
class ForgotPasswordBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AuthRemoteDataSource>()) {
      registerLazyIfAbsent<AuthRemoteDataSource>(
      () => const AuthRemoteDataSourceImpl(),
      fenix: true,
    );
    }

    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(
        () => AuthRepositoryImpl(Get.find<AuthRemoteDataSource>()),
      );
    }

    Get.lazyPut<RequestPasswordResetUseCase>(
      () => RequestPasswordResetUseCase(Get.find<AuthRepository>()),
    );

    Get.lazyPut<ForgotPasswordController>(
      () => ForgotPasswordController(
        requestPasswordResetUseCase: Get.find<RequestPasswordResetUseCase>(),
      ),
    );
  }
}
