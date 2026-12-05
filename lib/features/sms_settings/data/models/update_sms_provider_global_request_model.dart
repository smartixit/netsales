class UpdateSmsProviderGlobalRequestModel {
  const UpdateSmsProviderGlobalRequestModel({required this.enabled});

  final bool enabled;

  Map<String, dynamic> toJson() => {'enabled': enabled};
}
