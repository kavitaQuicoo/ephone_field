// lib/utils/vehicle_assets.dart
class VehicleAssets {
  // Private constructor to prevent instantiation
  VehicleAssets._();

  /// Returns the asset path for a given vehicle type
  static String getAsset(String type) {
    switch (type.toLowerCase()) {
      case 'q-comfort':
        return 'assets/images/q_comfort.png';
      case 'q-xl':
        return 'assets/images/q_xl.png';
      case 'q-lux':
        return 'assets/images/q_lux.png';
      case 'q-premium':
        return 'assets/images/business.png';
      default:
        return 'assets/images/q_comfort.png';
    }
  }
}
