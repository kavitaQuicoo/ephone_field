import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'otp_state.dart';
part 'otp_cubit.freezed.dart';

class OtpCubit extends Cubit<OtpState> {
  final SendOtp sendOtp;
  OtpCubit({required this.sendOtp}) : super(OtpState.initial());

  void sendOTP() {}
  void resendOTP() {}
  void verifyOTP() {}
}
