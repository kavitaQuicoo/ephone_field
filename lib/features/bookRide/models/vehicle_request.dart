import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';

class VehicleRequest {
  final String countryCode;
  final String stateCode;
  final List<CoordinateInfo> coordinates;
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
  final List<CoordinateInfo> coordinates;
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
  final List<CoordinateInfo> coordinates;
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


