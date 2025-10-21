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

  Future<Map<String, dynamic>?> getFareEstimate(Map<String, dynamic> request) async {
    state = state.copyWith(isLoading: true, error: null);
    debugPrint('Getting fare estimate with request: $request');

    try {
      final response = await APIService.instance.request(
        '/ride/estimate',
        DioMethod.post,
        param: request,
        fromJson: (json) {
          debugPrint('Estimate API Response: $json');
          return json;
        },
      );

      debugPrint('Estimate Response Code: ${response.responseCode}, Message: ${response.message}');

      if (response.responseCode == 0 || response.responseCode == 200) {
        state = state.copyWith(
          data: response.data,
          isLoading: false,
        );
        print("=====> Fare Estimate Data: ${response.data!['coordinates']}");

        return response.data;
      } else {
        state = state.copyWith(
          error: response.message ?? 'Failed to get fare estimate',
          isLoading: false,
        );

        return null;
      }
    } catch (e) {
      debugPrint('Error getting fare estimate: $e');
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );

      return null;
    }
  }
}

final rideEstimateProvider = StateNotifierProvider<RideEstimateNotifier, RideEstimateState>((ref) {
  return RideEstimateNotifier();
});