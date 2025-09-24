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

  RideData({
    this.rideGuid,
    this.bookedAt,
    this.arrivedAt,
    this.startedAt,
    this.completedAt,
    this.status,
    this.driver,
    this.vehicle,
  });

  factory RideData.fromJson(Map<String, dynamic> json) {
    return RideData(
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
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "rideGuid": rideGuid,
      "bookedAt": bookedAt,
      "arrivedAt": arrivedAt,
      "startedAt": startedAt,
      "completedAt": completedAt,
      "status": status,
      "driver": driver?.toJson(),
      "vehicle": vehicle?.toJson(),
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

  Vehicle({
    this.vehicleModel,
    this.vehicleYear,
    this.vehicleRegNumber,
    this.vehicleColor,
    this.makeName,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      vehicleModel: _asString(json['vehicleModel']),
      vehicleYear: _asString(json['vehicleYear']),
      vehicleRegNumber: _asString(json['vehicleRegNumber']),
      vehicleColor: _asString(json['vehicleColor']),
      makeName: _asString(json['makeName']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "vehicleModel": vehicleModel,
      "vehicleYear": vehicleYear,
      "vehicleRegNumber": vehicleRegNumber,
      "vehicleColor": vehicleColor,
      "makeName": makeName,
    };
  }
}

/// Helper function to normalize null / "" values
String? _asString(dynamic value) {
  if (value == null) return null;
  if (value is String && value.trim().isEmpty) return null;
  return value.toString();
}
