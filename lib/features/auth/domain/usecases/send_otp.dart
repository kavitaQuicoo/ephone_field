import 'package:dartz/dartz.dart';
import 'package:quicoo_driver_app/core/error/failures.dart';
import 'package:quicoo_driver_app/core/usecase/usecase.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/send_otp_entity.dart';

class SendOtp implements Usecase<SendOtpEntity, SendOtpParams> {
  @override
  Future<Either<Failure, SendOtpEntity>> call(params) {
    // TODO: implement call
    throw UnimplementedError();
  }
}

class SendOtpParams {}
