part of 'profile_cubit.dart';

@freezed
class ProfileState with _$ProfileState {
  const factory ProfileState.initial() = _Initial;
  const factory ProfileState.loading() = _Loading;

  const factory ProfileState.updated(AppUserModel appUser) = _Updated;

  const factory ProfileState.verified() = _Verified;
  
  const factory ProfileState.resendOtpLoading() = _ResendOtpLoading;
  const factory ProfileState.resendOtp(OtpResendModel otpResend) = _ResendOtp;

  const factory ProfileState.error(String message) = _Error;

}
