import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_settings_controller.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_network_tile.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_settings_switch_tile.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

class SmsSettingsScreen extends GetView<SmsSettingsController> {
  const SmsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAppScaffold(
      appBarTitle: 'إعدادات الرسائل النصية',
      body: Obx(() {
        final overview = controller.overview.value;
        if (controller.isLoading.value && overview == null) {
          return const CustomStateView.loading();
        }
        if (overview == null) {
          return CustomStateView.error(
            subtitle: controller.errorMessage.value ?? 'تعذر تحميل البيانات.',
            onAction: controller.loadOverview,
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadOverview,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screenPadding,
              AppSpacing.md,
              AppSpacing.screenPadding,
              AppSpacing.xxl,
            ),
            children: [
              _PlatformSmsStatus(enabled: overview.platformSmsEnabled),
              AppSpacing.vMd,
              SmsSettingsSwitchTile(
                title: 'تفعيل الرسائل لجميع شبكاتك',
                subtitle: 'تغيير حالة الإرسال لكل شبكاتك دفعة واحدة',
                icon: Icons.sms_outlined,
                value: overview.providerEnabled,
                enabled:
                    !controller.isUpdatingGlobal.value &&
                    overview.networks.isNotEmpty,
                onChanged: controller.toggleProviderGlobal,
              ),
              AppSpacing.vXl,
              Text(
                'الشبكات',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: context.colors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              AppSpacing.vSm,
              if (overview.networks.isEmpty)
                const CustomStateView.empty(
                  title: 'لا توجد شبكات',
                  subtitle: 'لا توجد شبكات مملوكة لحسابك حالياً.',
                  icon: Icons.cell_tower_rounded,
                )
              else
                ...overview.networks.map(
                  (network) => Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.sm),
                    child: SmsNetworkTile(
                      network: network,
                      platformSmsEnabled: overview.platformSmsEnabled,
                      isUpdating: controller.updatingNetworkIds.contains(
                        network.networkId,
                      ),
                      onTap: () => controller.openNetwork(network.networkId),
                      onChanged: (value) =>
                          controller.toggleNetwork(network.networkId, value),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _PlatformSmsStatus extends StatelessWidget {
  const _PlatformSmsStatus({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: enabled
            ? colors.primaryContainer.withValues(alpha: .45)
            : colors.errorContainer.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (enabled ? colors.primary : colors.error).withValues(
            alpha: .28,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.sms_outlined : Icons.sms_failed_outlined,
            color: enabled ? colors.primary : colors.error,
          ),
          AppSpacing.hSm,
          Expanded(
            child: Text(
              enabled
                  ? 'إرسال الرسائل مفعّل من المنصة.'
                  : 'إرسال الرسائل موقوف من المنصة.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
