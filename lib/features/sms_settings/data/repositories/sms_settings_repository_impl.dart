import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/features/sms_settings/data/datasources/sms_settings_remote_data_source.dart';
import 'package:netsales/features/sms_settings/data/models/test_sms_network_gateway_request_model.dart';
import 'package:netsales/features/sms_settings/data/models/update_sms_network_settings_request_model.dart';
import 'package:netsales/features/sms_settings/data/models/update_sms_provider_global_request_model.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_test_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_provider_global_update_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_settings_overview_entity.dart';
import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';

class SmsSettingsRepositoryImpl implements SmsSettingsRepository {
  SmsSettingsRepositoryImpl(this._remoteDataSource);

  final SmsSettingsRemoteDataSource _remoteDataSource;

  @override
  Future<SmsSettingsOverviewEntity> getOverview() async {
    final response = await _remoteDataSource.getOverview();
    if (!response.success || response.data == null) {
      throw _failure(response.message, 'تعذر تحميل إعدادات الرسائل.');
    }
    return response.data!;
  }

  @override
  Future<SmsProviderGlobalUpdateResultEntity> updateProviderGlobal(
    bool enabled,
  ) async {
    final response = await _remoteDataSource.updateProviderGlobal(
      UpdateSmsProviderGlobalRequestModel(enabled: enabled),
    );
    if (!response.success || response.data == null) {
      throw _failure(response.message, 'تعذر تحديث إعدادات جميع الشبكات.');
    }

    return SmsProviderGlobalUpdateResultEntity(
      enabled: response.data!.enabled,
      updatedNetworks: response.data!.updatedNetworks,
      message: response.message,
    );
  }

  @override
  Future<SmsNetworkSettingsEntity> getNetworkSettings(int networkId) async {
    final response = await _remoteDataSource.getNetworkSettings(networkId);
    if (!response.success || response.data == null) {
      throw _failure(response.message, 'تعذر تحميل إعدادات الشبكة.');
    }
    return response.data!;
  }

  @override
  Future<SmsNetworkSettingsUpdateResultEntity> updateNetworkSettings(
    int networkId,
    SmsNetworkSettingsUpdateEntity update,
  ) async {
    final request = UpdateSmsNetworkSettingsRequestModel(update);
    final response = await _remoteDataSource.updateNetworkSettings(
      networkId,
      request,
    );
    if (!response.success || response.data == null) {
      throw _failure(response.message, 'تعذر حفظ إعدادات الشبكة.');
    }

    return SmsNetworkSettingsUpdateResultEntity(
      settings: response.data!,
      message: response.message,
    );
  }

  @override
  Future<SmsGatewayTestResultEntity> testGateway(
    int networkId,
    String phoneNumber,
  ) async {
    final response = await _remoteDataSource.testGateway(
      networkId,
      TestSmsNetworkGatewayRequestModel(phoneNumber: phoneNumber),
    );
    if (!response.success || response.data == null) {
      throw _failure(response.message, 'تعذر اختبار بوابة الرسائل.');
    }

    return SmsGatewayTestResultEntity(
      networkId: response.data!.networkId,
      phoneNumber: response.data!.phoneNumber,
      sent: response.data!.sent,
      message: response.message,
    );
  }

  AppException _failure(String message, String fallback) {
    return AppException(message.trim().isEmpty ? fallback : message);
  }
}
