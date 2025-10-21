import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/i_trip_details_api.dart';
import 'package:quicoo_driver_app/features/profile/i_user_profile_api.dart';
import 'package:quicoo_driver_app/injection_container.dart' as GetStorage;

import 'package:quicoo_driver_app/service/local_data/auth_local_storage_service.dart';
import 'package:quicoo_driver_app/service/location_service.dart';
import 'package:quicoo_driver_app/service/remote_data/auth_api.dart';


import 'package:quicoo_driver_app/service/remote_data/trip_details_api.dart';
import 'package:quicoo_driver_app/core/logging/custom_logger.dart';
import 'package:quicoo_driver_app/core/network/network_info.dart';
import 'package:quicoo_driver_app/service/shared_prefs_helper.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/auth/i_auth_api.dart';
import 'package:quicoo_driver_app/service/remote_data/user_profile_api.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //core

  sl.registerLazySingleton(() => AppLogger());
  sl.registerLazySingleton<EventBus>(() => EventBus());
 
  sl.registerLazySingleton(() => LocationService());

  //DataSources
  //sl.registerLazySingleton<QuicooRemoteAuthDataSource>(() => QuicooRemoteAuthDataSourceImpl());
  // sl.registerLazySingleton<ProfileRemoteDataSource>(() => ProfileRemoteDataSourceImpl());

  //Repositories
  // sl.registerLazySingleton<CountriesRepo>(() => CountriesRepoImpl());
  //sl.registerLazySingleton<AppUserRepository>(() => AppUserRepositoryImpl());
  //sl.registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl());

  // sl.registerLazySingleton<AuthLocalStorageRepository>(
  //   () => AuthLocalStorageRepositoryImpl(sl()),
  // );

  sl.registerLazySingleton<IAuthLocalStorageService>(
    () => AuthLocalStorageService(),
  );

  sl.registerLazySingleton<IAuthApi>(() => AuthApi());
  sl.registerLazySingleton<IUserProfileApi>(() => UserProfileApi());

 



  sl.registerLazySingleton<ITripDetailsApi>(() => TripDetailsApi());
  // sl.registerSingletonAsync<QuicooRemoteAuthRepository>(
  //   () async => QuicooRemoteAuthRepositoryImpl(
  //     quicooRemoteAuthDataSource: sl(),
  //     authLocalStorageDataSource: sl(),
  //     networkInfo: sl()),
  //   dependsOn: [SharedPrefsHelper],
  // );
  // sl.registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl());

  //UseCases
  // sl.registerLazySingleton(() => GetCountryList(sl()));
  // sl.registerLazySingleton(() => AuthOtp(sl()));
  // sl.registerLazySingleton(() => AuthOtpVerification(sl()));

  //sl.registerLazySingleton(() => GetProfile(sl()));
  // sl.registerLazySingleton(() => UpdateProfile(sl()));
  // sl.registerLazySingleton(() => ProfileVerify(sl()));
  // sl.registerLazySingleton(() => ResendOtp(sl()));

  //cubit
  //sl.registerLazySingleton(() => AppUserCubit(sl()));
  //sl.registerLazySingleton(() => ProfileCubit(sl()));
  //sl.registerLazySingleton(() => GetCountriesCubit(countriesRepo: sl()));
  //sl.registerLazySingleton(() => OtpCubit(sl(),sl()));
}
