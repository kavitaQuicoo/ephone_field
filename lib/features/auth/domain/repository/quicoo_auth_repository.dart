import 'package:dartz/dartz.dart';
import 'package:quicoo_driver_app/core/error/failures.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/country_list_response_entity.dart';

abstract class QuicooRemoteAuthRepository {
  Future<Either<Failure, CountryListResponseEntity>> getCountryList();
}
