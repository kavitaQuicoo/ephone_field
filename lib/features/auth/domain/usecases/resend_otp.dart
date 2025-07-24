import 'package:dartz/dartz.dart';
import 'package:quicoo_driver_app/core/error/failures.dart';
import 'package:quicoo_driver_app/core/usecase/usecase.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/send_otp_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/repository/quicoo_auth_repository.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/send_otp.dart';

class ResendOtp implements Usecase<SendOtpEntity, SendOtpParams> {
  final QuicooRemoteAuthRepository quicooRemoteAuthRepository;

  ResendOtp(this.quicooRemoteAuthRepository);

  @override
  Future<Either<Failure, SendOtpEntity>> call(params) {
    return quicooRemoteAuthRepository.resendOtp(params);
  }
}
