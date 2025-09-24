class DriverLicenseModel {
  final String licenseFrontUrl;
  final String licenseBackUrl;
  final DateTime licenseExpiry;

  DriverLicenseModel({
    required this.licenseFrontUrl,
    required this.licenseBackUrl,
    required this.licenseExpiry,
  });

  factory DriverLicenseModel.fromJson(Map<String, dynamic> json) {
    return DriverLicenseModel(
      licenseFrontUrl: json['licenseFrontUrl'],
      licenseBackUrl: json['licenseBackUrl'],
      licenseExpiry: DateTime.parse(json['licenseExpiry']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'licenseFrontUrl': licenseFrontUrl,
      'licenseBackUrl': licenseBackUrl,
      'licenseExpiry': licenseExpiry.toIso8601String(),
    };
  }
}
