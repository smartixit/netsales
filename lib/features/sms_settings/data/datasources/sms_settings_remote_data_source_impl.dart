import 'package:netsales/core/constants/api_constants.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/core/services/api_service.dart';
import 'package:netsales/features/sms_settings/data/datasources/sms_settings_remote_data_source.dart';
import 'package:netsales/features/sms_settings/data/models/sms_gateway_test_result_model.dart';
import 'package:netsales/features/sms_settings/data/models/sms_network_settings_model.dart';
import 'package:netsales/features/sms_settings/data/models/sms_provider_global_update_model.dart';
import 'package:netsales/features/sms_settings/data/models/sms_settings_overview_model.dart';
import 'package:netsales/features/sms_settings/data/models/test_sms_network_gateway_request_model.dart';
import 'package:netsales/features/sms_settings/data/models/update_sms_network_settings_request_model.dart';
import 'package:netsales/features/sms_settings/data/models/update_sms_provider_global_request_model.dart';

class SmsSettingsRemoteDataSourceImpl implements SmsSettingsRemoteDataSource {
  const SmsSettingsRemoteDataSourceImpl();

  @override
  Future<ApiResponse<SmsSettingsOverviewModel>> getOverview() {
    return ApiService.instance.get<SmsSettingsOverviewModel>(
      ApiConstants.smsSettingsOverview,
      fromJson: (json) => SmsSettingsOverviewModel.fromJson(
        Map<String, dynamic>.from(json as Map),
      ),
    );
  }

  @override
  Future<ApiResponse<SmsProviderGlobalUpdateModel>> updateProviderGlobal(
    UpdateSmsProviderGlobalRequestModel request,
  ) {
    return ApiService.instance.put<SmsProviderGlobalUpdateModel>(
      ApiConstants.smsSettingsUpdateGlobal,
      data: request.toJson(),
      fromJson: (json) => SmsProviderGlobalUpdateModel.fromJson(
        Map<String, dynamic>.from(json as Map),
      ),
    );
  }

  @override
  Future<ApiResponse<SmsNetworkSettingsModel>> getNetworkSettings(
    int networkId,
  ) {
    return ApiService.instance.get<SmsNetworkSettingsModel>(
      ApiConstants.smsSettingsNetwork(networkId),
      fromJson: (json) => SmsNetworkSettingsModel.fromJson(
        Map<String, dynamic>.from(json as Map),
      ),
    );
  }

  @override
  Future<ApiResponse<SmsNetworkSettingsModel>> updateNetworkSettings(
    int networkId,
    UpdateSmsNetworkSettingsRequestModel request,
  ) {
    return ApiService.instance.put<SmsNetworkSettingsModel>(
      ApiConstants.smsSettingsUpdateNetwork(networkId),
      data: request.toJson(),
      fromJson: (json) => SmsNetworkSettingsModel.fromJson(
        Map<String, dynamic>.from(json as Map),
      ),
    );
  }

  @override
  Future<ApiResponse<SmsGatewayTestResultModel>> testGateway(
    int networkId,
    TestSmsNetworkGatewayRequestModel request,
  ) {
    return ApiService.instance.post<SmsGatewayTestResultModel>(
      ApiConstants.smsSettingsTest(networkId),
      data: request.toJson(),
      fromJson: (json) => SmsGatewayTestResultModel.fromJson(
        Map<String, dynamic>.from(json as Map),
        responseMessage: '',
      ),
    );
  }
}
