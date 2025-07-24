import 'package:equatable/equatable.dart';

class VerifyOtpEntity extends Equatable {
  final bool status;
  final String message;
  final UserResponseEntity? user;
  final String? token;
  const VerifyOtpEntity({
    required this.status,
    required this.message,
    required this.token,
    required this.user,
  });
  @override
  List<Object?> get props => throw UnimplementedError();
}

class UserResponseEntity {
  final int? id;
  final String? roleID;
  final String? email;
  final String? phone;
  final String? status;

  UserResponseEntity({
    required this.id,
    required this.roleID,
    required this.email,
    required this.phone,
    required this.status,
  });
}
