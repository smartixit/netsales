class SmsProviderGlobalUpdateResultEntity {
  const SmsProviderGlobalUpdateResultEntity({
    required this.enabled,
    required this.updatedNetworks,
    required this.message,
  });

  final bool enabled;
  final int updatedNetworks;
  final String message;
}
