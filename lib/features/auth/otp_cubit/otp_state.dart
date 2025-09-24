part of 'otp_cubit.dart';

@freezed
class OtpState with _$OtpState {
  const factory OtpState.initial() = _Initial;
  const factory OtpState.loading() = _Loading;
  const factory OtpState.reSendOtpLoading() = _reSendOtpLoading;
  const factory OtpState.success(int? otp) = _Success;
  const factory OtpState.otpVerified({required AppUserModel appUser}) = _OtpVerified;
  const factory OtpState.error(String message) = _Error;
}
