import 'dart:convert';

import 'package:quicoo_driver_app/service/shared_prefs_helper.dart';
import 'package:quicoo_driver_app/features/auth/user_local_storage_datasource.dart';
import 'package:quicoo_driver_app/models/app_user_model.dart';

class UserLocalStorageService implements IUserLocalStorageService {
  final SharedPrefsHelper prefs;
  String kUserKey = 'user_key';
  UserLocalStorageService(this.prefs);

  @override
  Future<void> saveUser(AppUserModel user) async {
    final jsonString = jsonEncode(user.toJson());
    await prefs.setString(kUserKey, jsonString);
  }

  @override
  Future<AppUserModel?> getUser() async {
    final jsonString = prefs.getString(kUserKey);
    if (jsonString == null) return null;

    final Map<String, dynamic> json = jsonDecode(jsonString);
    return AppUserModel.fromJson(json);
  }

  @override
  Future<void> clearUser() async {
    await prefs.remove(kUserKey);
  }
}
