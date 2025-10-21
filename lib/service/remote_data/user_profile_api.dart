import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:quicoo_driver_app/core/api/api_requests.dart';
import 'package:core/core.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/profile/i_user_profile_api.dart';
import 'package:quicoo_driver_app/features/profile/models/user_modal.dart';
import 'package:quicoo_driver_app/core/logging/custom_logger.dart';
import 'package:quicoo_driver_app/features/profile/models/profile_verify.dart';
import 'package:quicoo_driver_app/features/profile/models/update_profile.dart';
import 'package:quicoo_driver_app/injection_container.dart';
import 'package:quicoo_driver_app/features/profile/models/otp_resend_model.dart';


class UserProfileApi implements IUserProfileApi {
  UserProfileApi();

  @override
  Future<ApiResponse<AppUserModel>> updateProfile(ProfileParam param) async {
    return await APIService.instance.request(
      ApiRequest.updateProfile,
      DioMethod.put,
      param: param.toJson(),
      fromJson: (data) {
        
        sl.get<AppLogger>().logger.d(data['otpMobile']);
        sl.get<AppLogger>().logger.d(data['otpEmail']);
        return AppUserModel.fromJson(data);
      },
    );
   
  }

  @override
  Future<ApiResponse<void>> verifyProfile(
    ProfileVerificationParams param,
  ) async {
    return await APIService.instance.request(
      ApiRequest.verifyProfile,
      DioMethod.post,
      param: param.toJson(),
    );
  }

  @override
  Future<ApiResponse<OtpResendModel>> resendOtpProfile(String type) async {
    return await APIService.instance.request(
      ApiRequest.resendotpProfile,
      DioMethod.post,
      param: {"type": type},
      fromJson: (data) {

  
        sl.get<AppLogger>().logger.d(data['otpMobile']);
        sl.get<AppLogger>().logger.d(data['otpEmail']);
        return OtpResendModel.fromJson(data);
      },
    );
  
  }

  @override
Future<ApiResponse> uploadProfilePicture(FormData formData) async {
  try {
    final dio = Dio();
    dio.options.baseUrl = APIService.instance.baseUrl;

    final authStorage = GetIt.I<IAuthLocalStorageService>();
    var token = authStorage.getAccessToken();
    dio.options.headers = {'Authorization': 'Bearer $token'};
  

    final response = await dio.post(
      ApiRequest.uploadProfilePicture,
      data: formData,
    );
  

    if (response.data is Map) {
      final code = response.data['responseCode'];
      final data = response.data['data'];

     
      if (code == 200) {
        
        return ApiResponse(
          data: data,
          message: response.data['message'] ?? 'Profile picture uploaded successfully',
          responseCode: code,
        );
      } else {
        return ApiResponse(
          data: null,
          message: response.data['message'] ?? 'Failed to upload profile picture',
          responseCode: code,
        );
      }
    }

    return ApiResponse(
      message: "Could not process the server response",
      responseCode: 400,
    );
  } catch (e) {
    
    return ApiResponse(data: null, message: e.toString(), responseCode: 500);
  }
}



  @override
  Future<ApiResponse<AppUserModel>> getProfile() async {
    return await APIService.instance.request(
      ApiRequest.getProfile,
      DioMethod.get,
      fromJson: (data) {
        print("====data from get profile=== $data");
      
        return AppUserModel.fromJson(data);
      },
    );
  }
}
