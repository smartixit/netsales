import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/features/expenses/domain/entities/new_expense_item_input_entity.dart';
import 'package:netsales/features/expenses/domain/usecases/create_expense_use_case.dart';
import 'package:netsales/features/expenses/domain/usecases/update_expense_use_case.dart';
import 'package:netsales/features/expenses/presentation/controllers/network_expense_form_controller.dart';
import 'package:netsales/features/expenses/domain/repositories/expense_repository.dart';

class _ExpenseRepositoryStub implements ExpenseRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NetworkExpenseFormController controller;

  setUp(() {
    Get.testMode = true;
    controller = Get.put(
      NetworkExpenseFormController(
        createExpenseUseCase: CreateExpenseUseCase(_ExpenseRepositoryStub()),
        updateExpenseUseCase: UpdateExpenseUseCase(_ExpenseRepositoryStub()),
      ),
    );
  });

  tearDown(() async {
    await Get.delete<NetworkExpenseFormController>(force: true);
    Get.testMode = false;
  });

  testWidgets(
    'saves an expense item when CustomAmountField formatted the amount with thousands separators',
    (tester) async {
      controller.prepareAddItemSheet();
      controller.sheetStatementController.text = 'صيانة الشبكة';
      controller.sheetAmountController.text = '1,250.50';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: controller.sheetFormKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: controller.sheetStatementController,
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? 'required' : null,
                  ),
                  TextFormField(
                    controller: controller.sheetAmountController,
                    validator: (value) {
                      final normalized = value?.replaceAll(',', '').trim() ?? '';
                      final amount = double.tryParse(normalized);
                      return amount == null || amount <= 0 ? 'invalid' : null;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(controller.saveSheetItem(), isTrue);
      expect(controller.items, hasLength(1));
      expect(
        controller.items.single,
        const NewExpenseItemInputEntity(
          itemStatement: 'صيانة الشبكة',
          itemAmount: 1250.50,
        ),
      );
      expect(controller.totalAmount.value, 1250.50);
    },
  );
}
