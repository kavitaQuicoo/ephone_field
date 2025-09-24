import 'package:dio/dio.dart';
import 'package:quicoo_driver_app/core/api/api_requests.dart';
import 'package:core/core.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/profile/i_user_profile_api.dart';
import 'package:quicoo_driver_app/models/app_user_model.dart';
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
  Future<ApiResponse<String>> uploadProfilePicture(FormData formData) async {
    return await APIService.instance.request(
      ApiRequest.uploadProfilePicture,
      DioMethod.post,
      formData: formData,
      fromJson: (data) {
        return data['profilePic'];
      },
    );
  }

  // @override
  // Future<Either<Failure, ProfileEntity>> updateProfile(
  //   ProfileParam param,
  // ) async {
  //   if (await networkInfo.isConnected) {
  //     try {
  //       final response = await profileRemoteDataSource.updateProfile(param);
  //       return Right(response);
  //     } on ServerException catch (e) {
  //       return Left(ServerFailure(e.serverMessage ?? e.type));
  //     }
  //   } else {
  //     return Left(NoInternetFailure());
  //   }
  // }

  // @override
  // Future<Either<Failure, void>> verifyProfile(
  //   ProfileVerificationParams param,
  // ) async {
  //   if (await networkInfo.isConnected) {
  //     try {
  //       await profileRemoteDataSource.verifyProfile(param);
  //       return Right(null);
  //     } on ServerException catch (e) {
  //       return Left(ServerFailure(e.serverMessage ?? e.type));
  //     }
  //   } else {
  //     return Left(NoInternetFailure());
  //   }
  // }

  // @override
  // Future<Either<Failure, void>> resendOtpProfile(String type) async {
  //   if (await networkInfo.isConnected) {
  //     try {
  //       await profileRemoteDataSource.resendOtpProfile(type);
  //       return Right(null);
  //     } on ServerException catch (e) {
  //       return Left(ServerFailure(e.serverMessage ?? e.type));
  //     }
  //   } else {
  //     return Left(NoInternetFailure());
  //   }
  // }

  @override
  Future<ApiResponse<AppUserModel>> getProfile() async {
    return await APIService.instance.request(
      ApiRequest.getProfile,
      DioMethod.get,
      fromJson: (data) {
        return AppUserModel.fromJson(data);
      },
    );
  }
}
