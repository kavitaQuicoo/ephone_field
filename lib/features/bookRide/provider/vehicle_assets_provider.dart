import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A provider that gives access to vehicle asset paths based on vehicle type
final vehicleAssetsProvider = Provider<VehicleAssets>((ref) => VehicleAssets());

/// Class that handles mapping vehicle types to their respective asset paths
class VehicleAssets {
  /// Returns the appropriate asset path for a vehicle type
  String getAssetForType(String type) {
    switch (type.toLowerCase()) {
      case 'q-comfort': return 'assets/images/q_comfort.png';
      case 'q-xl': return 'assets/images/q_xl.png';
      case 'q-lux': return 'assets/images/q_lux.png';
      case 'q-premium': return 'assets/images/business.png';
      default: return 'assets/images/q_comfort.png';
    }
  }
}
