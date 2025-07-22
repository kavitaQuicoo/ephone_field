import 'package:dartz/dartz.dart';
import 'package:quicoo_driver_app/core/error/exceptions.dart';
import 'package:quicoo_driver_app/core/error/failures.dart';
import 'package:quicoo_driver_app/core/network/network_info.dart';
import 'package:quicoo_driver_app/features/auth/data/datasources/quicoo_remote_auth_datasource.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/country_list_response_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/repository/quicoo_auth_repository.dart';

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
        return Right(response);
      } on ServerException {
        return Left(ServerFailure());
      }
    } else {
      return Left(ServerFailure());
    }
  }
}
