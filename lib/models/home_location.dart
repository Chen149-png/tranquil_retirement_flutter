class HomeLocation {
  final String address;
  final double latitude;
  final double longitude;
  final DateTime updateTime;
  final int radius; // 围栏半径（米），默认 500

  HomeLocation({
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.updateTime,
    this.radius = 500,
  });

  Map<String, dynamic> toJson() => {
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'update_time': updateTime.toIso8601String(),
        'radius': radius,
      };

  factory HomeLocation.fromJson(Map<String, dynamic> json) {
    return HomeLocation(
      address: json['address'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      updateTime:
          DateTime.tryParse(json['update_time'] ?? '') ?? DateTime.now(),
      radius: (json['radius'] as num?)?.toInt() ?? 500,
    );
  }

  HomeLocation copyWith({
    String? address,
    double? latitude,
    double? longitude,
    DateTime? updateTime,
    int? radius,
  }) {
    return HomeLocation(
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      updateTime: updateTime ?? this.updateTime,
      radius: radius ?? this.radius,
    );
  }
}
