// import 'package:logger/web.dart';
// import 'package:quicoo_driver_app/core/api/api_requests.dart';
// import 'package:quicoo_driver_app/core/api/api_response.dart';
// import 'package:quicoo_driver_app/core/api/api_service.dart';
// import 'package:quicoo_driver_app/state/app_user/models/app_user_model.dart';
// import 'package:quicoo_driver_app/core/logging/custom_logger.dart';
// import 'package:quicoo_driver_app/features/profile/models/profile_verify.dart';
// import 'package:quicoo_driver_app/features/profile/models/update_profile.dart';
// import 'package:quicoo_driver_app/injection_container.dart';

// abstract class ProfileRepository {
//   Future<ApiResponse<AppUserModel>> updateProfile(ProfileParam param);
//   Future<ApiResponse<void>> verifyProfile(ProfileVerificationParams param);
//   Future<ApiResponse<void>> resendOtpProfile(String type);
// }

// class ProfileRepositoryImpl implements ProfileRepository {
//   ProfileRepositoryImpl();

//   @override
//   Future<ApiResponse<AppUserModel>> updateProfile(ProfileParam param) async {
//     return await APIService.instance.request(
//       ApiRequest.updateProfile,
//       DioMethod.put,
//       param: param.toJson(),
//       fromJson: (data) {
//         sl.get<AppLogger>().logger.d(data['otpMobile']);
//         sl.get<AppLogger>().logger.d(data['otpEmail']);
//         return AppUserModel.fromJson(data);
//       },
//     );
//     //  print("otp =======================${response.data["data"]['otpMobile']}");
//     //  return ProfileModel.fromJson(response.data['data']);
//   }

//   @override
//   Future<ApiResponse<void>> verifyProfile(
//     ProfileVerificationParams param,
//   ) async {
//     return await APIService.instance.request(
//       ApiRequest.verifyProfile,
//       DioMethod.post,
//       param: param.toJson(),
//     );
//   }

//   @override
//   Future<ApiResponse<void>> resendOtpProfile(String type) async {
//     return await APIService.instance.request(
//       ApiRequest.resendotpProfile,
//       DioMethod.post,
//       param: {"type": type},
//       fromJson: (data) {
//         sl.get<AppLogger>().logger.d(data['otpMobile']);
//         sl.get<AppLogger>().logger.d(data['otpEmail']);
//       },
//     );
//     // print(
//     //   "otpEamil =======================${response.data["data"]['otpEmail']}",
//     // );
//     // print(
//     //   "otpPhone =======================${response.data["data"]['otpMobile']}",
//     // );
//   }

//   // @override
//   // Future<Either<Failure, ProfileEntity>> updateProfile(
//   //   ProfileParam param,
//   // ) async {
//   //   if (await networkInfo.isConnected) {
//   //     try {
//   //       final response = await profileRemoteDataSource.updateProfile(param);
//   //       return Right(response);
//   //     } on ServerException catch (e) {
//   //       return Left(ServerFailure(e.serverMessage ?? e.type));
//   //     }
//   //   } else {
//   //     return Left(NoInternetFailure());
//   //   }
//   // }

//   // @override
//   // Future<Either<Failure, void>> verifyProfile(
//   //   ProfileVerificationParams param,
//   // ) async {
//   //   if (await networkInfo.isConnected) {
//   //     try {
//   //       await profileRemoteDataSource.verifyProfile(param);
//   //       return Right(null);
//   //     } on ServerException catch (e) {
//   //       return Left(ServerFailure(e.serverMessage ?? e.type));
//   //     }
//   //   } else {
//   //     return Left(NoInternetFailure());
//   //   }
//   // }

//   // @override
//   // Future<Either<Failure, void>> resendOtpProfile(String type) async {
//   //   if (await networkInfo.isConnected) {
//   //     try {
//   //       await profileRemoteDataSource.resendOtpProfile(type);
//   //       return Right(null);
//   //     } on ServerException catch (e) {
//   //       return Left(ServerFailure(e.serverMessage ?? e.type));
//   //     }
//   //   } else {
//   //     return Left(NoInternetFailure());
//   //   }
//   // }
// }
