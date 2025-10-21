import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/vehicle.dart';
import '../models/vehicle_request.dart';
import '../../../core/api/api_service.dart';

/// --------------------- Vehicle State ---------------------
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

/// --------------------- Vehicle Notifier ---------------------
class VehicleNotifier extends StateNotifier<VehicleState> {
  VehicleNotifier() : super(VehicleState());

  /// Store API-level datetime
  DateTime? localDateTime;

  Future<void> fetchVehicles(VehicleRequest request) async {
    state = state.copyWith(isLoading: true, error: null);
    debugPrint('Fetching vehicles with request: ${request.toJson()}');

    try {
      final response = await APIService.instance.request(
        '/ride/vehicles',
        DioMethod.post,
        param: request.toJson(),
        fromJson: (json) {
          debugPrint('Raw API Response: $json');
          
          // The response itself is the data, no 'data' wrapper
          final data = json as Map<String, dynamic>;
          debugPrint('Parsed data: $data');

          // Parse API-level datetime (if exists)
          final dtStr = data['localDateTime'] as String?;
          localDateTime = dtStr != null ? DateTime.parse(dtStr) : null;

          // Parse vehicle list
          final vehiclesJson = data['vehicles'] as List?;
          if (vehiclesJson == null) throw 'Invalid vehicles format';

          debugPrint('Vehicles JSON length: ${vehiclesJson.length}');

          Vehicle.updateTotalsFromJson(data);

          final vehicleList = vehiclesJson
              .map((v) => Vehicle.fromJson(v, dt: localDateTime))
              .toList();
          
          debugPrint('Parsed vehicles count: ${vehicleList.length}');
          return vehicleList;
        },
      );

      debugPrint('Response Code: ${response.responseCode}, Message: ${response.message}');
      debugPrint('Response data type: ${response.data.runtimeType}');
      debugPrint('Response data: ${response.data}');

      if (response.responseCode == 0 || response.responseCode == 200) {
        final vehicles = response.data ?? [];
        debugPrint('Final vehicles count: ${vehicles.length}');
        
        if (vehicles.isEmpty) {
          state = state.copyWith(
            vehicles: [],
            error: 'No vehicles currently available in your area',
            isLoading: false,
          );
        } else {
          state = state.copyWith(vehicles: vehicles, isLoading: false);
          debugPrint('State updated with ${vehicles.length} vehicles');
        }
      } else {
        state = state.copyWith(error: response.message, isLoading: false);
      }
    } catch (e) {
      debugPrint('Error fetching vehicles: $e');
      final errorMessage = e.toString().contains('No vehicles available')
          ? 'No vehicles currently available in your area'
          : 'Failed to load vehicles: $e';

      state = state.copyWith(error: errorMessage, isLoading: false);
    }
  }
}
final vehiclesProvider = StateNotifierProvider<VehicleNotifier, VehicleState>((
  ref,
) {
  return VehicleNotifier();
});
