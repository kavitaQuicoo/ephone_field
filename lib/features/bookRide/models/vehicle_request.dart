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

class EstimateRequestUpdate {
  final String countryCode;
  final String stateCode;
  final List<Coordinate> coordinates;
  final String? dayType;
  final String? timeSlot;
  final String estimateGuid;
  final String vehicleGuid;

  EstimateRequestUpdate({
    required this.countryCode,
    required this.stateCode,
    required this.coordinates,
    this.dayType,
    this.timeSlot,
    required this.estimateGuid,
    required this.vehicleGuid,
  });

  Map<String, dynamic> toJson() {
    return {
      'countryCode': countryCode,
      'stateCode': stateCode,
      'coordinates': coordinates.map((coord) => coord.toJson()).toList(),
      'dayType': dayType,
      'timeSlot': timeSlot,
      'estimateGuid': estimateGuid,
      'vehicleGuid': vehicleGuid,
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
  final String distanceKm; // in kilometers

  Coordinate({
    required this.lat,
    required this.lng,
    required this.label,
    required this.address,
    required this.distanceKm,
  });

  Map<String, dynamic> toJson() => {
    'lat': lat,
    'lng': lng,
    'label': label,
    'address': address,
    'distance': distanceKm,
  };
}
