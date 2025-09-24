import 'package:quicoo_driver_app/models/app_user_model.dart';

abstract class IUserLocalStorageService {
  Future<void> saveUser(AppUserModel user);
  Future<AppUserModel?> getUser();
  Future<void> clearUser();
}
