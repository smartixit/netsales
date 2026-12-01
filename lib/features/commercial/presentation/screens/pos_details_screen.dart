import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_details_controller.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_directory_controller.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_detail_info_section.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/images/custom_cached_image.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';

class PosDetailsScreen extends GetView<PosDetailsController> {
  const PosDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) => CustomAppScaffold(
    appBarTitle: 'ملف نقطة البيع',
    body: Obx(() {
      final pos = controller.pos.value;
      if (controller.isLoading.value && pos == null) {
        return const CustomStateView.loading();
      }
      if (controller.errorMessage.value != null && pos == null) {
        return CustomErrorState(
          title: 'تعذر تحميل ملف نقطة البيع',
          subtitle: controller.errorMessage.value,
          onRetry: controller.load,
        );
      }
      if (pos == null) return const SizedBox.shrink();

      final location = [
        pos.governorate,
        pos.directorate,
      ].whereType<String>().where((v) => v.trim().isNotEmpty).join(' - ');

      final actionTiles = <_QuickActionItem>[
        if (controller.canViewRelationships)
          _QuickActionItem(
            title: 'العلاقات التجارية',
            subtitle: 'الشبكات المرتبطة والاتفاقيات',
            icon: Icons.hub_rounded,
            isPrimary: true,
            onTap: () => Get.toNamed<void>(
              AppRoutes.posEntityRelationships.replaceFirst(
                ':id',
                pos.posId.toString(),
              ),
            ),
          ),
        if (controller.canManageMembers)
          _QuickActionItem(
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

      return CustomRefreshablePage(
        onRefresh: controller.load,
        maxContentWidth: 760,
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PosIdentityHeader(
              pos: pos,
              onEdit: controller.canEdit ? () => _openEdit(pos) : null,
            ),
            AppSpacing.vMd,
            if (actionTiles.isNotEmpty) ...[
              _QuickActionsGrid(items: actionTiles),
              AppSpacing.vMd,
            ],
            CustomDetailInfoSection(
              title: 'الهوية والتواصل',
              icon: Icons.contact_mail_outlined,
              children: [
                CustomDetailInfoTile(
                  icon: Icons.person_outline_rounded,
                  label: 'المالك',
                  value: pos.displayOwnerName,
                ),
                const CustomDetailInfoDivider(),
                CustomDetailInfoTile(
                  icon: Icons.phone_outlined,
                  label: 'رقم الهاتف',
                  value: pos.displayPhone,
                  onCopy: pos.displayPhone == 'غير محدد'
                      ? null
                      : () => UrlLauncherService.copyToClipboard(
                          pos.displayPhone,
                        ),
                ),
                const CustomDetailInfoDivider(),
                CustomDetailInfoTile(
                  icon: Icons.email_outlined,
                  label: 'البريد الإلكتروني',
                  value: pos.posEmail ?? 'غير محدد',
                  onCopy: (pos.posEmail?.trim().isNotEmpty ?? false)
                      ? () => UrlLauncherService.copyToClipboard(pos.posEmail!)
                      : null,
                ),
              ],
            ),
            AppSpacing.vMd,
            CustomDetailInfoSection(
              title: 'الموقع والسجل',
              icon: Icons.location_on_outlined,
              children: [
                CustomDetailInfoTile(
                  icon: Icons.map_outlined,
                  label: 'المحافظة والمديرية',
                  value: location.isEmpty ? 'غير محدد' : location,
                ),
                const CustomDetailInfoDivider(),
                CustomDetailInfoTile(
                  icon: Icons.home_work_outlined,
                  label: 'العنوان',
                  value: pos.posAddress ?? 'غير محدد',
                ),
                const CustomDetailInfoDivider(),
                CustomDetailInfoTile(
                  icon: Icons.calendar_today_outlined,
                  label: 'تاريخ الإنشاء',
                  value: pos.formattedCreatedAt,
                ),
              ],
            ),
            if (controller.canEdit || controller.canDelete) ...[
              AppSpacing.vMd,
              CustomSurfaceCard(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'إدارة الكيان',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppSpacing.vSm,
                    if (controller.canEdit)
                      CustomButton.secondary(
                        text: 'تحديث البيانات',
                        prefix: Icons.edit_outlined,
                        onPressed: () => _openEdit(pos),
                      ),
                    if (controller.canEdit && controller.canDelete)
                      AppSpacing.vSm,
                    if (controller.canDelete)
                      CustomButton.danger(
                        text: 'حذف نقطة البيع',
                        prefix: Icons.delete_outline_rounded,
                        onPressed: () => Get.dialog<void>(
                          CustomDialog.confirmation(
                            title: 'تأكيد حذف نقطة البيع',
                            message:
                                'سيتم نقل الكيان إلى المحذوفات مؤقتاً. لن يتم حذف علاقاته أو سجلاته المالية من خلال هذا الإجراء.',
                            confirmLabel: 'نقل إلى المحذوفات',
                            onConfirm: controller.deleteEntity,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            AppSpacing.vLg,
          ],
        ),
      );
    }),
  );

  Future<void> _openEdit(PosEntity pos) async {
    final saved = await Get.toNamed<bool>(
      AppRoutes.posEntityEdit.replaceFirst(':id', pos.posId.toString()),
      arguments: pos,
    );
    if (saved == true) {
      await controller.load();
      if (Get.isRegistered<PosDirectoryController>()) {
        await Get.find<PosDirectoryController>().refreshDirectory();
      }
    }
  }
}

class _PosIdentityHeader extends StatelessWidget {
  const _PosIdentityHeader({required this.pos, this.onEdit});

  final PosEntity pos;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final statusPresentation = EnumPresentationRegistry.resolvePosStatus(
      pos.typedStatus,
      serverLabel: pos.statusLabel,
    );
    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Stack(
        children: [
          Positioned(
            left: -12,
            bottom: -16,
            child: IgnorePointer(
              child: Icon(
                Icons.storefront_rounded,
                size: 88,
                color: context.colors.primary.withValues(alpha: 0.05),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomCachedImage.logo(
                url: pos.posProfileLogoUrl,
                size: 68,
                fallbackText: pos.displayName,
              ),
              AppSpacing.hMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pos.displayName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    AppSpacing.vXs,
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CustomStatusBadge.fromPresentation(statusPresentation),
                        InkWell(
                          borderRadius: AppRadius.smRadius,
                          onTap: () => UrlLauncherService.copyToClipboard(
                            pos.displayReference,
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: context.colors.surfaceContainerHighest,
                              borderRadius: AppRadius.smRadius,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.tag_rounded,
                                  size: 13,
                                  color: context.colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  pos.displayReference,
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(
                                        color: context.colors.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.copy_rounded,
                                  size: 12,
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onEdit != null)
                IconButton(
                  onPressed: onEdit,
                  tooltip: 'تحديث البيانات',
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem {
  const _QuickActionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({required this.items});

  final List<_QuickActionItem> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final isWide = constraints.maxWidth >= 420 && items.length > 1;
      final itemWidth = isWide
          ? (constraints.maxWidth - AppSpacing.sm) / 2
          : constraints.maxWidth;

      return Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: items
            .map(
              (item) => SizedBox(
                width: itemWidth,
                child: _QuickActionTile(item: item),
              ),
            )
            .toList(growable: false),
      );
    },
  );
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.item});

  final _QuickActionItem item;

  @override
  Widget build(BuildContext context) {
    final accent = item.isPrimary
        ? context.colors.primary
        : context.colors.secondary;
    return CustomSurfaceCard(
      onTap: item.onTap,
      padding: EdgeInsets.all(AppSpacing.md),
      borderColor: item.isPrimary
          ? context.colors.primary.withValues(alpha: 0.25)
          : null,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: AppRadius.mdRadius,
            ),
            child: Icon(item.icon, size: 20, color: accent),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_left_rounded,
            size: 18,
            color: context.colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
