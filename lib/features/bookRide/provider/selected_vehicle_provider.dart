import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle.dart';

class SelectedVehicleNotifier extends StateNotifier<Vehicle?> {
  SelectedVehicleNotifier() : super(null
    // Initialize with a dummy vehicle
    // Vehicle(
    //   vehicleGuid: 'static-vehicle-1',
    //   vehicleType: 'Q-Comfort',
    //   vehicleDesc: 'Comfortable sedan with space for 4 passengers',
    //   maxPassengers: '4',
    //   baseFare: 15.0,
    //   driversCount: 5,
    //   estimatedFare: 22.50,
    // )
  );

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