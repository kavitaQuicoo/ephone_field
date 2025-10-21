class AppUserModel {
  final String? userGuid;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phoneNumber;
  final String? profilePic;
  final String? gender;
  final String? birthDate;
  final String? lat;
  final String? lng;
  final String? countryCode;
  final String? cityGuid;
  final String? cityName;
  final String? onboardingStage;
  final String? stripeCustomerId;
  final String? accessToken;
  final String? otpEmail;
  final String? otpMobile;
  final String? policyAcceptances;
  final String? roleType;
  final String? stripePaymentMethodId;
  final String? stripePaymentMethodType;
  final dynamic rating;

  const AppUserModel({
    this.userGuid,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.profilePic,
    this.gender,
    this.birthDate,
    this.lat,
    this.lng,
    this.countryCode,
    this.cityGuid,
    this.cityName,
    this.onboardingStage,
    this.stripeCustomerId,
    this.accessToken,
    this.otpEmail,
    this.otpMobile,
    this.policyAcceptances,
    this.roleType,
    this.stripePaymentMethodId,
    this.stripePaymentMethodType,
    this.rating,
  });

  /// ✅ Null-safe factory
  factory AppUserModel.fromJson(Map<String, dynamic> json) {
    return AppUserModel(
      rating: json["rating"],
      userGuid: json["userGuid"]?.toString(),
      firstName: json["firstName"]?.toString(),
      lastName: json["lastName"]?.toString(),
      email: json["email"]?.toString(),
      phoneNumber: json["phoneNumber"]?.toString(),
      profilePic: json["profilePic"]?.toString(),
      gender: json["gender"]?.toString(),
      birthDate: json["birthDate"]?.toString(),
      lat: json["lat"]?.toString(),
      lng: json["lng"]?.toString(),
      countryCode: json["countryCode"]?.toString(),
      cityGuid: json["cityGuid"]?.toString(),
      cityName: json["cityName"]?.toString(),
      onboardingStage: json["onboardingStage"]?.toString(),
      stripeCustomerId: json["stripeCustomerId"]?.toString(),
      accessToken: json["accessToken"]?.toString(),
      otpEmail: json["otpEmail"]?.toString(),
      otpMobile: json["otpMobile"]?.toString(),
      policyAcceptances: json["policyAcceptances"]?.toString(),
      roleType: json["roleType"]?.toString(),
      stripePaymentMethodId: json["stripePaymentMethodId"]?.toString(),
      stripePaymentMethodType: json["stripePaymentMethodType"]?.toString(),
    );
  }

  /// ✅ Safe toJson
  Map<String, dynamic> toJson() {
    return {
      "rating": rating,
      "userGuid": userGuid,
      "firstName": firstName,
      "lastName": lastName,
      "email": email,
      "phoneNumber": phoneNumber,
      "profilePic": profilePic,
      "gender": gender,
      "birthDate": birthDate,
      "lat": lat,
      "lng": lng,
      "countryCode": countryCode,
      "cityGuid": cityGuid,
      "cityName": cityName,
      "onboardingStage": onboardingStage,
      "stripeCustomerId": stripeCustomerId,
      "accessToken": accessToken,
      "otpEmail": otpEmail,
      "otpMobile": otpMobile,
      "policyAcceptances": policyAcceptances,
      "roleType": roleType,
      "stripePaymentMethodId": stripePaymentMethodId,
      "stripePaymentMethodType": stripePaymentMethodType,
    };
  }

  /// ✅ Copy method for immutability
  AppUserModel copyWith({
    String? userGuid,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? profilePic,
    String? gender,
    String? birthDate,
    String? lat,
    String? lng,
    String? countryCode,
    String? cityGuid,
    String? cityName,
    String? onboardingStage,
    String? stripeCustomerId,
    String? accessToken,
    String? otpEmail,
    String? otpMobile,
    String? policyAcceptances,
    String? roleType,
    String? stripePaymentMethodId,
    String? stripePaymentMethodType,
  }) {
    return AppUserModel(
      userGuid: userGuid ?? this.userGuid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePic: profilePic ?? this.profilePic,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      countryCode: countryCode ?? this.countryCode,
      cityGuid: cityGuid ?? this.cityGuid,
      cityName: cityName ?? this.cityName,
      onboardingStage: onboardingStage ?? this.onboardingStage,
      stripeCustomerId: stripeCustomerId ?? this.stripeCustomerId,
      accessToken: accessToken ?? this.accessToken,
      otpEmail: otpEmail ?? this.otpEmail,
      otpMobile: otpMobile ?? this.otpMobile,
      policyAcceptances: policyAcceptances ?? this.policyAcceptances,
      roleType: roleType ?? this.roleType,
      stripePaymentMethodId:
          stripePaymentMethodId ?? this.stripePaymentMethodId,
      stripePaymentMethodType:
          stripePaymentMethodType ?? this.stripePaymentMethodType,
    );
  }
}
