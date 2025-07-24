import 'package:dartz/dartz.dart';
import 'package:quicoo_driver_app/core/error/exceptions.dart';
import 'package:quicoo_driver_app/core/error/failures.dart';
import 'package:quicoo_driver_app/core/network/network_info.dart';
import 'package:quicoo_driver_app/features/auth/data/datasources/quicoo_remote_auth_datasource.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/country_list_response_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/send_otp_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/verify_otp_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/repository/quicoo_auth_repository.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/send_otp.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/verify_otp.dart';

class QuicooRemoteAuthRepositoryImpl implements QuicooRemoteAuthRepository {
  final QuicooRemoteAuthDataSource quicooRemoteAuthDataSource;
  final NetWorkInfo networkInfo;

  QuicooRemoteAuthRepositoryImpl({
    required this.quicooRemoteAuthDataSource,
    required this.networkInfo,
  });
  @override
  Future<Either<Failure, CountryListResponseEntity>> getCountryList() async {
    if (await networkInfo.isConnected) {
      try {
        final response = await quicooRemoteAuthDataSource.getCountryList();
        if (response.ecode == null) {
          return Right(response);
        } else {
          return Left(ServerFailure());
        }
      } on ServerException {
        return Left(ServerFailure());
      }
    } else {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, SendOtpEntity>> resendOtp(SendOtpParams params) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await quicooRemoteAuthDataSource.resendOtp(params);
        if (response.errorCode == null) {
          return Right(response);
        } else {
          return Left(ServerFailure());
        }
      } on ServerException {
        return Left(ServerFailure());
      }
    } else {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, SendOtpEntity>> sendOtp(SendOtpParams params) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await quicooRemoteAuthDataSource.sendOtp(params);

        if (response.errorCode == null) {
          return Right(response);
        } else {
          return Left(ServerFailure());
        }
      } on ServerException {
        return Left(ServerFailure());
      }
    } else {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, VerifyOtpEntity>> verifyOtp(
    VerifyOtpParams params,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await quicooRemoteAuthDataSource.verifyOtp(params);

        if (response.errorCode == null) {
          return Right(response);
        } else {
          return Left(ServerFailure());
        }
      } on ServerException {
        return Left(ServerFailure());
      }
    } else {
      return Left(ServerFailure());
    }
  }
}
