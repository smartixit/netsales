import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/widgets/cards/custom_metric_card_data.dart';
import 'package:netsales/widgets/cards/custom_metric_display_card.dart';
import 'package:netsales/widgets/indicators/custom_amount_to_words_banner.dart';
import 'package:netsales/widgets/layouts/custom_grid_view.dart';

/// شبكة المؤشرات المالية والتشغيلية الموحدة لصفحات التفاصيل (CustomDocumentMetricsStrip)
///
/// تجسد المعايير العالمية في التسلسل الهرمي للمؤشرات والبيانات المحورية:
/// - بطاقات قياس متجاوبة مع عمق لوني ناعم وأرقام بخصائص جدولية موحدة [FontFeature.tabularFigures].
/// - تكيف تلقائي عبر [LayoutBuilder] للشبكات المدمجة (< 520) وشاشات الأجهزة اللوحية والمكتبية.
/// - دعم مدمج لشريط تفقيط المبلغ المالي المعتمد [CustomAmountToWordsBanner] عند تمرير [amountForWords].
class CustomDocumentMetricsStrip extends StatelessWidget {
  const CustomDocumentMetricsStrip({
    super.key,
    required this.metrics,
    this.amountForWords,
    this.currencyCode = 'YER',
  });

  final List<CustomMetricCardData> metrics;
  final double? amountForWords;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    if (metrics.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        CustomGridView<CustomMetricCardData>(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          mainAxisSpacing: 5,
          crossAxisSpacing: 5,
          minItemWidth: 150,
          maxItemWidth: 200,
          items: metrics,
          itemBuilder: (context, item, index) {
            return CustomMetricDisplayCard(data: item);
          },
        ),

        // شريط التفقيط المالي إن وجد
        if (amountForWords != null && amountForWords! > 0) ...[
          AppSpacing.vSm,
          CustomAmountToWordsBanner(
            amount: amountForWords!,
            currencyCode: currencyCode,
          ),
        ],
      ],
    );
  }
}
