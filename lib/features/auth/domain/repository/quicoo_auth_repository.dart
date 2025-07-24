import 'package:dartz/dartz.dart';
import 'package:quicoo_driver_app/core/error/failures.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/country_list_response_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/send_otp_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/verify_otp_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/resend_otp.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/send_otp.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/verify_otp.dart';

abstract class QuicooRemoteAuthRepository {
  Future<Either<Failure, CountryListResponseEntity>> getCountryList();

  Future<Either<Failure, SendOtpEntity>> sendOtp(SendOtpParams params);

  Future<Either<Failure, SendOtpEntity>> resendOtp(SendOtpParams params);

  Future<Either<Failure, VerifyOtpEntity>> verifyOtp(VerifyOtpParams params);
}
