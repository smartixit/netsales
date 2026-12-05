import 'package:netsales/features/sms_settings/data/models/sms_network_model.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_settings_overview_entity.dart';

/// Maps the platform/provider/network envelope returned by GET /sms-settings.
class SmsSettingsOverviewModel extends SmsSettingsOverviewEntity {
  const SmsSettingsOverviewModel({
    required super.platformSmsEnabled,
    required super.providerEnabled,
    required super.networks,
  });

  factory SmsSettingsOverviewModel.fromJson(Map<String, dynamic> json) {
    final rawPlatform = json['platform'];
    final platform = rawPlatform is Map
        ? Map<String, dynamic>.from(rawPlatform)
        : const <String, dynamic>{};
    final rawProvider = json['provider'];
    final provider = rawProvider is Map
        ? Map<String, dynamic>.from(rawProvider)
        : const <String, dynamic>{};
    final rawNetworks = json['networks'];

    return SmsSettingsOverviewModel(
      platformSmsEnabled: platform['sms_enabled'] == true,
      providerEnabled: provider['enabled'] == true,
      networks: rawNetworks is List
          ? rawNetworks
                .whereType<Map>()
                .map(
                  (row) => SmsNetworkModel.fromJson(
                    Map<String, dynamic>.from(row),
                  ),
                )
                .toList(growable: false)
          : const [],
    );
  }
}
