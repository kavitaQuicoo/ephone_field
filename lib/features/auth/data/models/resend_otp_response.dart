// ignore_for_file: overridden_fields

import 'package:quicoo_driver_app/features/auth/domain/entity/send_otp_entity.dart';

class SendOtpResponse extends SendOtpEntity {
  @override
  final bool status;
  @override
  final String message;
  @override
  final int? otp;
  final Map<String, String>? errors;
  final String? errorCode;

  const SendOtpResponse({
    required this.status,
    required this.message,
    this.otp,
    this.errors,
    this.errorCode,
  }) : super(status: status, message: message, otp: otp);

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpResponse(
      status: json['status'] == true,
      message: json['message'],
      otp: json['otp'],
      errors: json['errors'] != null
          ? Map<String, String>.from(json['errors'])
          : null,
      errorCode: json['ecode'],
    );
  }
}
