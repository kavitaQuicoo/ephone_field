import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';

class CancelRideState {
  final bool isLoading;
  final String? error;
  final bool isSuccess;

  CancelRideState({
    this.isLoading = false,
    this.error,
    this.isSuccess = false,
  });

  CancelRideState copyWith({
    bool? isLoading,
    String? error,
    bool? isSuccess,
  }) {
    return CancelRideState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class CancelRideNotifier extends StateNotifier<CancelRideState> {
  late final Dio _dio;
  final _authStorage = GetIt.I<IAuthLocalStorageService>();

  CancelRideNotifier() : super(CancelRideState()) {
    final accessToken = _authStorage.getAccessToken();
    _dio = Dio(BaseOptions(
      baseUrl: 'https://api-staging.quicoo.com',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (accessToken != null) 'Authorization': 'Bearer $accessToken',
      },
    ));
  }

  Future<void> cancelRide({
    required String rideGuid,
    required int endWaypointIndex,
    required Map<String, dynamic> endCoordinate,
    required String endReason,
  }) async {
    try {
      debugPrint('🚗 Cancel Ride Starting');
      debugPrint('📝 Request Data:');
      debugPrint('RideGuid: $rideGuid');
      debugPrint('EndPoint: $endWaypointIndex');
      debugPrint('Coordinates: $endCoordinate');
      debugPrint('Reason: $endReason');

      state = state.copyWith(isLoading: true, error: null);

      final response = await _dio.post(
        '/ride/cancel',
        data: {
          'rideGuid': rideGuid,
          'endWaypointIndex': endWaypointIndex,
          'endCoordinate': endCoordinate,
          'endReason': endReason,
        },
      );
      var data={
         'rideGuid': rideGuid,
          'endWaypointIndex': endWaypointIndex,
          'endCoordinate': endCoordinate,
          'endReason': endReason,

      };
      print("====dtaa $data");

      debugPrint('✅ Response Status: ${response.statusCode}');
      debugPrint('✅ Response Data: ${response.data}');

      final responseCode = response.data['responseCode'];
      final message = response.data['message'];

      if (responseCode == 0 || responseCode == 200) {
        state = state.copyWith(isSuccess: true, isLoading: false);
      } else if (responseCode == 403) {
        throw 'Authentication failed: $message';
      } else {
        throw message ?? 'Failed to cancel ride';
      }

    } on DioException catch (e) {
      debugPrint('🌐 Network Error Details:');
      debugPrint('Status Code: ${e.response?.statusCode}');
      debugPrint('Response Data: ${e.response?.data}');
      
      // Handle 403 specifically
      if (e.response?.statusCode == 403) {
        state = state.copyWith(
          isLoading: false,
          error: e.response?.data['message'] ?? 'Authentication failed',
        );
        return;
      }

      state = state.copyWith(
        isLoading: false,
        error: _getNetworkErrorMessage(e),
      );
    } catch (e) {
      debugPrint('💥 Cancel Error: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  String _getNetworkErrorMessage(DioException e) {
    if (e.error is SocketException) {
      return 'No internet connection. Please check your network.';
    }
    
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please try again.';
      case DioExceptionType.badResponse:
        return 'Server error (${e.response?.statusCode}). Please try again.';
      default:
        return 'Network error occurred. Please try again.';
    }
  }
}

final cancelRideProvider = StateNotifierProvider<CancelRideNotifier, CancelRideState>((ref) {
  return CancelRideNotifier();
});

