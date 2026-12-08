import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/reports/presentation/controllers/operational_reports_controller.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_catalog.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_actions_bar.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_active_filters_strip.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_records_list.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_scope_selector.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_export_status_panel.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_studio_workspace.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_summary_and_charts.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_type_selector.dart';
import 'package:netsales/widgets/cards/custom_page_hero_card.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/indicators/custom_segmented_bar.dart';

class OperationalReportsScreen extends GetView<OperationalReportsController> {
  const OperationalReportsScreen({
    required this.networkId,
    required this.isNetworkWorkspace,
    this.posId,
    this.organizationName,
    this.logoUrl,
    this.embedded = false,
    this.showHeroCard = true,
    this.initialReportType,
    this.controllerTag,
    this.reportSheetMode = false,
    super.key,
  });

  final String? controllerTag;
  final bool reportSheetMode;

  @override
  String? get tag => controllerTag;

  final int? networkId;
  final int? posId;
  final String? organizationName;
  final String? logoUrl;
  final bool isNetworkWorkspace;
  final bool embedded;
  final bool showHeroCard;
  final OperationalReportType? initialReportType;

  @override
  Widget build(BuildContext context) {
    if (!reportSheetMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(
          controller.configureScope(
            networkId: networkId,
            posId: posId,
            isNetworkWorkspace: isNetworkWorkspace,
            organizationName: organizationName,
            logoUrl: logoUrl,
            preferredType: initialReportType,
          ),
        );
      });
    }

    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHeroCard) ...[
              CustomPageHeroCard(
                title: 'التقارير التشغيلية',
                subtitle: organizationName?.trim().isNotEmpty == true
                    ? '${organizationName!} • بيانات موثقة من الخادم مع تقارير PDF تنفيذية'
                    : 'بيانات موثقة من الخادم، مع تصفية وتصدير PDF و CSV حسب الصلاحيات.',
                icon: Icons.analytics_rounded,
              ),
              AppSpacing.vMd,
            ],
            Expanded(
              child: Obx(() {
                if (!reportSheetMode && !controller.hasNetworkScope) {
                  return const CustomEmptyState.boxed(
                    title: 'حدد مساحة العمل أولاً',
                    subtitle: 'اختر شبكة أو نقطة بيع مصرحاً بها حتى يمكن تحميل تقاريرها.',
                    icon: Icons.business_outlined,
                  );
                }
                if (controller.isLoadingCatalog.value) {
                  return const CustomStateView.loading(
                    presentation: CustomStatePresentation.skeletonOnly,
                    skeleton: CustomStateSkeleton(
                      layout: CustomStateSkeletonLayout.list,
                      itemCount: 4,
                      cardHeight: 72,
                    ),
                  );
                }
                final catalogFailure = controller.catalogError.value;
                if (catalogFailure != null) {
                  return CustomErrorState.compact(
                    title: 'تعذر تحميل تعريفات التقارير',
                    subtitle: catalogFailure,
                    onRetry: controller.retryReportCatalog,
                  );
                }
                final types = controller.availableTypes;
                if (types.isEmpty) {
                  return const CustomEmptyState.boxed(
                    title: 'لا توجد تقارير متاحة',
                    subtitle: 'لا توجد لديك صلاحية لعرض أي من التقارير التشغيلية في مساحة العمل الحالية.',
                    icon: Icons.lock_outline_rounded,
                  );
                }
                final entry = controller.selectedReportEntry;
                if (entry == null) {
                  return const CustomEmptyState.boxed(
                    title: 'جارٍ تجهيز التقارير',
                    subtitle: 'يتم تحميل تعريفات التقارير المصرح بها.',
                    icon: Icons.pending_outlined,
                  );
                }
                if (reportSheetMode) {
                  return _OperationalReportWorkspace(
                    controller: controller,
                    entry: entry,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!controller.isReportTypeLocked) ...[
                      OperationalReportTypeSelector(
                        controller: controller,
                        types: types,
                      ),
                      AppSpacing.vSm,
                    ],
                    OperationalReportScopeSelector(controller: controller),
                    OperationalReportExportStatusPanel(controller: controller),
                    AppSpacing.vXs,
                    CustomSegmentedBar(
                      selectedIndex: controller.activeReportPane.value,
                      onSegmentChanged: controller.selectReportPane,
                      items: const [
                        CustomSegmentItem(
                          label: 'إعداد',
                          icon: Icons.tune_rounded,
                        ),
                        CustomSegmentItem(
                          label: 'ملخص',
                          icon: Icons.insights_rounded,
                        ),
                        CustomSegmentItem(
                          label: 'سجلات',
                          icon: Icons.receipt_long_rounded,
                        ),
                      ],
                      compact: true,
                    ),
                    AppSpacing.vMd,
                    Expanded(
                      child: switch (controller.activeReportPane.value) {
                        0 => OperationalReportStudioWorkspace(
                          controller: controller,
                          entry: entry,
                        ),
                        1 => _ReportSummaryPane(controller: controller),
                        _ => _ReportRecordsPane(controller: controller),
                      },
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
    return embedded ? content : CustomAppScaffold(body: content);
  }
}

class _ReportSummaryPane extends StatelessWidget {
  const _ReportSummaryPane({required this.controller});
  final OperationalReportsController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        OperationalReportActionsBar(controller: controller),
        OperationalReportActiveFiltersStrip(controller: controller),
        AppSpacing.vSm,
        Expanded(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: OperationalReportSummaryAndCharts(controller: controller),
          ),
        ),
      ],
    );
  }
}

class _ReportRecordsPane extends StatelessWidget {
  const _ReportRecordsPane({required this.controller});
  final OperationalReportsController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        OperationalReportActionsBar(controller: controller),
        OperationalReportActiveFiltersStrip(controller: controller),
        AppSpacing.vSm,
        Expanded(child: OperationalReportRecordsList(controller: controller)),
      ],
    );
  }
}

class _OperationalReportWorkspace extends StatelessWidget {
  const _OperationalReportWorkspace({
    required this.controller,
    required this.entry,
  });

  final OperationalReportsController controller;
  final OperationalReportCatalogEntry entry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OperationalReportExportStatusPanel(controller: controller),
        AppSpacing.vXs,
        Expanded(
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomSegmentedBar(
                  selectedIndex: controller.activeReportPane.value,
                  onSegmentChanged: controller.selectReportPane,
                  items: const [
                    CustomSegmentItem(label: 'إعداد', icon: Icons.tune_rounded),
                    CustomSegmentItem(
                      label: 'ملخص',
                      icon: Icons.insights_rounded,
                    ),
                    CustomSegmentItem(
                      label: 'سجلات',
                      icon: Icons.receipt_long_rounded,
                    ),
                  ],
                  compact: true,
                ),
                AppSpacing.vMd,
                Expanded(
                  child: switch (controller.activeReportPane.value) {
                    0 => OperationalReportStudioWorkspace(
                      controller: controller,
                      entry: entry,
                    ),
                    1 => _ReportSummaryPane(controller: controller),
                    _ => _ReportRecordsPane(controller: controller),
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
