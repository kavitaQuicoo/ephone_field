abstract class IAuthLocalStorageService {
  Future<void> saveAccessToken(String token);
  String? getAccessToken();
  Future<void> clearToken();
  String? lastOnboardingScreen();
  Future<void> saveLastOnboardingScreen(String path);
  Future<void> clearLastOnboardingScreen();
  String? lastRideStatusUrl();
  String? getLastRideGuid();
  Future<void> setLastRideGuid(String rideGuid);
  Future<void> clearLastRideGuid();
}
