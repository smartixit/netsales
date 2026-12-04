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

  factory SmsSettingsOverviewEntity.fromJson(Map<String, dynamic> json) {
    final platform = json['platform'] is Map
        ? Map<String, dynamic>.from(json['platform'] as Map)
        : <String, dynamic>{};
    final provider = json['provider'] is Map
        ? Map<String, dynamic>.from(json['provider'] as Map)
        : <String, dynamic>{};
    final rows = json['networks'] is List ? json['networks'] as List : const [];

    return SmsSettingsOverviewEntity(
      platformSmsEnabled: platform['sms_enabled'] == true,
      providerEnabled: provider['enabled'] == true,
      networks: rows
          .whereType<Map>()
          .map(
            (row) => SmsNetworkEntity.fromJson(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false),
    );
  }
}
