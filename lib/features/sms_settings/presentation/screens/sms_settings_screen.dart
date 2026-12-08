import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_settings_controller.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_network_tile.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_settings_switch_tile.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';

class SmsSettingsScreen extends GetView<SmsSettingsController> {
  const SmsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAppScaffold(
      appBarTitle: 'إعدادات الرسائل النصية',
      applyDefaultContentPadding: true,
      body: CustomRefreshablePage.slivers(
        maxContentWidth: 720,
        scrollKey: const PageStorageKey<String>('sms-settings-scroll'),
        onRefresh: () => controller.loadOverview(showNetworkSkeleton: true),
        slivers: [
          Obx(() {
            final overview = controller.overview.value;

            if (overview == null) {
              if (controller.isLoading.value) {
                return const SliverToBoxAdapter(
                  child: CustomStateView.loading(
                    presentation: CustomStatePresentation.skeletonOnly,
                    skeleton: CustomStateSkeleton(
                      layout: CustomStateSkeletonLayout.list,
                      itemCount: 3,
                      cardHeight: 118,
                      hasLeading: true,
                    ),
                  ),
                );
              }

              return SliverToBoxAdapter(
                child: CustomErrorState.boxed(
                  title: 'تعذر تحميل إعدادات الرسائل النصية',
                  subtitle:
                      controller.errorMessage.value ??
                      'لم يتم تحميل بيانات إعدادات الرسائل. حاول مرة أخرى.',
                  onRetry: controller.loadOverview,
                ),
              );
            }

            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: _PlatformSmsStatus(
                    enabled: overview.platformSmsEnabled,
                  ),
                ),
                SliverToBoxAdapter(child: AppSpacing.vMd),
                SliverToBoxAdapter(
                  child: SmsSettingsSwitchTile(
                    title: 'تفعيل الرسائل لجميع شبكاتك',
                    subtitle: 'تغيير حالة الإرسال لكل شبكاتك دفعة واحدة',
                    icon: Icons.sms_outlined,
                    value: overview.providerEnabled,
                    enabled:
                        !controller.isLoading.value &&
                        !controller.isMutating.value &&
                        overview.networks.isNotEmpty,
                    onChanged: controller.toggleProviderGlobal,
                  ),
                ),
                SliverToBoxAdapter(child: AppSpacing.vXl),
                SliverToBoxAdapter(
                  child: Text(
                    'الشبكات',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: AppSpacing.vSm),
                if (controller.isRefreshingNetworks.value)
                  const SliverToBoxAdapter(
                    child: CustomStateView.loading(
                      presentation: CustomStatePresentation.skeletonOnly,
                      skeleton: CustomStateSkeleton(
                        layout: CustomStateSkeletonLayout.list,
                        itemCount: 4,
                        cardHeight: 78,
                        maxColumns: 1,
                        hasLeading: true,
                      ),
                    ),
                  )
                else if (overview.networks.isEmpty)
                  const SliverToBoxAdapter(
                    child: CustomStateView.empty(
                      title: 'لا توجد شبكات',
                      subtitle: 'لا توجد شبكات مملوكة لحسابك حالياً.',
                      icon: Icons.cell_tower_rounded,
                    ),
                  )
                else
                  SliverList.separated(
                    itemCount: overview.networks.length,
                    separatorBuilder: (_, _) => AppSpacing.vSm,
                    itemBuilder: (context, index) {
                      final network = overview.networks[index];

                      return Obx(
                        () => SmsNetworkTile(
                          network: network,
                          platformSmsEnabled: overview.platformSmsEnabled,
                          isUpdating:
                              controller.isLoading.value ||
                              controller.isMutating.value,
                          onTap: () =>
                              controller.openNetwork(network.networkId),
                          onChanged: (value) => controller.toggleNetwork(
                            network.networkId,
                            value,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            );
          }),
        ],
      ),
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
