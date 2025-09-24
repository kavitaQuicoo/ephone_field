class VehicleRequest {
  final String countryCode;
  final String stateCode;
  final List<Coordinate> coordinates;
  final String? dayType;
  final String? timeSlot;

  VehicleRequest({
    required this.countryCode,
    required this.stateCode,
    required this.coordinates,
    this.dayType,
    this.timeSlot,
  });

  Map<String, dynamic> toJson() {
    return {
      'countryCode': countryCode,
      'stateCode': stateCode,
      'coordinates': coordinates.map((coord) => coord.toJson()).toList(),

      'localDateTime': DateTime.now().toString(),
    };
  }
}

class VehicleEstimateRequest {
  final String countryCode;
  final String stateCode;
  final List<Coordinate> coordinates;
  final String? dayType;
  final String? timeSlot;
  final String vehicleGuid;
  final String? promoCode;

  VehicleEstimateRequest({
    required this.countryCode,
    required this.stateCode,
    required this.coordinates,
    this.dayType,
    this.timeSlot,
    required this.vehicleGuid,
    this.promoCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'promoCode': promoCode,
      'vehicleGuid': vehicleGuid,
      'countryCode': countryCode,
      'stateCode': stateCode,
      'coordinates': coordinates.map((coord) => coord.toJson()).toList(),

      'localDateTime': DateTime.now().toString(),
    };
  }
}

class Coordinate {
  final double lat;
  final double lng;
  final String label;
  final String address;

  Coordinate({
    required this.lat,
    required this.lng,
    required this.label,
    required this.address,
  });

  Map<String, dynamic> toJson() => {
    'lat': lat,
    'lng': lng,
    'label': label,
    'address': address,
  };
}
