class AppUserModel {
  final String accessToken;
  final String userGuid;
  final String firstName;
  final String lastName;
  final String userPicture;
  final String gender;
  final String birthDate;
  final String lat;
  final String lng;
  final String countryCode;
  final String cityGuid;
  final String phoneNumber;
  final String email;
  final String setupIntentSecret;

  final String profilePic;
  final int otpMobile;
  final int otpEmail;
  String get fullName =>
      lastName.trim().isEmpty ? firstName : '$firstName $lastName';

  AppUserModel({
    required this.accessToken,
    required this.userGuid,
    required this.firstName,
    required this.lastName,
    required this.userPicture,
    required this.gender,
    required this.birthDate,
    required this.lat,
    required this.lng,
    required this.countryCode,
    required this.cityGuid,
    required this.phoneNumber,
    required this.email,
    required this.profilePic,
    required this.otpEmail,
    required this.otpMobile,
    required this.setupIntentSecret,
  });

  factory AppUserModel.fromJson(Map<String, dynamic> json) {
    return AppUserModel(
      accessToken: json['accessToken'] ?? '',
      userGuid: json['userGuid'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      userPicture: json['userPicture'] ?? '',
      gender: json['gender'] ?? '',
      birthDate: json['birthDate'] ?? '',
      lat: json['lat'] ?? '',
      lng: json['lng'] ?? '',
      countryCode: json['countryCode'] ?? '',
      cityGuid: json['cityGuid'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      email: json['email'] ?? '',
      profilePic: json['profilePic'] ?? '',
      setupIntentSecret: json['setupIntentSecret'] ?? '',
      // otpEmail: json['otpEmail'] ?? '',
      // otpMobile: json['otpMobile'] ?? '',

      // ✅ Check explicitly if key exists and is a string
      otpEmail: json.containsKey('otpEmail') && json['otpEmail'] is int
          ? json['otpEmail']
          : 0,
      otpMobile: json.containsKey('otpMobile') && json['otpMobile'] is int
          ? json['otpMobile']
          : 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'userGuid': userGuid,
      'firstName': firstName,
      'lastName': lastName,
      'userPicture': userPicture,
      'gender': gender,
      'birthDate': birthDate,
      'lat': lat,
      'lng': lng,
      'countryCode': countryCode,
      'cityGuid': cityGuid,
      'phoneNumber': phoneNumber,
      'email': email,
      'profilePic': profilePic,
      'otpEmail': otpEmail,
      'otpMobile': otpMobile,
      'setupIntentSecret': setupIntentSecret,
    };
  }
}
