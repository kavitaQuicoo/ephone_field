import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle.dart';

class SelectedVehicleNotifier extends StateNotifier<Vehicle?> {
  SelectedVehicleNotifier() : super(null);

  void setVehicle(Vehicle vehicle) {
    state = vehicle;
  }

  void clear() {
    state = null;
  }
}

final selectedVehicleProvider = StateNotifierProvider<SelectedVehicleNotifier, Vehicle?>((ref) {
  return SelectedVehicleNotifier();
});


class SelectedEstimteGuidNotifier extends StateNotifier<String?> {
  SelectedEstimteGuidNotifier() : super(null);

  void setEstimateGuid(String vehicle) {
    state = vehicle;
  }

  void clear() {
    state = null;
  }
}

final selectedEstimateGuidProvider = StateNotifierProvider<SelectedEstimteGuidNotifier, String?>((ref) {
  return SelectedEstimteGuidNotifier();
});