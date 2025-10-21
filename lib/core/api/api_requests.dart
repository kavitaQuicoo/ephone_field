import '../constants/app_constants.dart';

class ApiRequest {
  static const String countries = "/utility/countries";
  static String cities(String? countryCode) =>
      "/utility/cities?countryCode=${countryCode ?? "AU"}";
  static String fetchBsb(String number) => "/utility/bank?bsbNo=$number";
  static String fetchVehicleMakes(String? countryCode) =>
      "/utility/vehicle/makes?countryCode=${countryCode ?? "AU"}";

  static const String authOtp = "/auth";
  static const String authVerify = "/auth/verify";

  static const String getProfile = "/users/profile";

  static const String updateProfile = "/users/profile";
  static const String verifyProfile = "/users/profile/verify";
  static const String resendotpProfile = "/users/profile/resendotp";
  static const String uploadProfilePicture = "/users/profile/picture";

  static const String services = "/services";

  static const String fetchPolicies = "/users/policies";

  static const String uploadedDocumentsList = "/drivers/documents";

  static const String licenseUpload = "/drivers/documents/license/upload";
  static const String proofOfIdentity = "/drivers/documents/poi/upload";
  static String visaClass(String? countryCode) =>
      "/drivers/documents/vevo/classes?countryCode=${countryCode ?? "AU"}";
  static const String vevoUpload = "/drivers/documents/vevo/upload";
  static const String accreditation = "/drivers/documents/accreditation/upload";
  static const String cpvrUpdate = '/drivers/documents/cpvr';

  static const String vehicleInspectionUpload =
      '/drivers/documents/vehicle/inspection/upload';
  static const String vehicleInsuranceUpload =
      '/drivers/documents/vehicle/insurance/upload';
  static const String abnUpdate = '/drivers/documents/abn';
  static const String policeCheckUpload =
      '/drivers/documents/policecheck/upload';
  static const String bankDetailUpload = '/drivers/documents/bankdetail/upload';
  static String vehicleMakes(String? countryCode) =>
      '/utility/vehicle/makes?countryCode=${countryCode ?? "AU"}';
  static const String vehicleDetailUpload =
      '/drivers/documents/vehicledetail/upload';

  /// nextBillion apis
  static const String registerDriver =
      "https://api.nextbillion.io/skynet/asset?key=${AppConstants.nextBillionKey}";

  static String rideStatus(String rideGuid) => "/ride/status/{rideGuid}";

  static const String avalibleRide = "/ride/driver/available";
  static const String rideAccept = '/ride/driver/accept';
  static const String rideReject = '/ride/driver/reject';
  static const String rideArrives = '/ride/driver/arrive';
  static const String rideStart = '/ride/driver/start';
  static const String rideEnd = '/ride/driver/end';
  static const String rideCancel = '/ride/cancel';
  static const String rideRating = '/ride/rate';
  static String earningReport(String from, String to) =>
      "/drivers/earnings?from=$from&to=$to";
  static activity(String from, String to, {int? pageNo, int? pageSize}) {
    String url = '/users/activity?from=$from&to=$to';
    
    // Add pagination parameters if provided
    if (pageNo != null) {
      url += '&pageNo=$pageNo';
    }
    if (pageSize != null) {
      url += '&pageSize=$pageSize';
    }
    
    return url;
  }
}
