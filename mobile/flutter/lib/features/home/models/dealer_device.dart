class DealerDevice {
  const DealerDevice({
    required this.id,
    required this.name,
    this.model,
    this.firmwareVersion,
    this.batteryPercentage,
    this.powerStatus,
  });

  final String id;
  final String name;
  final String? model;
  final String? firmwareVersion;
  final int? batteryPercentage;
  final String? powerStatus;
}
