import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_details_controller.dart';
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

class PosDetailsScreen extends GetView<PosDetailsController> {
  const PosDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) => CustomAppScaffold(
    appBarTitle: 'ملف نقطة البيع',
    maxWidth: 760,
    applyDefaultContentPadding: true,
    body: Obx(() {
      final pos = controller.pos.value;

      if (pos == null) {
        if (controller.isLoading.value) {
          return const CustomStateView.loading();
        }

        final errorMessage = controller.errorMessage.value;
        if (errorMessage != null) {
          return CustomErrorState(
            title: 'تعذر تحميل ملف نقطة البيع',
            subtitle: errorMessage,
            onRetry: controller.load,
          );
        }

        return const CustomStateView.notFound(
          title: 'بيانات نقطة البيع غير متاحة',
          subtitle: 'تعذر العثور على نقطة البيع المطلوبة.',
        );
      }

      return CustomRefreshablePage(
        onRefresh: controller.load,
        maxContentWidth: 760,
        child: _PosDetailsContent(
          pos: pos,
          controller: controller,
        ),
      );
    }),
  );
}

class _PosDetailsContent extends StatelessWidget {
  const _PosDetailsContent({
    required this.pos,
    required this.controller,
  });

  final PosEntity pos;
  final PosDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final actions = <CommercialEntityQuickAction>[
      if (controller.canOpenWalletStatement)
        CommercialEntityQuickAction(
          title: 'المحفظة وكشف الحساب',
          subtitle: 'الرصيد والحركات المالية',
          icon: Icons.account_balance_wallet_outlined,
          isPrimary: true,
          onTap: controller.openWalletStatement,
        ),
      if (controller.canViewRelationships)
        CommercialEntityQuickAction(
          title: 'العلاقات التجارية',
          subtitle: 'الشبكات المرتبطة والاتفاقيات',
          icon: Icons.hub_rounded,
          isPrimary: !controller.canOpenWalletStatement,
          onTap: () => Get.toNamed<void>(
            AppRoutes.posEntityRelationships.replaceFirst(
              ':id',
              pos.posId.toString(),
            ),
          ),
        ),
      if (controller.canManageMembers)
        CommercialEntityQuickAction(
          title: 'فريق العمل والعضويات',
          subtitle: 'إدارة الأعضاء والصلاحيات',
          icon: Icons.groups_rounded,
          onTap: () => Get.toNamed<void>(
            AppRoutes.posEntityMembers.replaceFirst(
              ':id',
              pos.posId.toString(),
            ),
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (controller.errorMessage.value != null)
          CustomErrorState.compact(
            title: 'تعذر تحديث بيانات نقطة البيع',
            subtitle: controller.errorMessage.value,
            onRetry: controller.load,
          ),
        if (controller.errorMessage.value != null) AppSpacing.vMd,
        CommercialEntityIdentityHeader(
          name: pos.displayName,
          reference: pos.displayReference,
          logoUrl: pos.posProfileLogoUrl,
          fallbackIcon: Icons.storefront_rounded,
          statusBadge: CustomStatusBadge.fromPresentation(
            EnumPresentationRegistry.resolvePosStatus(
              pos.typedStatus,
              serverLabel: pos.statusLabel,
            ),
          ),
          onCopyReference: () =>
              UrlLauncherService.copyToClipboard(pos.displayReference),
        ),
        if (actions.isNotEmpty) ...[
          AppSpacing.vMd,
          CommercialEntityQuickActions(items: actions),
        ],
        AppSpacing.vMd,
        CommercialEntityContactSection(
          ownerName: pos.displayOwnerName,
          phone: pos.displayPhone,
          email: pos.displayEmail,
          onCopyPhone: pos.hasPhoneNumber
              ? () => UrlLauncherService.copyToClipboard(pos.displayPhone)
              : null,
          onCopyEmail: pos.hasEmail
              ? () => UrlLauncherService.copyToClipboard(pos.displayEmail)
              : null,
        ),
        AppSpacing.vMd,
        CommercialEntityLocationSection(
          administrativeArea: pos.displayAdministrativeArea,
          location: pos.displayLocation,
          createdAt: pos.formattedCreatedAt,
          updatedAt: pos.formattedUpdatedAt,
        ),
        if (controller.canEdit || controller.canDelete) ...[
          AppSpacing.vMd,
          CommercialEntityManagementSection(
            entityLabel: 'نقطة البيع',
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
