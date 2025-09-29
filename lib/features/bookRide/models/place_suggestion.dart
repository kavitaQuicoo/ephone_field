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
}
