import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Utility class for detecting device type
class AppDeviceType {
  /// Returns the device type as a string
  static String getDeviceType() {
    if (kIsWeb) return "Native"; // Web is treated as Native here (adjust if needed)

    if (Platform.isIOS) {
      // Here you could add device detection logic using device_info_plus plugin
      // But basic split between iPad and iPhone could be done if you integrate device_info_plus
      // For now, let's just return 'iPhone' as generic iOS device

      // If you want to differentiate iPad from iPhone, you will need device_info_plus plugin to check device model
      return "iPhone";
    }

    if (Platform.isAndroid) {
      // Distinguishing phone vs tablet requires additional checks
      // For now, return generic AndroidPhone
      return "AndroidPhone";
    }

    if (Platform.isWindows) {
      // Similarly you can differentiate phone/tablet with more info
      return "WindowsTablet"; // Assume tablet for simplicity
    }

    // Add more platform checks if needed
    return "OtherMobileDevice";
  }
}
