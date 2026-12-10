import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_feature_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_price_entity.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_plan_card.dart';

Widget _harness({required double width, required Widget child}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void _setViewport(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width * 2, 1800 * 2);
  tester.view.devicePixelRatio = 2;
}

BillingPlanEntity _growthPlan(BillingCurrencyEntity currency) =>
    BillingPlanEntity(
      planId: 4,
      planKey: 'growth',
      name: 'Growth',
      description: 'خطة تشغيلية متقدمة للشبكات.',
      isActive: true,
      versionNumber: 2,
      features: const [
        BillingPlanFeatureEntity(
          featureKey: 'max_pos',
          name: 'نقاط البيع',
          featureType: 'QUOTA',
        ),
        BillingPlanFeatureEntity(
          featureKey: 'max_members',
          name: 'أعضاء الشبكة',
          featureType: 'QUOTA',
        ),
      ],
      prices: [
        BillingPlanPriceEntity(
          priceId: 13,
          currency: currency,
          unitAmount: '66000.00',
          unitAmountMinor: 6600000,
          billingInterval: 'MONTH',
          billingIntervalLabel: 'شهري',
          isActive: true,
        ),
        BillingPlanPriceEntity(
          priceId: 14,
          currency: const BillingCurrencyEntity(
            currencyId: 4,
            code: 'USD',
            name: 'US Dollar',
            decimalPlaces: 2,
          ),
          unitAmount: '66.00',
          unitAmountMinor: 6600,
          billingInterval: 'MONTH',
          billingIntervalLabel: 'Monthly',
          isActive: true,
        ),
      ],
    );

void main() {
  const currency = BillingCurrencyEntity(
    currencyId: 3,
    code: 'YER',
    name: 'الريال اليمني',
    decimalPlaces: 2,
  );

  for (final width in [
    320.0,
    360.0,
    375.0,
    430.0,
    768.0,
    1024.0,
    1440.0,
  ]) {
    testWidgets('Billing plan card fits ${width.toInt()}dp', (tester) async {
      _setViewport(tester, width);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _harness(
          width: width,
          child: BillingPlanCard(
            plan: _growthPlan(currency),
            currencyId: currency.currencyId,
            isMutating: false,
            onSelectPrice: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Growth'), findsOneWidget);
      expect(find.text('شهري'), findsOneWidget);
      expect(find.text('Monthly'), findsNothing);
    });
  }
}
