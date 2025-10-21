abstract class IAuthLocalStorageService {
  Future<void> saveAccessToken(String token);
  String? getAccessToken();
  Future<void> clearToken();
  Future<void> saveLastOnboardingScreen(String path);
  String? lastOnboardingScreen();
  Future<void> saveSkip(bool value);
  bool? getSkip();

  Future<void> clearLastOnboardingScreen();
}
