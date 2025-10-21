import 'package:dio/dio.dart';
import 'package:core/core.dart';
import 'package:quicoo_driver_app/features/profile/models/profile_verify.dart';
import 'package:quicoo_driver_app/features/profile/models/update_profile.dart';
import 'package:quicoo_driver_app/features/profile/models/user_modal.dart';
import 'package:quicoo_driver_app/features/profile/models/otp_resend_model.dart';

abstract class IUserProfileApi {
  Future<ApiResponse<AppUserModel>> updateProfile(ProfileParam param);
  Future<ApiResponse<void>> verifyProfile(ProfileVerificationParams param);
  Future<ApiResponse<OtpResendModel>> resendOtpProfile(String type);
  Future<ApiResponse> uploadProfilePicture(FormData formData);
  Future<ApiResponse<AppUserModel>> getProfile();
}
