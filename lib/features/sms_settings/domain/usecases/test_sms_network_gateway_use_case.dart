import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';

class TestSmsNetworkGatewayUseCase {
  const TestSmsNetworkGatewayUseCase(this._repository);
  final SmsSettingsRepository _repository;

  Future<void> call(int networkId, String phoneNumber) =>
      _repository.testGateway(networkId, phoneNumber);
}
