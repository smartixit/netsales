import 'package:netsales/features/sms_settings/domain/entities/sms_network_entity.dart';

class SmsSettingsOverviewEntity {
  const SmsSettingsOverviewEntity({
    required this.platformSmsEnabled,
    required this.providerEnabled,
    required this.networks,
  });

  final bool platformSmsEnabled;
  final bool providerEnabled;
  final List<SmsNetworkEntity> networks;
}
