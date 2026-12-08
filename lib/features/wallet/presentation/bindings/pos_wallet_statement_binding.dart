import 'package:get/get.dart';
import 'package:netsales/features/commercial/presentation/bindings/commercial_binding.dart';
import 'package:netsales/features/reports/presentation/bindings/operational_reports_binding.dart';
import 'package:netsales/features/wallet/data/datasources/pos_wallet_remote_data_source.dart';
import 'package:netsales/features/wallet/data/datasources/pos_wallet_remote_data_source_impl.dart';
import 'package:netsales/features/wallet/data/repositories/pos_wallet_repository_impl.dart';
import 'package:netsales/features/wallet/domain/repositories/pos_wallet_repository.dart';
import 'package:netsales/features/wallet/domain/usecases/get_pos_wallet_by_network_and_pos_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/get_pos_wallet_logs_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/deposit_pos_wallet_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/withdraw_pos_wallet_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/transfer_network_to_pos_wallet_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/update_pos_credit_limit_use_case.dart';
import 'package:netsales/features/wallet/presentation/controllers/pos_wallet_statement_controller.dart';

/// ربط التبعيات لشاشة كشف حساب ودفتر أستاذ محفظة نقطة البيع (GetX Binding)
class PosWalletStatementBinding extends Bindings {
  @override
  void dependencies() {
    CommercialBinding().dependencies();
    OperationalReportsBinding().dependencies();

    Get.lazyPut<PosWalletRemoteDataSource>(
      () => const PosWalletRemoteDataSourceImpl(),
    );

    Get.lazyPut<PosWalletRepository>(
      () => PosWalletRepositoryImpl(Get.find<PosWalletRemoteDataSource>()),
    );

    Get.lazyPut<GetPosWalletByNetworkAndPosUseCase>(
      () => GetPosWalletByNetworkAndPosUseCase(Get.find<PosWalletRepository>()),
    );

    Get.lazyPut<GetPosWalletLogsUseCase>(
      () => GetPosWalletLogsUseCase(Get.find<PosWalletRepository>()),
    );

    Get.lazyPut<DepositPosWalletUseCase>(
      () => DepositPosWalletUseCase(Get.find<PosWalletRepository>()),
    );
    Get.lazyPut<WithdrawPosWalletUseCase>(
      () => WithdrawPosWalletUseCase(Get.find<PosWalletRepository>()),
    );
    Get.lazyPut<TransferNetworkToPosWalletUseCase>(
      () => TransferNetworkToPosWalletUseCase(Get.find<PosWalletRepository>()),
    );
    Get.lazyPut<UpdatePosCreditLimitUseCase>(
      () => UpdatePosCreditLimitUseCase(Get.find<PosWalletRepository>()),
    );

    Get.lazyPut<PosWalletStatementController>(
      () => PosWalletStatementController(
        getPosWalletByNetworkAndPosUseCase:
            Get.find<GetPosWalletByNetworkAndPosUseCase>(),
        getPosWalletLogsUseCase: Get.find<GetPosWalletLogsUseCase>(),
        depositPosWalletUseCase: Get.find<DepositPosWalletUseCase>(),
        withdrawPosWalletUseCase: Get.find<WithdrawPosWalletUseCase>(),
        transferNetworkToPosWalletUseCase:
            Get.find<TransferNetworkToPosWalletUseCase>(),
        updatePosCreditLimitUseCase: Get.find<UpdatePosCreditLimitUseCase>(),
      ),
    );
  }
}
