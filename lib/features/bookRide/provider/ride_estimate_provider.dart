import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_service.dart';

class RideEstimateState {
  final Map<String, dynamic>? data;
  final bool isLoading;
  final String? error;

  RideEstimateState({
    this.data,
    this.isLoading = false,
    this.error,
  });

  RideEstimateState copyWith({
    Map<String, dynamic>? data,
    bool? isLoading,
    String? error,
  }) {
    return RideEstimateState(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class RideEstimateNotifier extends StateNotifier<RideEstimateState> {
  RideEstimateNotifier() : super(RideEstimateState());

  Future<void> getFareEstimate(Map<String, dynamic> request) async {
    state = state.copyWith(isLoading: true, error: null);
    debugPrint('Getting fare estimate with request: $request');

    try {
      final response = await APIService.instance.request(
        '/ride/estimate',
        DioMethod.post,
        param: request,
        fromJson: (json) {
        
          return json;
        },
      );

     

      if (response.responseCode == 0 || response.responseCode == 200) {
        state = state.copyWith(
          data: response.data,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          error: response.message ?? 'Failed to get fare estimate',
          isLoading: false,
        );
      }
    } catch (e) {
      debugPrint('Error getting fare estimate: $e');
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
    }
  }
}

final rideEstimateProvider = StateNotifierProvider<RideEstimateNotifier, RideEstimateState>((ref) {
  return RideEstimateNotifier();
});