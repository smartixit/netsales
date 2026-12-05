import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_test_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';

class TestSmsNetworkGatewayUseCase {
  const TestSmsNetworkGatewayUseCase(this._repository);

  final SmsSettingsRepository _repository;

  Future<SmsGatewayTestResultEntity> call(int networkId, String phoneNumber) =>
      _repository.testGateway(networkId, phoneNumber);
}
