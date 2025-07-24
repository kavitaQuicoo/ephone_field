import 'package:equatable/equatable.dart';

class SendOtpEntity extends Equatable {
  final bool status;
  final String message;
  final int? otp;
  const SendOtpEntity({
    required this.status,
    required this.message,
    required this.otp,
  });
  @override
  List<Object?> get props => [status, message, otp];
}
