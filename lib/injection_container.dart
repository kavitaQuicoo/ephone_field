import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:quicoo_driver_app/features/auth/i_services_api.dart';
import 'package:quicoo_driver_app/features/profile/i_user_profile_api.dart';

import 'package:quicoo_driver_app/service/local_data/auth_local_storage_service.dart';
import 'package:quicoo_driver_app/service/remote_data/auth_api.dart';
import 'package:quicoo_driver_app/service/remote_data/services_api.dart';
import 'package:quicoo_driver_app/service/remote_data/utility_api.dart';
import 'package:quicoo_driver_app/state/country_app_state/i_fetch_country_api.dart';

import 'package:quicoo_driver_app/core/logging/custom_logger.dart';
import 'package:quicoo_driver_app/core/network/network_info.dart';
import 'package:quicoo_driver_app/service/shared_prefs_helper.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/auth/i_auth_api.dart';
import 'package:quicoo_driver_app/service/remote_data/user_profile_api.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //core
  sl.registerSingletonAsync<SharedPrefsHelper>(
    () async => await SharedPrefsHelper().init(),
  );
  sl.registerLazySingleton<NetWorkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton(() => InternetConnectionChecker.createInstance());
  sl.registerLazySingleton(() => AppLogger());
  sl.registerLazySingleton<EventBus>(() => EventBus());




  sl.registerLazySingleton<IAuthLocalStorageService>(
    () => AuthLocalStorageService(sl()),
  );

  sl.registerLazySingleton<IAuthApi>(() => AuthApi());
  sl.registerLazySingleton<IUserProfileApi>(() => UserProfileApi());
  sl.registerLazySingleton<IServicesApi>(() => ServicesApi());

  sl.registerLazySingleton<IFetchCountryApi>(() => UtilityApi());
 

}
