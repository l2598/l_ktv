enum CastDeviceType {
  chromecast,
  dlna,
  airplay,
  presentation,
}

class CastDevice {
  final String id;
  final String name;
  final CastDeviceType type;
  final String? model;
  final String? manufacturer;
  final String? iconUrl;

  CastDevice({
    required this.id,
    required this.name,
    required this.type,
    this.model,
    this.manufacturer,
    this.iconUrl,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CastDevice &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
