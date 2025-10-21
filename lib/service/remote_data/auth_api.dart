import 'package:quicoo_driver_app/core/api/api_requests.dart';
import 'package:core/core.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/core/logging/custom_logger.dart';
import 'package:quicoo_driver_app/features/auth/models/auth_otp_params.dart';
import 'package:quicoo_driver_app/features/auth/models/auth_otp_verify_params.dart';
import 'package:quicoo_driver_app/features/auth/i_auth_api.dart';
import 'package:quicoo_driver_app/features/profile/models/user_modal.dart';
import 'package:quicoo_driver_app/injection_container.dart';

class AuthApi implements IAuthApi {
  @override
  Future<ApiResponse<int>> authOtp(AuthOtpParams params) async {
    return await APIService.instance.request<int>(
      ApiRequest.authOtp,
      DioMethod.post,
      param: params.toMap(),
      fromJson: (data) {
        sl.get<AppLogger>().logger.d(data['otp']);
        print("send otp =======================${data['otp']}");
        return data['otp'];
      },
    );
  }

  @override
  Future<ApiResponse<AppUserModel>> authOtpVerification(
    AuthOtpVerifyParams params,
  ) async {
    return await APIService.instance.request(
      ApiRequest.authVerify,
      DioMethod.post,
      fromJson: (data) {
        return AppUserModel.fromJson(data);
      },
      param: params.toMap(),
    );
  }
}
