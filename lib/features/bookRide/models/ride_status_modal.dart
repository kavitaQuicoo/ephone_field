import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';

class RideStatusModel {
  final int? responseCode;
  final String? message;
  final RideData? data;

  RideStatusModel({
    this.responseCode,
    this.message,
    this.data,
  });

  factory RideStatusModel.fromJson(Map<String, dynamic> json) {
    return RideStatusModel(
      responseCode: json['responseCode'] as int?,
      message: json['message'] as String?,
      data: json['data'] != null ? RideData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "responseCode": responseCode,
      "message": message,
      "data": data?.toJson(),
    };
  }
}

class RideData {
  final String? rideGuid;
  final String? bookedAt;
  final String? arrivedAt;
  final String? startedAt;
  final String? completedAt;
  final String? status;
  final Driver? driver;
  final Vehicle? vehicle;
  final List<CoordinateInfo>? coordinates;
  final double? totalFare;
  final String? currency;
  final String? otp;
  final String? rideCompletedMins;
  final String? vehicleType;
  final String? paymentBrand;
  final String? paymentLast4;

  RideData({
    this.paymentLast4,
    this.paymentBrand,
    this.vehicleType,
    this.rideGuid,
    this.bookedAt,
    this.arrivedAt,
    this.startedAt,
    this.completedAt,
    this.status,
    this.driver,
    this.vehicle,
    this.coordinates,
    this.totalFare,
    this.currency,
    this.otp,
    this.rideCompletedMins,
  });

  factory RideData.fromJson(Map<String, dynamic> json) {
    return RideData(
      paymentLast4: _asString(json['paymentLast4']),
      paymentBrand: _asString(json['paymentBrand']),
      vehicleType: _asString(json['vehicleType']),
      rideGuid: _asString(json['rideGuid']),
      bookedAt: _asString(json['bookedAt']),
      arrivedAt: _asString(json['arrivedAt']),
      startedAt: _asString(json['startedAt']),
      completedAt: _asString(json['completedAt']),
      status: _asString(json['status']),
      driver: json['driver'] != null && (json['driver'] as Map).isNotEmpty
          ? Driver.fromJson(json['driver'])
          : null,
      vehicle: json['vehicle'] != null && (json['vehicle'] as Map).isNotEmpty
          ? Vehicle.fromJson(json['vehicle'])
          : null,
      coordinates: (json['coordinates'] as List<dynamic>?)
          ?.map((e) => CoordinateInfo.fromJson(e))
          .toList(),
      totalFare: (json['totalFare'] != null)
          ? double.tryParse(json['totalFare'].toString())
          : null,
      currency: _asString(json['currency']),
      otp: _asString(json['otp']),
      rideCompletedMins: _asString(json['rideCompletedMins']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "paymentLast4": paymentLast4,
      "paymentBrand": paymentBrand,
      "vehicleType": vehicleType,
      "rideGuid": rideGuid,
      "bookedAt": bookedAt,
      "arrivedAt": arrivedAt,
      "startedAt": startedAt,
      "completedAt": completedAt,
      "status": status,
      "driver": driver?.toJson(),
      "vehicle": vehicle?.toJson(),
      "coordinates": coordinates?.map((e) => e.toJson()).toList(),
      "totalFare": totalFare,
      "currency": currency,
      "otp": otp,
      "rideCompletedMins": rideCompletedMins,
    };
  }
}

class Driver {
  final String? userGuid;
  final String? firstName;
  final String? lastName;
  final String? countryCode;
  final String? phoneNumber;
  final String? rating;
  final String? profilePic;
  final String? pricingModel;
  final String? driverStatus;

  Driver({
    this.userGuid,
    this.firstName,
    this.lastName,
    this.countryCode,
    this.phoneNumber,
    this.rating,
    this.profilePic,
    this.pricingModel,
    this.driverStatus,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      userGuid: _asString(json['userGuid']),
      firstName: _asString(json['firstName']),
      lastName: _asString(json['lastName']),
      countryCode: _asString(json['countryCode']),
      phoneNumber: _asString(json['phoneNumber']),
      rating: _asString(json['rating']),
      profilePic: _asString(json['profilePic']),
      pricingModel: _asString(json['pricingModel']),
      driverStatus: _asString(json['driverStatus']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "userGuid": userGuid,
      "firstName": firstName,
      "lastName": lastName,
      "countryCode": countryCode,
      "phoneNumber": phoneNumber,
      "rating": rating,
      "profilePic": profilePic,
      "pricingModel": pricingModel,
      "driverStatus": driverStatus,
    };
  }
}

class Vehicle {
  final String? vehicleModel;
  final String? vehicleYear;
  final String? vehicleRegNumber;
  final String? vehicleColor;
  final String? makeName;
  final String? vehicleType;

  Vehicle({
    this.vehicleModel,
    this.vehicleYear,
    this.vehicleRegNumber,
    this.vehicleColor,
    this.makeName,
    this.vehicleType,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      vehicleModel: _asString(json['vehicleModel']),
      vehicleYear: _asString(json['vehicleYear']),
      vehicleRegNumber: _asString(json['vehicleRegNumber']),
      vehicleColor: _asString(json['vehicleColor']),
      makeName: _asString(json['makeName']),
      vehicleType: _asString(json['vehicleType']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "vehicleModel": vehicleModel,
      "vehicleYear": vehicleYear,
      "vehicleRegNumber": vehicleRegNumber,
      "vehicleColor": vehicleColor,
      "makeName": makeName,
      "vehicleType": vehicleType,
    };
  }
}



/// Helper function to normalize null / "" values
String? _asString(dynamic value) {
  if (value == null) return null;
  if (value is String && value.trim().isEmpty) return null;
  return value.toString();
}
