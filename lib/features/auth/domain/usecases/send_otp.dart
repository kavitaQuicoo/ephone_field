import 'package:dartz/dartz.dart';
import 'package:quicoo_driver_app/core/error/failures.dart';
import 'package:quicoo_driver_app/core/usecase/usecase.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/send_otp_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/repository/quicoo_auth_repository.dart';

class SendOtp implements Usecase<SendOtpEntity, SendOtpParams> {
  final QuicooRemoteAuthRepository quicooRemoteAuthRepository;

  SendOtp(this.quicooRemoteAuthRepository);

  @override
  Future<Either<Failure, SendOtpEntity>> call(params) {
    return quicooRemoteAuthRepository.sendOtp(params);
  }
}

class SendOtpParams {
  final String countryID;
  final String roleID;
  final String identifier;

  SendOtpParams({
    required this.countryID,
    required this.roleID,
    required this.identifier,
  });
}
