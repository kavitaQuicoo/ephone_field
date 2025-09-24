class ProfileParam {
  String userGuid;
  String? firstName;
  String? lastName;
  String? userPicture;
  String? gender;
  String? birthDate;
  String? countryCode;
  String? cityName;
  String? cityGuid;
  String? phoneNumber;
  String? email;
  String? pricingModel;
  List<String>? serviceGuids;
  String? policyGuid;
  String? assetId;

  ProfileParam({
    required this.userGuid,
    this.firstName,
    this.lastName,
    this.userPicture,
    this.gender,
    this.birthDate,
    this.countryCode,
    this.cityName,
    this.cityGuid,
    this.phoneNumber,
    this.email,
    this.pricingModel,
    this.serviceGuids,
    this.policyGuid,
    this.assetId,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    data['userGuid'] = userGuid; // required, always included

    if (firstName?.isNotEmpty == true) data['firstName'] = firstName;
    if (lastName?.isNotEmpty == true) data['lastName'] = lastName;
    if (userPicture?.isNotEmpty == true) data['userPicture'] = userPicture;
    if (gender?.isNotEmpty == true) data['gender'] = gender;
    if (birthDate?.isNotEmpty == true) data['birthDate'] = birthDate;
    if (countryCode?.isNotEmpty == true) data['countryCode'] = countryCode;
    if (cityName?.isNotEmpty == true) data['cityName'] = cityName;
    if (cityGuid?.isNotEmpty == true) data['cityGuid'] = cityGuid;
    if (phoneNumber?.isNotEmpty == true) data['phoneNumber'] = phoneNumber;
    if (email?.isNotEmpty == true) data['email'] = email;
    if (pricingModel?.isNotEmpty == true) data['pricingModel'] = pricingModel;
    if (policyGuid?.isNotEmpty == true) data['policyGuid'] = policyGuid;

    if (serviceGuids != null && serviceGuids!.isNotEmpty) {
      data['serviceGuids'] = serviceGuids;
    }
    if (assetId?.isNotEmpty == true) data['assetId'] = assetId;

    return data;
  }
}
