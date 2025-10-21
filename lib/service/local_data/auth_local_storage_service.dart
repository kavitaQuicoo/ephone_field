import 'package:get_storage/get_storage.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';

class AuthLocalStorageService implements IAuthLocalStorageService {
  final GetStorage _storage = GetStorage();

  static const _accessTokenKey = 'access_token';
  static const _lastOnboardingScreenKey = 'lastOnboardingScreenKey';

  /// Access Token

  @override
  Future<void> saveAccessToken(String token) async {
    await _storage.write(_accessTokenKey, token);
  }

  @override
  String? getAccessToken() {
    return _storage.read<String>(_accessTokenKey);
  }

  @override
  Future<void> clearToken() async {
    await _storage.remove(_accessTokenKey);
  }

  /// Last Onboarding Screen
  @override
  Future<void> saveLastOnboardingScreen(String path) async {
    await _storage.write(_lastOnboardingScreenKey, path);
  }

  @override
  String? lastOnboardingScreen() {
    return _storage.read<String>(_lastOnboardingScreenKey);
  }

  @override
  Future<void> clearLastOnboardingScreen() async {
    await _storage.remove(_lastOnboardingScreenKey);
  }

  @override
  Future<void> saveSkip(bool value) async {
    await _storage.write("showSkip", value);
  }

  @override
  bool? getSkip() {
    return _storage.read<bool>("showSkip");
  }
}
