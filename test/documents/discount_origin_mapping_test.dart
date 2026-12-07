import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/invoices/data/models/invoice_item_model.dart';
import 'package:netsales/features/requests/data/models/request_item_model.dart';

void main() {
  group('Document discount origin mapping', () {
    test('invoice item preserves a custom discount origin from the API', () {
      final item = InvoiceItemModel.fromJson({
        'item_id': 1,
        'invoice_id': 10,
        'package_id': 20,
        'voucher_price': 1000,
        'voucher_count': 5,
        'item_discount': 12,
        'is_custom_discount': true,
        'item_total_amount': 4400,
      });

      expect(item.isCustomDiscount, isTrue);
    });

    test('request item preserves a contractual discount origin from the API', () {
      final item = RequestItemModel.fromJson({
        'item_id': 2,
        'request_id': 11,
        'package_id': 21,
        'voucher_price': 1000,
        'voucher_count': 5,
        'item_discount': 10,
        'is_custom_discount': false,
        'item_total_amount': 4500,
      });

      expect(item.isCustomDiscount, isFalse);
    });

    test('legacy transaction items keep their unknown discount origin', () {
      final invoiceItem = InvoiceItemModel.fromJson({
        'item_id': 3,
        'invoice_id': 12,
        'package_id': 22,
        'voucher_price': 1000,
        'voucher_count': 5,
        'item_discount': 10,
        'item_total_amount': 4500,
      });
      final requestItem = RequestItemModel.fromJson({
        'item_id': 4,
        'request_id': 13,
        'package_id': 23,
        'voucher_price': 1000,
        'voucher_count': 5,
        'item_discount': 10,
        'item_total_amount': 4500,
      });

      expect(invoiceItem.isCustomDiscount, isNull);
      expect(requestItem.isCustomDiscount, isNull);
    });
  });
}
