import 'package:netsales/core/constants/api_constants.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/core/services/api_service.dart';
import 'package:netsales/features/sms_settings/data/datasources/sms_settings_remote_data_source.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_settings_overview_entity.dart';

class SmsSettingsRemoteDataSourceImpl implements SmsSettingsRemoteDataSource {
  const SmsSettingsRemoteDataSourceImpl();

  @override
  Future<SmsSettingsOverviewEntity> getOverview() async {
    final ApiResponse<SmsSettingsOverviewEntity> response = await ApiService
        .instance
        .get<SmsSettingsOverviewEntity>(
          ApiConstants.smsSettingsOverview,
          fromJson: (json) => SmsSettingsOverviewEntity.fromJson(
            Map<String, dynamic>.from(json as Map),
          ),
        );
    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isEmpty
            ? 'تعذر تحميل إعدادات الرسائل.'
            : response.message,
      );
    }
    return response.data!;
  }

  @override
  Future<void> updateProviderGlobal(bool enabled) async {
    final response = await ApiService.instance.put<Map<String, dynamic>>(
      ApiConstants.smsSettingsUpdateGlobal,
      data: {'enabled': enabled},
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
    );
    if (!response.success) {
      throw AppException(
        response.message.isEmpty
            ? 'تعذر تحديث إعدادات جميع الشبكات.'
            : response.message,
      );
    }
  }

  @override
  Future<SmsNetworkSettingsEntity> getNetworkSettings(int networkId) async {
    final response = await ApiService.instance.get<SmsNetworkSettingsEntity>(
      ApiConstants.smsSettingsNetwork(networkId),
      fromJson: (dynamic json) => SmsNetworkSettingsEntity.fromJson(
        Map<String, dynamic>.from(json as Map),
      ),
    );
    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isEmpty
            ? 'تعذر تحميل إعدادات الشبكة.'
            : response.message,
      );
    }
    return response.data!;
  }

  @override
  Future<SmsNetworkSettingsEntity> updateNetworkSettings(
    int networkId,
    Map<String, dynamic> changes,
  ) async {
    final response = await ApiService.instance.put<SmsNetworkSettingsEntity>(
      ApiConstants.smsSettingsUpdateNetwork(networkId),
      data: changes,
      fromJson: (json) => SmsNetworkSettingsEntity.fromJson(
        Map<String, dynamic>.from(json as Map),
      ),
    );
    if (!response.success || response.data == null) {
      throw AppException(
        response.message.isEmpty
            ? 'تعذر حفظ إعدادات الشبكة.'
            : response.message,
      );
    }
    return response.data!;
  }

  @override
  Future<void> testGateway(int networkId, String phoneNumber) async {
    final response = await ApiService.instance.post<Map<String, dynamic>>(
      ApiConstants.smsSettingsTest(networkId),
      data: {'phone_number': phoneNumber},
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
    );
    if (!response.success) {
      throw AppException(
        response.message.isEmpty
            ? 'تعذر اختبار بوابة الرسائل.'
            : response.message,
      );
    }
  }
}
