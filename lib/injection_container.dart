import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:quicoo_driver_app/core/network/network_info.dart';
import 'package:quicoo_driver_app/features/auth/data/datasources/quicoo_remote_auth_datasource.dart';
import 'package:quicoo_driver_app/features/auth/data/repository/quicoo_auth_repository_impl.dart';
import 'package:quicoo_driver_app/features/auth/domain/repository/quicoo_auth_repository.dart';
import 'package:quicoo_driver_app/features/auth/domain/usecases/get_country_list.dart';
import 'package:quicoo_driver_app/features/auth/presentation/cubit/get_country/get_countries_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //cubit
  sl.registerLazySingleton(() => GetCountriesCubit(getCountryList: sl()));
  //UseCases
  sl.registerLazySingleton(() => GetCountryList(sl()));

  //Repositories
  sl.registerLazySingleton<QuicooRemoteAuthRepository>(
    () => QuicooRemoteAuthRepositoryImpl(
      quicooRemoteAuthDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  //DataSources
  sl.registerLazySingleton<QuicooRemoteAuthDataSource>(
    () => QuicooRemoteAuthDataSourceImpl(),
  );
  //core
  sl.registerLazySingleton<NetWorkInfo>(() => NetworkInfoImpl(sl()));

  //external
  sl.registerLazySingleton(() => InternetConnectionChecker.createInstance());
}
