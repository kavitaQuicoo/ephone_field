import 'package:equatable/equatable.dart';

class SendOtpEntity extends Equatable {
  final String status;
  final String message;
  final String otp;
  const SendOtpEntity({
    required this.status,
    required this.message,
    required this.otp,
  });
  @override
  // TODO: implement props
  List<Object?> get props => [status, message, otp];
}
