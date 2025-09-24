abstract class IAuthLocalStorageService {
  Future<void> saveAccessToken(String token);
  String? getAccessToken();
  Future<void> clearToken();
  String? lastOnboardingScreen();
  Future<void> saveLastOnboardingScreen(String path);
  Future<void> clearLastOnboardingScreen();
}
