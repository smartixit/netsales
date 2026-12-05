import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/features/sms_settings/data/models/sms_gateway_test_result_model.dart';
import 'package:netsales/features/sms_settings/data/models/sms_network_settings_model.dart';
import 'package:netsales/features/sms_settings/data/models/sms_provider_global_update_model.dart';
import 'package:netsales/features/sms_settings/data/models/sms_settings_overview_model.dart';
import 'package:netsales/features/sms_settings/data/models/test_sms_network_gateway_request_model.dart';
import 'package:netsales/features/sms_settings/data/models/update_sms_network_settings_request_model.dart';
import 'package:netsales/features/sms_settings/data/models/update_sms_provider_global_request_model.dart';

abstract interface class SmsSettingsRemoteDataSource {
  Future<ApiResponse<SmsSettingsOverviewModel>> getOverview();

  Future<ApiResponse<SmsProviderGlobalUpdateModel>> updateProviderGlobal(
    UpdateSmsProviderGlobalRequestModel request,
  );

  Future<ApiResponse<SmsNetworkSettingsModel>> getNetworkSettings(
    int networkId,
  );

  Future<ApiResponse<SmsNetworkSettingsModel>> updateNetworkSettings(
    int networkId,
    UpdateSmsNetworkSettingsRequestModel request,
  );

  Future<ApiResponse<SmsGatewayTestResultModel>> testGateway(
    int networkId,
    TestSmsNetworkGatewayRequestModel request,
  );
}
