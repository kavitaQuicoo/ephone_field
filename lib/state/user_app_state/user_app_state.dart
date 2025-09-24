
import 'package:core/core.dart';
import 'package:quicoo_driver_app/features/profile/i_user_profile_api.dart';
import 'package:quicoo_driver_app/models/app_user_model.dart';

class UserAppState extends StateContainer {
  final IUserProfileApi userProfileApi;

  UserAppState(this.userProfileApi);

  AppUserModel? _currentUser;
  AppUserModel? get currentUser => _currentUser;

  void setUser(AppUserModel appUser) {
    _currentUser = appUser;
    notifyListeners();
  }

  void updateProfile(String url) {
    _currentUser = AppUserModel(
      accessToken: currentUser!.accessToken,
      userGuid: currentUser!.userGuid,
      firstName: currentUser!.firstName,
      lastName: currentUser!.lastName,
      userPicture: currentUser!.userPicture,
      gender: currentUser!.gender,
      birthDate: currentUser!.birthDate,
      lat: currentUser!.lat,
      lng: currentUser!.lng,
      countryCode: currentUser!.countryCode,
      cityGuid: currentUser!.cityGuid,
      phoneNumber: currentUser!.phoneNumber,
      email: currentUser!.email,
      profilePic: url,
      otpEmail: currentUser!.otpEmail,
      otpMobile: currentUser!.otpMobile,
      setupIntentSecret: currentUser!.setupIntentSecret,
    );
    notifyListeners();
  }

  Future<ApiResponse<void>> fetchUser() async {
    var result = await userProfileApi.getProfile();
    if (result.isSuccess) {
      _currentUser = result.data!;
      notifyListeners();
    }
    return result;
  }
}
