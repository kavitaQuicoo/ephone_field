class AuthOtpVerifyParams {
  final String roleType;
  final String countryCode;
  final String identifier;
  final String deviceType;
  final String deviceToken;
  final int otp;

  const AuthOtpVerifyParams({
    required this.roleType,
    required this.countryCode,
    required this.identifier,
    required this.deviceType,
    required this.deviceToken,
    required this.otp,
  });

  /// Converts the class instance to a map for API requests
  Map<String, dynamic> toMap() {
    return {
      'roleType': roleType,
      'countryCode': countryCode,
      'identifier': identifier,
      'deviceType': deviceType,
      'deviceToken': deviceToken,
      'otp': otp,
    };
  }
}