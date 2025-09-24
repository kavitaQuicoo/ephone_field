import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/models/app_user_model.dart';
import 'package:quicoo_driver_app/core/constants/app_device_type.dart';
import 'package:quicoo_driver_app/core/constants/role_type.dart';
import 'package:quicoo_driver_app/features/auth/models/auth_otp_verify_params.dart';
import 'package:quicoo_driver_app/features/auth/i_auth_api.dart';
import 'package:quicoo_driver_app/features/auth/models/auth_otp_params.dart';

part 'otp_state.dart';
part 'otp_cubit.freezed.dart';

class OtpCubit extends Cubit<OtpState> {
  final IAuthApi authApi;
  final IAuthLocalStorageService authLocalStorageService;
  OtpCubit(this.authApi, this.authLocalStorageService)
    : super(OtpState.initial());

  Future<void> sendOTP({
    required String countryCode,
    required String identifier,
  }) async {
    emit(OtpState.loading());
    final result = await authApi.authOtp(
      AuthOtpParams(
        countryCode: countryCode,
        identifier: identifier,
        deviceType: AppDeviceType.getDeviceType(),
        roleType: RoleType.user,
      ),
    );
    if (result.isSuccess) {
      emit(OtpState.success(result.data));
    } else {
      emit(OtpState.error(result.message ?? ""));
    }
  }

  Future<void> verifyOtp({
    required String countryCode,
    required String identifier,
    required String deviceToken,
    required int otp,
  }) async {
    emit(OtpState.reSendOtpLoading());
    var result = await authApi.authOtpVerification(
      AuthOtpVerifyParams(
        countryCode: countryCode,
        identifier: identifier,
        deviceToken: deviceToken,
        otp: otp,
        deviceType: AppDeviceType.getDeviceType(),
        roleType: RoleType.user,
      ),
    );
    if (result.isSuccess) {
      emit(OtpState.otpVerified(appUser: result.data!));
      APIService.instance.setAccessToken(result.data!.accessToken);
      authLocalStorageService.saveAccessToken(result.data!.accessToken);
    } else {
      emit(OtpState.error(result.message ?? ""));
    }
    // result.fold(
    //   (l) => emit(OtpState.error(l.toString())),
    //   (r) => emit(OtpState.otpVerified(user: r)),
    // );
  }
}
