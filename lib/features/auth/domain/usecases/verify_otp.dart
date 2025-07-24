import 'package:dartz/dartz.dart';
import 'package:quicoo_driver_app/core/error/failures.dart';
import 'package:quicoo_driver_app/core/usecase/usecase.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/verify_otp_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/repository/quicoo_auth_repository.dart';

class VerifyOtp implements Usecase<VerifyOtpEntity, VerifyOtpParams> {
  final QuicooRemoteAuthRepository quicooRemoteAuthRepository;

  VerifyOtp(this.quicooRemoteAuthRepository);

  @override
  Future<Either<Failure, VerifyOtpEntity>> call(params) {
    return quicooRemoteAuthRepository.verifyOtp(params);
  }
}

class VerifyOtpParams {
  final String countryID;
  final String roleID;
  final String identifier;
  final String otp;
  final String appCode;

  VerifyOtpParams({
    required this.countryID,
    required this.roleID,
    required this.identifier,
    required this.otp,
    required this.appCode,
  });
}
