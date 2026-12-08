import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_details_controller.dart';
import 'package:netsales/features/commercial/presentation/widgets/network_details_content.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';

class NetworkDetailsScreen extends GetView<NetworkDetailsController> {
  const NetworkDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) => CustomAppScaffold(
    appBarTitle: 'ملف الشبكة',
    maxWidth: 760,
    applyDefaultContentPadding: true,
    body: CustomRefreshablePage(
      onRefresh: controller.load,
      maxContentWidth: 760,
      child: Obx(() {
        final network = controller.network.value;

        if (network == null) {
          if (controller.isLoading.value) {
            return const CustomStateView.loading();
          }

          final errorMessage = controller.errorMessage.value;
          if (errorMessage != null) {
            return CustomErrorState.boxed(
              title: 'تعذر تحميل ملف الشبكة',
              subtitle: errorMessage,
              onRetry: controller.load,
            );
          }

          return const CustomStateView.notFound(
            title: 'بيانات الشبكة غير متاحة',
            subtitle: 'تعذر العثور على الشبكة المطلوبة.',
            presentation: CustomStatePresentation.boxed,
          );
        }

        return NetworkDetailsContent(
          network: network,
          errorMessage: controller.errorMessage.value,
          canViewFinancials: controller.canViewFinancials,
          canViewRelationships: controller.canViewRelationships,
          canManageMembers: controller.canManageMembers,
          canEdit: controller.canEdit,
          canDelete: controller.canDelete,
          onRetry: controller.load,
          onCopyReference: () =>
              UrlLauncherService.copyToClipboard(network.displayReference),
          onCopyPhone: network.hasPhoneNumber
              ? () => UrlLauncherService.copyToClipboard(network.displayPhone)
              : null,
          onCopyEmail: network.hasEmail
              ? () => UrlLauncherService.copyToClipboard(network.displayEmail)
              : null,
          onOpenWallet: () => Get.toNamed<void>(
            AppRoutes.networkWalletStatement,
            arguments: {'network_id': network.networkId},
          ),
          onOpenRelationships: () => Get.toNamed<void>(
            AppRoutes.networkEntityRelationships.replaceFirst(
              ':id',
              network.networkId.toString(),
            ),
          ),
          onOpenMembers: () => Get.toNamed<void>(
            AppRoutes.networkEntityMembers.replaceFirst(
              ':id',
              network.networkId.toString(),
            ),
          ),
          onEdit: controller.editEntity,
          onDelete: controller.confirmDelete,
        );
      }),
    ),
  );
}
