class BookRideResponse {
  final String rideGuid;
  final int otp;
  final String paymentIntentId;
  final String paymentIntentStatus;
  final String paymentClientSecret;

  BookRideResponse({
    required this.rideGuid,
    required this.otp,
    required this.paymentIntentId,
    required this.paymentIntentStatus,
    required this.paymentClientSecret,
  });

  factory BookRideResponse.fromJson(Map<String, dynamic> json) {
    return BookRideResponse(
      rideGuid: json['rideGuid']?.toString() ?? '',
      otp: json['otp'] is int ? json['otp'] : int.tryParse('${json['otp']}') ?? 0,
      paymentIntentId: json['paymentIntentId']?.toString() ?? '',
      paymentIntentStatus: json['paymentIntentStatus']?.toString() ?? '',
      paymentClientSecret: json['paymentClientSecret']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'rideGuid': rideGuid,
    'otp': otp,
    'paymentIntentId': paymentIntentId,
    'paymentIntentStatus': paymentIntentStatus,
    'paymentClientSecret': paymentClientSecret,
  };
}
