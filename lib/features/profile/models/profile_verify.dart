

class ProfileVerificationParams {
  final String type;
  final String otp;

  ProfileVerificationParams({required this.type, required this.otp});

  Map<String, dynamic> toJson() {
    return {'type': type, 'otp': otp};
  }
}
