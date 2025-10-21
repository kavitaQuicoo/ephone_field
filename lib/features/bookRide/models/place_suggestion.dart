class PlaceSuggestion {
  final String name;
  final String address;
  final double? latitude;
  final double? longitude;
  final String? distance;

  const PlaceSuggestion({
    required this.name,
    required this.address,
    this.distance,
    this.latitude,
    this.longitude,
  });

  PlaceSuggestion copyWith({
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    String? distance,
  }) {
    return PlaceSuggestion(
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      distance: distance ?? this.distance,
    );
  }

  // Add JSON serialization methods
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'distance': distance,
    };
  }

  factory PlaceSuggestion.fromJson(Map<String, dynamic> json) {
    return PlaceSuggestion(
      name: json['name'] as String,
      address: json['address'] as String,
      latitude: json['latitude'] as double?,
      longitude: json['longitude'] as double?,
      distance: json['distance'] as String?,
    );
  }
}
