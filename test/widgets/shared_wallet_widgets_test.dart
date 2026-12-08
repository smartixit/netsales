import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/images/custom_cached_image.dart';
import 'package:netsales/widgets/cards/custom_wallet_balance_card.dart';
import 'package:netsales/widgets/tables/custom_ledger_table.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  group('CustomLedgerTable', () {
    testWidgets(
      'includes horizontal padding in its scrollable width and renders custom cells',
      (tester) async {
        var wasRowTapped = false;

        await tester.pumpWidget(
          buildTestApp(
            SizedBox(
              width: 300,
              child: CustomLedgerTable(
                columns: const [
                  CustomLedgerColumn(label: 'الوصف', width: 80),
                  CustomLedgerColumn(
                    label: 'القيمة',
                    width: 70,
                    alignment: TextAlign.end,
                  ),
                ],
                groups: [
                  CustomLedgerGroup(
                    label: 'اليوم',
                    rows: [
                      CustomLedgerRow(
                        onTap: () => wasRowTapped = true,
                        cells: const [
                          CustomLedgerCell(
                            text: 'بيان الحركة',
                            child: Text('بيان الحركة'),
                          ),
                          CustomLedgerCell(text: '150.00'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        final scrollView = find.descendant(
          of: find.byType(CustomLedgerTable),
          matching: find.byType(SingleChildScrollView),
        );
        final tableWidth = tester
            .widgetList<SizedBox>(
              find.descendant(of: scrollView, matching: find.byType(SizedBox)),
            )
            .first
            .width;

        expect(tableWidth, 150 + (AppSpacing.sm * 2));
        expect(find.text('بيان الحركة'), findsOneWidget);
        expect(find.text('150.00'), findsOneWidget);

        await tester.tap(find.text('150.00'));
        expect(wasRowTapped, isTrue);
      },
    );
  });

  group('CustomButton.glass', () {
    testWidgets('renders the frosted surface and invokes its callback', (
      tester,
    ) async {
      var wasPressed = false;

      await tester.pumpWidget(
        buildTestApp(
          CustomButton.glass(
            text: 'إضافة سجل',
            prefix: Icons.add_rounded,
            tooltip: 'إضافة سجل جديد',
            onPressed: () => wasPressed = true,
          ),
        ),
      );

      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.byTooltip('إضافة سجل جديد'), findsOneWidget);

      await tester.tap(find.text('إضافة سجل'));
      await tester.pumpAndSettle();

      expect(wasPressed, isTrue);
    });

    testWidgets(
      'keeps a custom child content-sized instead of forcing an icon square',
      (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            CustomButton.glass(
              child: const Text('محتوى مخصص'),
              onPressed: () {},
            ),
          ),
        );

        expect(find.text('محتوى مخصص'), findsOneWidget);
        final button = tester.widget<CustomButton>(find.byType(CustomButton));
        // نقيس الزر نفسه لا غلاف الحركة الداخلي: زر الزجاج أصبح يعتمد
        // AnimatedScale بعد توحيد حالات التفاعل، وقياس الغلاف الداخلي
        // يجعل الاختبار هشاً أمام أي إعادة هيكلة للحركة.
        final buttonSize = tester.getSize(find.byType(CustomButton));
        expect(button.variant, AppButtonVariant.glass);
        expect(buttonSize.width, greaterThan(buttonSize.height));
      },
    );
  });

  group('CustomWalletBalanceCard', () {
    /// سطح الاختبار الافتراضي 800×600 يشوّه نسب ScreenUtil (`.w` تتضخم مقابل
    /// `.h`)، فتظهر تجاوزات لا وجود لها على جهاز حقيقي. نثبّت مقاسات هاتف.
    void usePhoneSurface(WidgetTester tester) {
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(375, 812) * 3.0;
      addTearDown(tester.view.reset);
    }

    Widget buildWalletCard({
      required double width,
      String? secondaryLogoUrl,
      VoidCallback? onAddRecord,
      String walletUuid = 'wallet-123456789',
    }) {
      return SizedBox(
        width: width,
        child: CustomWalletBalanceCard(
          title: 'محفظة نقطة البيع الرئيسية',
          subtitle: 'ضمن شبكة الاختبار',
          logoUrl: null,
          secondaryLogoUrl: secondaryLogoUrl,
          walletUuid: walletUuid,
          balance: 125000,
          currencyCode: 'ر.ي',
          isBalanceHidden: false,
          onToggleVisibility: () {},
          onRefresh: () {},
          onReport: () {},
          onAddRecord: onAddRecord,
        ),
      );
    }

    testWidgets(
      'lays out the complete card at a narrow mobile width',
      (tester) async {
        usePhoneSurface(tester);
        await tester.pumpWidget(buildTestApp(buildWalletCard(width: 280)));
        await tester.pump();

        expect(find.text('محفظة نقطة البيع الرئيسية'), findsOneWidget);
        expect(
          tester.getSize(find.byType(CustomWalletBalanceCard)).width,
          280,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('uses the wallet image as its only background asset', (
      tester,
    ) async {
      usePhoneSurface(tester);
      await tester.pumpWidget(buildTestApp(buildWalletCard(width: 340)));
      await tester.pump();

      final walletImage = tester
          .widgetList<Image>(
            find.descendant(
              of: find.byType(CustomWalletBalanceCard),
              matching: find.byType(Image),
            ),
          )
          .where((image) => image.image is AssetImage)
          .toList();

      expect(walletImage, hasLength(1));
      expect(
        (walletImage.single.image as AssetImage).assetName,
        'assets/images/wallet_bg.png',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'sizes itself from its content inside an unbounded-height sliver',
      (tester) async {
        usePhoneSurface(tester);
        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, _) => MaterialApp(
              theme: AppThemes.light,
              home: Scaffold(
                body: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [buildWalletCard(width: 340)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.byType(CustomWalletBalanceCard), findsOneWidget);
        expect(find.text('محفظة نقطة البيع الرئيسية'), findsOneWidget);
      },
    );

    testWidgets(
      'renders remote wallet logos through the shared cached image widget',
      (tester) async {
        usePhoneSurface(tester);
        await tester.pumpWidget(
          buildTestApp(
            buildWalletCard(
              width: 340,
              secondaryLogoUrl: 'https://example.com/network.png',
            ),
          ),
        );
        await tester.pump();

        final cachedImages = tester
            .widgetList<CustomCachedImage>(find.byType(CustomCachedImage))
            .toList();
        expect(cachedImages, hasLength(2));
        expect(
          cachedImages.map((image) => image.url),
          contains('https://example.com/network.png'),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'adapts all card sections across common mobile widths without flex errors',
      (tester) async {
        usePhoneSurface(tester);
        for (final width in [280.0, 320.0, 359.0, 360.0, 390.0, 430.0]) {
          await tester.pumpWidget(
            buildTestApp(
              buildWalletCard(
                width: width,
                secondaryLogoUrl: 'https://example.com/network.png',
                onAddRecord: () {},
              ),
            ),
          );
          await tester.pump();

          expect(find.byType(CustomWalletBalanceCard), findsOneWidget);
          expect(find.text('محفظة نقطة البيع الرئيسية'), findsOneWidget);
          expect(find.byTooltip('إضافة سجل'), findsOneWidget);
          expect(
            find.text('إضافة سجل'),
            findsNWidgets(width < 360 ? 0 : 1),
          );
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'keeps the footer stable when actions or wallet identifier are absent',
      (tester) async {
        usePhoneSurface(tester);
        await tester.pumpWidget(
          buildTestApp(
            buildWalletCard(
              width: 280,
              onAddRecord: null,
              walletUuid: '',
            ),
          ),
        );
        await tester.pump();

        expect(find.text('XXXXXXXXXX'), findsOneWidget);
        expect(find.byTooltip('نسخ رقم المحفظة'), findsNothing);
        expect(find.byTooltip('إضافة سجل'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
