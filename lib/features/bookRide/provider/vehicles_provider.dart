import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/vehicle.dart';
import '../models/vehicle_request.dart';
import '../../../core/api/api_service.dart';

class VehicleState {
  final List<Vehicle> vehicles;
  final bool isLoading;
  final String? error;

  VehicleState({
    this.vehicles = const [],
    this.isLoading = false,
    this.error,
  });

  VehicleState copyWith({
    List<Vehicle>? vehicles,
    bool? isLoading,
    String? error,
  }) {
    return VehicleState(
      vehicles: vehicles ?? this.vehicles,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class VehicleNotifier extends StateNotifier<VehicleState> {
  VehicleNotifier() : super(VehicleState());

  Future<void> fetchVehicles(VehicleRequest request) async {
    state = state.copyWith(isLoading: true, error: null);
    debugPrint('Fetching vehicles with request: ${request.toJson()}');

    try {
      final response = await APIService.instance.request(
        '/ride/vehicles',
        DioMethod.post,
        param: request.toJson(),
        fromJson: (json) {
        
          final data = json;
          final vehicles = data['vehicles'] as List?;
          if (vehicles == null || vehicles.isEmpty) {
            throw 'No vehicles available';
          }
          
          // Update global totals
          Vehicle.updateTotalsFromJson(data);
          
          // Map vehicle data with all details
          return vehicles.map((v) {
            final vehicleDetails = v as Map<String, dynamic>;
            return Vehicle(
              vehicleGuid: vehicleDetails['vehicleGuid']?.toString() ?? '',
              vehicleType: vehicleDetails['vehicleType']?.toString() ?? '',
              vehicleDesc: vehicleDetails['vehicleDesc']?.toString() ?? '',
              maxPassengers: vehicleDetails['maxPassengers']?.toString() ?? '0',
              baseFare: (vehicleDetails['baseFare'] as num?)?.toDouble() ?? 0.0,
              driversCount: (vehicleDetails['driversCount'] as num?)?.toInt() ?? 0,
              estimatedFare: (vehicleDetails['estimatedFare'] as num?)?.toDouble() ?? 0.0,
            );
          }).toList();
        },
      );

      debugPrint('Response Code: ${response.responseCode}, Message: ${response.message}');

      if (response.responseCode == 0 || response.responseCode == 200) {
        final vehicles = response.data ?? [];
        if (vehicles.isEmpty) {
          state = state.copyWith(
            vehicles: [],
            error: 'No vehicles currently available in your area',
            isLoading: false,
          );
        } else {
          state = state.copyWith(
            vehicles: vehicles,
            isLoading: false,
          );
        }
      } else {
        state = state.copyWith(
          error: response.message,
          isLoading: false,
        );
      }
    } catch (e) {
      debugPrint('Error fetching vehicles: $e');
      final errorMessage = e.toString().contains('No vehicles available') 
          ? 'No vehicles currently available in your area'
          : 'Failed to load vehicles: $e';
          
      state = state.copyWith(
        error: errorMessage,
        isLoading: false,
      );
    }
  }
}

final vehiclesProvider = StateNotifierProvider<VehicleNotifier, VehicleState>((ref) {
  return VehicleNotifier();
});