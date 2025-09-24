import 'package:quicoo_driver_app/service/shared_prefs_helper.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';

class AuthLocalStorageService implements IAuthLocalStorageService {
  final SharedPrefsHelper prefsHelper;

  AuthLocalStorageService(this.prefsHelper);
  static const _accessTokenKey = 'access_token';

  @override
  Future<void> saveAccessToken(String token) =>
      prefsHelper.setString(_accessTokenKey, token);

  @override
  String? getAccessToken() => prefsHelper.getString(_accessTokenKey);

  @override
  Future<void> clearToken() => prefsHelper.remove(_accessTokenKey);

  static const _lastOnboardingScreenKey = "lastOnboardingScreenKey";

  @override
  String? lastOnboardingScreen() =>
      prefsHelper.getString(_lastOnboardingScreenKey);

  @override
  Future<void> saveLastOnboardingScreen(String path) async {
    prefsHelper.setString(_lastOnboardingScreenKey, path);
  }

  @override
  Future<void> clearLastOnboardingScreen() async {
    prefsHelper.remove(_lastOnboardingScreenKey);
  }
}
