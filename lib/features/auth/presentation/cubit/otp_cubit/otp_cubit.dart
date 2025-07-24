import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/send_otp_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/verify_otp_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/resend_otp.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/send_otp.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/verify_otp.dart';

part 'otp_state.dart';
part 'otp_cubit.freezed.dart';

class OtpCubit extends Cubit<OtpState> {
  final SendOtp sendOtp;
  final ResendOtp resendOtp;
  final VerifyOtp verifyOtp;
  OtpCubit({
    required this.sendOtp,
    required this.resendOtp,
    required this.verifyOtp,
  }) : super(OtpState.initial());

  Future<void> sendOTP({
    required String countryID,
    required String roleID,
    required String identifier,
  }) async {
    emit(OtpState.loading());
    final result = await sendOtp(
      SendOtpParams(
        countryID: countryID,
        roleID: roleID,
        identifier: identifier,
      ),
    );
    result.fold(
      (l) => emit(OtpState.error(l.toString())),
      (r) => emit(OtpState.success(data: r)),
    );
  }

  Future<void> resendOTP({
    required String countryID,
    required String roleID,
    required String identifier,
  }) async {
    emit(OtpState.loading());
    final result = await resendOtp(
      SendOtpParams(
        countryID: countryID,
        roleID: roleID,
        identifier: identifier,
      ),
    );
    result.fold(
      (l) => emit(OtpState.error(l.toString())),
      (r) => emit(OtpState.success(data: r)),
    );
  }

  Future<void> verifyOTP({
    required String otp,
    required String appCode,
    required String identifier,
    required String roleID,
    required String countryID,
  }) async {
    emit(OtpState.loading());
    final result = await verifyOtp(
      VerifyOtpParams(
        countryID: countryID,
        roleID: roleID,
        identifier: identifier,
        otp: otp,
        appCode: appCode,
      ),
    );
    result.fold(
      (l) => emit(OtpState.error(l.toString())),
      (r) => emit(OtpState.otpVerified(data: r)),
    );
  }
}
