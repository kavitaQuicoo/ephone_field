

class AuthOtpParams {
  final String roleType;
  final String countryCode;
  final String identifier;
  final String deviceType;

  const AuthOtpParams({
    required this.roleType,
    required this.countryCode,
    required this.identifier,
    required this.deviceType,
  });

  Map<String, dynamic> toMap() {
    return {
      'roleType': roleType,
      'countryCode': countryCode,
      'identifier': identifier,
      'deviceType': deviceType,
    };
  }
}
