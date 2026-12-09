import 'package:get/get.dart';
import 'package:netsales/core/di/register_lazy_if_absent.dart';
import 'package:netsales/features/catalog/domain/usecases/get_effective_package_discounts_for_pos_use_case.dart';
import 'package:netsales/features/catalog/domain/usecases/get_packages_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_networks_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/approve_request_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/get_request_details_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/get_request_status_summary_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/get_requests_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/preview_request_modification_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/reject_request_use_case.dart';
import 'package:netsales/features/requests/presentation/bindings/procurement_request_binding.dart';
import 'package:netsales/features/requests/presentation/controllers/network_procurement_review_controller.dart';

/// Workspace-specific registration for the Network procurement review flow.
class NetworkProcurementReviewBinding extends Bindings {
  @override
  void dependencies() {
    ProcurementRequestBinding().dependencies();

    registerLazyIfAbsent<NetworkProcurementReviewController>(
      () => NetworkProcurementReviewController(
        getRequestsUseCase: Get.find<GetRequestsUseCase>(),
        approveRequestUseCase: Get.find<ApproveRequestUseCase>(),
        rejectRequestUseCase: Get.find<RejectRequestUseCase>(),
        previewRequestModificationUseCase:
            Get.find<PreviewRequestModificationUseCase>(),
        getPackagesUseCase: Get.find<GetPackagesUseCase>(),
        getEffectivePackageDiscountsForPosUseCase:
            Get.isRegistered<GetEffectivePackageDiscountsForPosUseCase>()
                ? Get.find<GetEffectivePackageDiscountsForPosUseCase>()
                : null,
        getRequestDetailsUseCase: Get.find<GetRequestDetailsUseCase>(),
        getMyNetworksUseCase: Get.find<GetMyNetworksUseCase>(),
        getRequestStatusSummaryUseCase:
            Get.find<GetRequestStatusSummaryUseCase>(),
      ),
      fenix: true,
    );
  }
}
