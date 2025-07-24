// ignore_for_file: overridden_fields

import 'package:quicoo_driver_app/features/auth/domain/entity/verify_otp_entity.dart';

class VerifyOtpResponse extends VerifyOtpEntity {
  @override
  final bool status;
  @override
  final String message;
  final LoginData? data;
  final String? errorCode;

  VerifyOtpResponse({
    required this.status,
    required this.message,
    this.data,
    this.errorCode,
  }) : super(
         status: status,
         message: message,
         token: data?.token,
         user: UserResponseEntity(
           id: data?.user.id,
           roleID: data?.user.roleId,
           email: data?.user.email,
           phone: data?.user.phone,
           status: data?.user.status,
         ),
       );

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponse(
      status: json['status'].toString() == 'true',
      message: json['message'] ?? '',
      data: json['data'] != null ? LoginData.fromJson(json['data']) : null,
      errorCode: json['ecode'] ?? json['error_code'],
    );
  }
}

class LoginData {
  final String token;
  final User user;

  LoginData({required this.token, required this.user});

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(token: json['token'], user: User.fromJson(json['user']));
  }
}

class User {
  final int id;
  final String roleId;
  final String? email;
  final String? phone;
  final String status;

  User({
    required this.id,
    required this.roleId,
    this.email,
    this.phone,
    required this.status,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      roleId: json['roleId'],
      email: json['email'],
      phone: json['phone'],
      status: json['status'],
    );
  }
}
