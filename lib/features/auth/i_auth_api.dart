import 'package:core/core.dart';
import 'package:quicoo_driver_app/features/profile/models/user_modal.dart';
import 'package:quicoo_driver_app/features/auth/models/auth_otp_params.dart';
import 'package:quicoo_driver_app/features/auth/models/auth_otp_verify_params.dart';

abstract class IAuthApi {
  Future<ApiResponse<int>> authOtp(AuthOtpParams params);
  Future<ApiResponse<AppUserModel>> authOtpVerification(
    AuthOtpVerifyParams params,
  );
}
