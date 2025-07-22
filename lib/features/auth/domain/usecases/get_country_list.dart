import 'package:dartz/dartz.dart';
import 'package:quicoo_driver_app/core/error/failures.dart';
import 'package:quicoo_driver_app/core/usecase/usecase.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/country_list_response_entity.dart';
import 'package:quicoo_driver_app/features/auth/domain/repository/quicoo_auth_repository.dart';

class GetCountryList implements Usecase<CountryListResponseEntity, NoParams> {
  final QuicooRemoteAuthRepository quicooRemoteAuthRepository;
  GetCountryList(this.quicooRemoteAuthRepository);

  @override
  Future<Either<Failure, CountryListResponseEntity>> call(
    NoParams params,
  ) async {
    return await quicooRemoteAuthRepository.getCountryList();
  }
}
