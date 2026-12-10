import 'package:get/get.dart';
import 'package:netsales/core/di/register_lazy_if_absent.dart';
import 'package:netsales/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:netsales/features/billing/data/datasources/billing_remote_data_source_impl.dart';
import 'package:netsales/features/billing/data/repositories/billing_repository_impl.dart';
import 'package:netsales/features/billing/data/services/billing_report_document_service.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
import 'package:netsales/features/billing/domain/services/billing_report_document_exporter.dart';
import 'package:netsales/features/billing/domain/usecases/billing_use_cases.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_plans_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_subscriptions_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_subscription_details_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_subscription_events_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_usage_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_entitlements_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_trial_eligibility_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/purchase_billing_subscription_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/cancel_billing_subscription_use_case.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_reports_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/network_workspace_controller.dart';

/// Owns Billing feature dependencies while the workspace supplies active network scope.
class BillingBinding extends Bindings {
  @override
  void dependencies() {
    registerLazyIfAbsent<BillingRemoteDataSource>(
      () => const BillingRemoteDataSourceImpl(),
      fenix: true,
    );
    registerLazyIfAbsent<BillingRepository>(
      () => BillingRepositoryImpl(Get.find<BillingRemoteDataSource>()),
      fenix: true,
    );
    registerLazyIfAbsent<BillingUseCases>(
      () => BillingUseCases(Get.find<BillingRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<GetBillingPlansUseCase>(
      () => GetBillingPlansUseCase(Get.find<BillingRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<GetBillingSubscriptionsUseCase>(
      () => GetBillingSubscriptionsUseCase(Get.find<BillingRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<GetBillingSubscriptionDetailsUseCase>(
      () => GetBillingSubscriptionDetailsUseCase(Get.find<BillingRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<GetBillingSubscriptionEventsUseCase>(
      () => GetBillingSubscriptionEventsUseCase(Get.find<BillingRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<GetBillingUsageUseCase>(
      () => GetBillingUsageUseCase(Get.find<BillingRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<GetBillingEntitlementsUseCase>(
      () => GetBillingEntitlementsUseCase(Get.find<BillingRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<GetBillingTrialEligibilityUseCase>(
      () => GetBillingTrialEligibilityUseCase(Get.find<BillingRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<PurchaseBillingSubscriptionUseCase>(
      () => PurchaseBillingSubscriptionUseCase(Get.find<BillingRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<CancelBillingSubscriptionUseCase>(
      () => CancelBillingSubscriptionUseCase(Get.find<BillingRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<BillingReportDocumentExporter>(
      () => BillingReportDocumentService.instance,
      fenix: true,
    );
    registerLazyIfAbsent<BillingReportsController>(
      () => BillingReportsController(
        useCases: Get.find<BillingUseCases>(),
        documentExporter: Get.find<BillingReportDocumentExporter>(),
        networkId: () =>
            Get.find<NetworkWorkspaceController>().selectedNetworkId.value,
        networkIdSignal:
            Get.find<NetworkWorkspaceController>().selectedNetworkId,
      ),
      fenix: true,
    );
    registerLazyIfAbsent<BillingController>(
      () => BillingController(
        useCases: Get.find<BillingUseCases>(),
        getPlans: Get.find<GetBillingPlansUseCase>(),
        getSubscriptions: Get.find<GetBillingSubscriptionsUseCase>(),
        getSubscriptionDetails:
            Get.find<GetBillingSubscriptionDetailsUseCase>(),
        getSubscriptionEvents: Get.find<GetBillingSubscriptionEventsUseCase>(),
        getUsage: Get.find<GetBillingUsageUseCase>(),
        getEntitlements: Get.find<GetBillingEntitlementsUseCase>(),
        getTrialEligibility: Get.find<GetBillingTrialEligibilityUseCase>(),
        purchaseSubscription: Get.find<PurchaseBillingSubscriptionUseCase>(),
        cancelSubscription: Get.find<CancelBillingSubscriptionUseCase>(),
        networkId: () =>
            Get.find<NetworkWorkspaceController>().selectedNetworkId.value,
        networkIdSignal:
            Get.find<NetworkWorkspaceController>().selectedNetworkId,
      ),
      fenix: true,
    );
  }
}
