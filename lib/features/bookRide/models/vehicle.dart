class Vehicle {
  final String vehicleGuid;
  final String vehicleType;
  final String vehicleDesc;
  final String maxPassengers;
  final double baseFare;
  final int driversCount;
  final double estimatedFare;
  
  static int totalRecords = 0;
  static double totalDistanceKm = 0.0;
  static double totalDurationMin = 0.0;

  Vehicle({
    required this.vehicleGuid,
    required this.vehicleType,
    required this.vehicleDesc,
    required this.maxPassengers,
    required this.baseFare,
    required this.driversCount,
    required this.estimatedFare,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      vehicleGuid: json['vehicleGuid']?.toString() ?? '',
      vehicleType: json['vehicleType']?.toString() ?? '',
      vehicleDesc: json['vehicleDesc']?.toString() ?? '',
      maxPassengers: json['maxPassengers']?.toString() ?? '0',
      baseFare: (json['baseFare'] as num?)?.toDouble() ?? 0.0,
      driversCount: (json['driversCount'] as num?)?.toInt() ?? 0,
      estimatedFare: (json['estimatedFare'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicleGuid': vehicleGuid,
      'vehicleType': vehicleType,
      'vehicleDesc': vehicleDesc,
      'maxPassengers': maxPassengers,
      'baseFare': baseFare,
      'driversCount': driversCount,
      'estimatedFare': estimatedFare,
    };
  }

  static void updateTotalsFromJson(Map<String, dynamic> json) {
    totalRecords = (json['totalRecords'] as num?)?.toInt() ?? 0;
    totalDistanceKm = (json['distanceKm'] as num?)?.toDouble() ?? 0.0;
    totalDurationMin = (json['durationMin'] as num?)?.toDouble() ?? 0.0;
  }
}