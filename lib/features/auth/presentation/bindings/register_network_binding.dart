import 'package:get/get.dart';
import 'package:netsales/core/di/register_lazy_if_absent.dart';
import 'package:netsales/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:netsales/features/auth/data/datasources/auth_remote_data_source_impl.dart';
import 'package:netsales/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:netsales/features/auth/domain/repositories/auth_repository.dart';
import 'package:netsales/features/auth/domain/usecases/get_directorates_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/get_governorates_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/register_network_use_case.dart';
import 'package:netsales/features/auth/presentation/controllers/register_network_controller.dart';

/// تسجيل وحقن اعتماديات شاشة تسجيل مزود شبكة جديد
class RegisterNetworkBinding extends Bindings {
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

    Get.lazyPut<GetGovernoratesUseCase>(
      () => GetGovernoratesUseCase(Get.find<AuthRepository>()),
    );

    Get.lazyPut<GetDirectoratesUseCase>(
      () => GetDirectoratesUseCase(Get.find<AuthRepository>()),
    );

    Get.lazyPut<RegisterNetworkUseCase>(
      () => RegisterNetworkUseCase(Get.find<AuthRepository>()),
    );

    Get.lazyPut<RegisterNetworkController>(
      () => RegisterNetworkController(
        getGovernoratesUseCase: Get.find<GetGovernoratesUseCase>(),
        getDirectoratesUseCase: Get.find<GetDirectoratesUseCase>(),
        registerNetworkUseCase: Get.find<RegisterNetworkUseCase>(),
      ),
    );
  }
}
