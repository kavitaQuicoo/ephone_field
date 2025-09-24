import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';


class DriverPositionState {
  final LatLng? position;
  final bool isLoading;
  final String? error;

  DriverPositionState({
    this.position,
    this.isLoading = false,
    this.error,
  });

  DriverPositionState copyWith({
    LatLng? position,
    bool? isLoading,
    String? error,
  }) {
    return DriverPositionState(
      position: position ?? this.position,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class DriverPositionNotifier extends StateNotifier<DriverPositionState> {
  DriverPositionNotifier() : super(DriverPositionState());

  void updatePosition(LatLng newPosition) {
    state = state.copyWith(
      position: newPosition,
      isLoading: false,
      error: null,
    );
  }

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  void setError(String message) {
    state = state.copyWith(
      error: message,
      isLoading: false,
    );
  }
}

final driverPositionProvider = StateNotifierProvider<DriverPositionNotifier, DriverPositionState>((ref) {
  return DriverPositionNotifier();
});