class EarningModel {
  final double totalFare;
  final String bookingId;

  final String bookedAt;
  final String acceptedAt;
  final String arrivedAt;
  final String startedAt;
  final String completedAt;
  final String cancelledAt;

  final double distanceKm;
  final dynamic durationMins;
  final double tollCharges;
  final List<CoordinateInfo> coordinates;

  final String status;
  final String vehicleType;
  final dynamic maxPassengers;
  final double baseFare;
  final dynamic driverRating;

  final String profilePic;
  final String receiptUrl;
  final String invoiceUrl;
  final String mapUrl;
  final dynamic rideType;
  final dynamic rideCompletedSeconds;

  EarningModel({
    required this.rideCompletedSeconds,
    required this.bookingId,
    required this.totalFare,
    required this.bookedAt,
    required this.acceptedAt,
    required this.arrivedAt,
    required this.startedAt,
    required this.completedAt,
    required this.cancelledAt,
    required this.distanceKm,
    required this.durationMins,
    required this.tollCharges,
    required this.coordinates,
    required this.status,
    required this.vehicleType,
    required this.maxPassengers,
    required this.baseFare,
    required this.driverRating,
    required this.profilePic,
    required this.receiptUrl,
    required this.invoiceUrl,
    required this.mapUrl,
    this.rideType = 'RIDE',
  });

  factory EarningModel.fromJson(Map<String, dynamic> json) {
    return EarningModel(
      rideCompletedSeconds: json['rideCompletedSeconds'] ?? '',
      totalFare: (json['totalFare'] ?? 0).toDouble(),
      bookedAt: json['bookedAt'] ?? '',
      acceptedAt: json['acceptedAt'] ?? '',
      arrivedAt: json['arrivedAt'] ?? '',
      startedAt: json['startedAt'] ?? '',
      // completedAt: json['completedAt'] ?? '',
      // cancelledAt: json['cancelledAt'] ?? '',
      completedAt: json['bookedAt'] ?? '',
      cancelledAt: json['bookedAt'] ?? '',
      distanceKm: (json['distanceKm'] ?? 0).toDouble(),
      durationMins: json['durationMins'] ?? 0,
      tollCharges: (json['tollCharges'] ?? 0).toDouble(),
      coordinates: (json['coordinates'] as List? ?? [])
          .map((e) => CoordinateInfo.fromJson(e))
          .toList(),
      status: json['status'] ?? '',
      vehicleType: json['vehicleType'] ?? '',
      maxPassengers: json['maxPassengers'] ?? 0,
      baseFare: (json['baseFare'] ?? 0).toDouble(),
      driverRating: json['driverRating'] ?? 0,
      profilePic: json['profilePic'] ?? '',
      receiptUrl: json['receiptUrl'] ?? '',
      invoiceUrl: json['invoiceUrl'] ?? '',
      mapUrl: json['mapUrl'] ?? '',
      bookingId: json['bookingId'] ?? '',
      rideType: json['rideType'],
    );
  }

  Map<String, dynamic> toJson() => {
    'rideCompletedSeconds': rideCompletedSeconds,
    'totalFare': totalFare,
    'bookedAt': bookedAt,
    'acceptedAt': acceptedAt,
    'arrivedAt': arrivedAt,
    'startedAt': startedAt,
    'completedAt': completedAt,
    'cancelledAt': cancelledAt,
    'distanceKm': distanceKm,
    'durationMins': durationMins,
    'tollCharges': tollCharges,
    'coordinates': coordinates.map((e) => e.toJson()).toList(),
    'status': status,
    'vehicleType': vehicleType,
    'maxPassengers': maxPassengers,
    'baseFare': baseFare,
    'driverRating': driverRating,
    'profilePic': profilePic,
    'receiptUrl': receiptUrl,
    'invoiceUrl': invoiceUrl,
    'mapUrl': mapUrl,
    'bookingId': bookingId,
    'rideType': "RIDE",
  };
}

class CoordinateInfo {
  final double lat;
  final double lng;
  final String address;
  final dynamic label;
  final dynamic distance;
  final String? reachedAt;

  CoordinateInfo({
    required this.lat,
    required this.lng,
    required this.address,
    this.label,
    this.distance,
    this.reachedAt,
  });
  factory CoordinateInfo.fromJson(Map<String, dynamic> json) {
    return CoordinateInfo(
      lat: (json['lat'] ?? 0).toDouble(),
      lng: (json['lng'] ?? 0).toDouble(),
      address: json['address'] ?? '',
      label: json['label'],
      distance: json['distanceMeters'],
      reachedAt: json['reachedAt'],
    );
  }

  Map<String, dynamic> toJson() => {
    'lat': lat,
    'lng': lng,
    'address': address,
    'label': label,
    'distanceMeters': distance,
    'reachedAt': reachedAt,
  };
}
