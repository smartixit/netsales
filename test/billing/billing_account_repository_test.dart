import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:netsales/features/billing/data/repositories/billing_repository_impl.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_contact_input_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_update_entity.dart';

void main() {
  test('maps network accounts and contacts into domain entities', () async {
    final remote = _BillingRemoteDataSource();
    final repository = BillingRepositoryImpl(remote);

    final accounts = await repository.getNetworkAccounts(4);

    expect(accounts, hasLength(1));
    expect(accounts.single, isA<BillingAccountEntity>());
    expect(accounts.single.billingAccountId, 8);
    expect(accounts.single.defaultCurrency.code, 'YER');
    expect(accounts.single.contacts, hasLength(1));
    expect(accounts.single.contacts.single.contactId, 19);
    expect(accounts.single.contacts.single.isPrimary, isTrue);
    expect(accounts.single.contacts.single.receivesInvoices, isTrue);
  });

  test('maps account detail response into a domain entity', () async {
    final repository = BillingRepositoryImpl(_BillingRemoteDataSource());

    final account = await repository.getAccount(8);

    expect(account.billingAccountId, 8);
    expect(account.legalName, 'Network legal name');
    expect(account.defaultCurrency.currencyId, 3);
  });

  test('maps typed account updates to the remote API contract', () async {
    final remote = _BillingRemoteDataSource();
    final repository = BillingRepositoryImpl(remote);

    final result = await repository.updateAccount(
      8,
      const BillingAccountUpdateEntity(
        legalName: 'Updated legal name',
        billingEmail: null,
        taxNumber: 'TAX-9',
        billingAddress: null,
        paymentTermsDays: 14,
      ),
    );

    expect(result.message, 'تم تحديث حساب الفوترة.');
    expect(remote.updatedAccountData, {
      'legal_name': 'Updated legal name',
      'billing_email': null,
      'tax_number': 'TAX-9',
      'billing_address': null,
      'payment_terms_days': 14,
    });
  });

  test('maps typed contact input and omits unspecified flags', () async {
    final remote = _BillingRemoteDataSource();
    final repository = BillingRepositoryImpl(remote);

    await repository.createContact(
      8,
      const BillingAccountContactInputEntity(
        name: 'Finance contact',
        email: 'finance@example.com',
        phone: '777000111',
        isPrimary: false,
        receivesInvoices: true,
      ),
    );
    await repository.updateContact(
      8,
      19,
      const BillingAccountContactInputEntity(
        name: 'Updated contact',
        email: null,
        phone: null,
      ),
    );

    expect(remote.createdContactData, {
      'name': 'Finance contact',
      'email': 'finance@example.com',
      'phone': '777000111',
      'is_primary': false,
      'receives_invoices': true,
    });
    expect(remote.updatedContactData, {
      'name': 'Updated contact',
      'email': null,
      'phone': null,
    });
  });
}

class _BillingRemoteDataSource implements BillingRemoteDataSource {
  Map<String, dynamic>? updatedAccountData;
  Map<String, dynamic>? createdContactData;
  Map<String, dynamic>? updatedContactData;

  static const _account = <String, dynamic>{
    'billing_account_id': 8,
    'network_id': 4,
    'account_number': 'BA-0008',
    'legal_name': 'Network legal name',
    'status': 'active',
    'payment_terms_days': 14,
    'default_currency': {
      'currency_id': 3,
      'code': 'YER',
      'name': 'Yemeni Rial',
      'decimal_places': 2,
      'is_active': true,
    },
    'contacts': [
      {
        'contact_id': 19,
        'name': 'Finance contact',
        'email': 'finance@example.com',
        'phone': '777000111',
        'is_primary': true,
        'receives_invoices': true,
      },
    ],
  };

  ApiResponse<Map<String, dynamic>> _success(
    Map<String, dynamic> data, {
    String message = 'تم تحديث حساب الفوترة.',
  }) => ApiResponse<Map<String, dynamic>>(
    success: true,
    message: message,
    data: data,
  );

  @override
  Future<ApiResponse<Map<String, dynamic>>> getNetworkAccounts(
    int networkId,
  ) async => _success({
    'data': {
      'data': [_account],
      'current_page': 1,
      'per_page': 25,
    },
  }, message: 'تم تحميل الحسابات.');

  @override
  Future<ApiResponse<Map<String, dynamic>>> getAccount(int accountId) async =>
      _success({'data': _account}, message: 'تم تحميل الحساب.');

  @override
  Future<ApiResponse<Map<String, dynamic>>> updateAccount(
    int accountId,
    Map<String, dynamic> data,
  ) async {
    updatedAccountData = data;
    return _success({'data': _account});
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> createContact(
    int accountId,
    Map<String, dynamic> data,
  ) async {
    createdContactData = data;
    return _success({'data': _account}, message: 'تمت إضافة جهة الاتصال.');
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> updateContact(
    int accountId,
    int contactId,
    Map<String, dynamic> data,
  ) async {
    updatedContactData = data;
    return _success({'data': _account}, message: 'تم تحديث جهة الاتصال.');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
