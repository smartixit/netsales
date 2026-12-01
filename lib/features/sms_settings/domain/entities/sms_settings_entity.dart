import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_entity.dart';

class SmsSettingsEntity {
  SmsSettingsEntity({
    this.settingId,
    this.networkId,
    this.isEnabled,
    this.notifyReceipt,
    this.notifyPayment,
    this.notifyPosWithdraw,
    this.notifyExpense,
    this.notifySaleInvoice,
    this.notifyVoucherRequest,
    this.notifyLowBalance,
    this.notifyDailySummary,
    this.notifymonthlySummary,
    this.notifySubscriptionExpriy,
    this.useCustomGateway,
    this.smsGatewayEntity,
    this.createdAt,
    this.updatedAt,
  });

  final int? settingId;
  final int? networkId;
  final bool? isEnabled;
  final bool? notifyReceipt;
  final bool? notifyPayment;
  final bool? notifyPosWithdraw;
  final bool? notifyExpense;
  final bool? notifySaleInvoice;
  final bool? notifyVoucherRequest;
  final bool? notifyLowBalance;
  final bool? notifyDailySummary;
  final bool? notifymonthlySummary;
  final bool? notifySubscriptionExpriy;
  final bool? useCustomGateway;
  final SmsGatewayEntity? smsGatewayEntity;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
