import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_details_controller.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_contact_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_identity_header.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_location_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_management_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_quick_actions.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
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
    body: Obx(() {
      final network = controller.network.value;

      if (network == null) {
        if (controller.isLoading.value) {
          return const CustomStateView.loading();
        }

        final errorMessage = controller.errorMessage.value;
        if (errorMessage != null) {
          return CustomErrorState(
            title: 'تعذر تحميل ملف الشبكة',
            subtitle: errorMessage,
            onRetry: controller.load,
          );
        }

        return const CustomStateView.notFound(
          title: 'بيانات الشبكة غير متاحة',
          subtitle: 'تعذر العثور على الشبكة المطلوبة.',
        );
      }

      return CustomRefreshablePage(
        onRefresh: controller.load,
        maxContentWidth: 760,
        child: _NetworkDetailsContent(
          network: network,
          controller: controller,
        ),
      );
    }),
  );
}

class _NetworkDetailsContent extends StatelessWidget {
  const _NetworkDetailsContent({
    required this.network,
    required this.controller,
  });

  final NetworkEntity network;
  final NetworkDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final actions = <CommercialEntityQuickAction>[
      if (controller.canViewFinancials)
        CommercialEntityQuickAction(
          title: 'دفتر الأستاذ والمحفظة',
          subtitle: 'الالتزامات المالية وكشف الحساب',
          icon: Icons.account_balance_wallet_outlined,
          isPrimary: true,
          onTap: () => Get.toNamed<void>(
            AppRoutes.networkWalletStatement,
            arguments: {'network_id': network.networkId},
          ),
        ),
      if (controller.canViewRelationships)
        CommercialEntityQuickAction(
          title: 'العلاقات التجارية',
          subtitle: 'نقاط البيع المرتبطة والاتفاقيات',
          icon: Icons.hub_rounded,
          isPrimary: !controller.canViewFinancials,
          onTap: () => Get.toNamed<void>(
            AppRoutes.networkEntityRelationships.replaceFirst(
              ':id',
              network.networkId.toString(),
            ),
          ),
        ),
      if (controller.canManageMembers)
        CommercialEntityQuickAction(
          title: 'فريق العمل والعضويات',
          subtitle: 'إدارة الأعضاء والصلاحيات',
          icon: Icons.groups_rounded,
          onTap: () => Get.toNamed<void>(
            AppRoutes.networkEntityMembers.replaceFirst(
              ':id',
              network.networkId.toString(),
            ),
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (controller.errorMessage.value != null)
          CustomErrorState.compact(
            title: 'تعذر تحديث بيانات الشبكة',
            subtitle: controller.errorMessage.value,
            onRetry: controller.load,
          ),
        if (controller.errorMessage.value != null) AppSpacing.vMd,
        CommercialEntityIdentityHeader(
          name: network.displayName,
          reference: network.displayReference,
          logoUrl: network.networkProfileLogoUrl,
          fallbackIcon: Icons.hub_rounded,
          statusBadge: CustomStatusBadge.fromPresentation(
            EnumPresentationRegistry.resolveNetworkStatus(
              network.typedStatus,
              serverLabel: network.statusLabel,
            ),
          ),
          onCopyReference: () =>
              UrlLauncherService.copyToClipboard(network.displayReference),
        ),
        if (actions.isNotEmpty) ...[
          AppSpacing.vMd,
          CommercialEntityQuickActions(items: actions),
        ],
        AppSpacing.vMd,
        CommercialEntityContactSection(
          ownerName: network.displayOwnerName,
          phone: network.displayPhone,
          email: network.displayEmail,
          onCopyPhone: network.hasPhoneNumber
              ? () => UrlLauncherService.copyToClipboard(network.displayPhone)
              : null,
          onCopyEmail: network.hasEmail
              ? () => UrlLauncherService.copyToClipboard(network.displayEmail)
              : null,
        ),
        AppSpacing.vMd,
        CommercialEntityLocationSection(
          administrativeArea: network.displayAdministrativeArea,
          location: network.displayLocation,
          createdAt: network.formattedCreatedAt,
          updatedAt: network.formattedUpdatedAt,
        ),
        if (controller.canEdit || controller.canDelete) ...[
          AppSpacing.vMd,
          CommercialEntityManagementSection(
            entityLabel: 'الشبكة',
            canEdit: controller.canEdit,
            canDelete: controller.canDelete,
            onEdit: controller.editEntity,
            onDelete: controller.confirmDelete,
          ),
        ],
        AppSpacing.vLg,
      ],
    );
  }
}
