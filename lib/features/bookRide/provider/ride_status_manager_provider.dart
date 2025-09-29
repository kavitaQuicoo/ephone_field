import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_polling_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_provider.dart';

// Enum to track the ride status state
enum RideStatusState {
  finding,
  assigned,
  arrived,
  ongoing,
  completed,
  cancelled
}

// This class manages the ride status across all screens
class RideStatusManager extends StateNotifier<RideStatusState> {
  final Ref _ref;
  String? _currentRideGuid;
  bool _isPolling = false;
  
  RideStatusManager(this._ref) : super(RideStatusState.finding);
  
  // Start polling for ride status
  void startRideStatusPolling(String rideGuid) {
    // If already polling for this ride, do nothing
    if (_currentRideGuid == rideGuid && _isPolling) {
      return;
    }
    
    // Update state and start polling
    _currentRideGuid = rideGuid;
    _isPolling = true;
    _ref.read(rideStatusPollingProvider)(rideGuid: rideGuid, start: true);
    
    // Listen for status changes
    updateStateBasedOnRideStatus();
  }
  
  // Stop polling for ride status
  void stopRideStatusPolling() {
    if (_currentRideGuid != null && _isPolling) {
      _ref.read(rideStatusPollingProvider)(rideGuid: _currentRideGuid!, start: false);
      _isPolling = false;
    }
  }
  
  // Update state based on ride status from API
  void updateStateBasedOnRideStatus() {
    final rideStatus = _ref.read(rideStatusProvider)?.data?.status?.toLowerCase();
    
    if (rideStatus == null) return;
    
    if (rideStatus.contains('booking') || rideStatus.contains('pending')) {
      state = RideStatusState.finding;
    } else if (rideStatus.contains('assigned')) {
      state = RideStatusState.assigned;
    } else if (rideStatus.contains('arrived')) {
      state = RideStatusState.arrived;
    } else if (rideStatus.contains('pickup') || rideStatus.contains('ongoing')) {
      state = RideStatusState.ongoing;
    } else if (rideStatus.contains('completed')) {
      state = RideStatusState.completed;
    } else if (rideStatus.contains('cancelled')) {
      state = RideStatusState.cancelled;
    }
  }
  
  // Check if polling is active
  bool get isPolling => _isPolling;
  
  // Get current ride GUID
  String? get currentRideGuid => _currentRideGuid;
}

// Provider for the ride status manager
final rideStatusManagerProvider = StateNotifierProvider<RideStatusManager, RideStatusState>((ref) {
  return RideStatusManager(ref);
});
