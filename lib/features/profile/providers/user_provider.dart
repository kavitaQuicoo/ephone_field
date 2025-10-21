import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_storage/get_storage.dart';
import 'package:quicoo_driver_app/features/profile/i_user_profile_api.dart';
import 'package:quicoo_driver_app/features/profile/models/update_profile.dart';
import 'package:quicoo_driver_app/features/profile/models/user_modal.dart';
import 'package:quicoo_driver_app/service/remote_data/user_profile_api.dart';

/// API provider for dependency injection
/// 
 int mapDialCode(String countryCode) {
  switch (countryCode) {
    case "AU":
      return 61;
    case "IN":
      return 91;
    case "AE":
      return 971;
    case "US":
      return 1;
    default:
      return 0;
  }
}

final iUserProfileApiProvider = Provider<IUserProfileApi>((ref) {
  return UserProfileApi(); // return, don't throw
});


/// User profile state notifier
final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, AppUserModel?>(
  (ref) {
    final api = ref.watch(iUserProfileApiProvider); // works fine now
    return UserProfileNotifier(api);
  },
);


class UserProfileNotifier extends StateNotifier<AppUserModel?> {
  final IUserProfileApi api;
  final GetStorage _storage = GetStorage();
  static const String _userKey = 'current_user';

  UserProfileNotifier(this.api) : super(null) {
    _loadUserFromStorage(); // Load cached user first
    fetchUser(); // Then fetch from API
  }

  /// Load user from local storage
  void _loadUserFromStorage() {
    final jsonString = _storage.read<String>(_userKey);
    if (jsonString != null && jsonString.isNotEmpty) {
      state = AppUserModel.fromJson(jsonDecode(jsonString));
    }
  }

  /// Fetch user profile from API
  Future<void> fetchUser() async {
    try {
      print("==fetching user profile==");
      final response = await api.getProfile();
      if (response.data != null) {
        setUser(response.data!);
      }
    } catch (e, stackTrace) {
      print("Error fetching profile: $e\n$stackTrace");
    }
  }

  /// Update user profile via API
  Future<void> updateUserProfile(ProfileParam updatedUser) async {
    try {
      final response = await api.updateProfile(updatedUser);
      if (response.data != null) {
        setUser(response.data!); // Update state + storage
      }
    } catch (e, stackTrace) {
      print("Error updating profile: $e\n$stackTrace");
      rethrow;
    }
  }

  /// Set user state + save locally
  void setUser(AppUserModel user) {
    state = user;
    _storage.write(_userKey, jsonEncode(user));
  }

  /// Clear user data
  void clearUser() {
    state = null;
    _storage.remove(_userKey);
  }

  /// Get user directly from local storage
  AppUserModel? getUserFromLocal() {
    final jsonString = _storage.read<String>(_userKey);
    if (jsonString != null && jsonString.isNotEmpty) {
      return AppUserModel.fromJson(jsonDecode(jsonString));
    }
    return null;
  }
}
