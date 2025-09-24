import 'package:flutter_riverpod/flutter_riverpod.dart';

class RideOptionsState {
  final String selectedRideTime;
  final String selectedRiderType;

  RideOptionsState({
    this.selectedRideTime = "Ride Now",
    this.selectedRiderType = "For Me",
  });

  RideOptionsState copyWith({
    String? selectedRideTime,
    String? selectedRiderType,
  }) {
    return RideOptionsState(
      selectedRideTime: selectedRideTime ?? this.selectedRideTime,
      selectedRiderType: selectedRiderType ?? this.selectedRiderType,
    );
  }
}

class RideOptionsNotifier extends StateNotifier<RideOptionsState> {
  RideOptionsNotifier() : super(RideOptionsState());

  void updateRideTime(String rideTime) {
    state = state.copyWith(selectedRideTime: rideTime);
  }

  void updateRiderType(String riderType) {
    state = state.copyWith(selectedRiderType: riderType);
  }
}

final rideOptionsProvider = StateNotifierProvider<RideOptionsNotifier, RideOptionsState>((ref) {
  return RideOptionsNotifier();
});