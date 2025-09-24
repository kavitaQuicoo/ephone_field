class OtpResendModel {
  final int? otpMobile;
  final int? otpEmail;

  OtpResendModel({this.otpMobile, this.otpEmail});

  factory OtpResendModel.fromJson(Map<String, dynamic> json) {
    return OtpResendModel(
      // otpMobile: json['otpMobile'] ?? 0,
      // otpEmail: json['otpEmail'] ?? 0,
      otpEmail: json.containsKey('otpEmail') && json['otpEmail'] is int
          ? json['otpEmail']
          : 0,
      otpMobile: json.containsKey('otpMobile') && json['otpMobile'] is int
          ? json['otpMobile']
          : 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'otpMobile': otpMobile, 'otpEmail': otpEmail};
  }
}
