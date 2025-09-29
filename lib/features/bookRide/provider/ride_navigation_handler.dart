import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/bookRide/models/ride_status_modal.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/book_ride_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_polling_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_manager_provider.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ride_status_modal.dart';
import '../provider/ride_status_provider.dart';/// Keys used for storing the current ride GUID in shared preferences

/// Keys used for storing the current ride GUID in shared preferences
class RidePreferenceKeys {
  static const String currentRideGuid = 'current_ride_guid';
}

/// Provider for the app startup ride status check
final rideStartupCheckProvider = FutureProvider<bool>((ref) async {
  await Future.delayed(
    const Duration(milliseconds: 500),
  ); // Small delay for app to stabilize

  try {
    // Get stored ride GUID
    final rideGuid = await getCurrentRideGuid();

    // If no ride GUID stored, no navigation needed
    if (rideGuid == null || rideGuid.isEmpty) {
      return false;
    }

    // Process ride status directly here instead of calling _processRideStatus
    final rideStatusModel = await fetchRideStatus(rideGuid);

    if (rideStatusModel == null || rideStatusModel.data == null) {
      await clearCurrentRideGuid();
      return false;
    }

    // Store the ride status in provider
    ref.read(rideStatusProvider.notifier).state = rideStatusModel;

    // Start polling for status updates
    final pollingFunction = ref.read(rideStatusPollingProvider);
    pollingFunction(rideGuid: rideGuid, start: true);

    return true;
  } catch (e) {
    debugPrint("Error checking ride status: $e");
    return false;
  }
});

/// Shared preferences operations for ride GUID

Future<void> saveCurrentRideGuid(String rideGuid) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(RidePreferenceKeys.currentRideGuid, rideGuid);
}

Future<void> clearCurrentRideGuid() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(RidePreferenceKeys.currentRideGuid);
}

Future<String?> getCurrentRideGuid() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(RidePreferenceKeys.currentRideGuid);
}

/// Process ride status and update providers - internal helper function
Future<bool> _processRideStatus(dynamic ref, String rideGuid) async {
  try {
    final rideStatusModel = await fetchRideStatus(rideGuid);

    if (rideStatusModel == null || rideStatusModel.data == null) {
      await clearCurrentRideGuid();
      return false;
    }

    // Store the ride status in provider
    ref.read(rideStatusProvider.notifier).state = rideStatusModel;

    // Start polling for status updates
    final pollingFunction = ref.read(rideStatusPollingProvider);
    pollingFunction(rideGuid: rideGuid, start: true);

    return true;
  } catch (e) {
    debugPrint("Error processing ride status: $e");
    return false;
  }
}

/// Check for any ongoing ride when app restarts
Future<bool> checkAndNavigateToRideScreen(
  WidgetRef ref, {
  String? rideGuid,
}) async {
  try {
    // Use provided GUID or get from storage
    final guid = rideGuid ?? await getCurrentRideGuid();

    if (guid == null || guid.isEmpty) {
      return false;
    }

    return await _processRideStatus(ref, guid);
  } catch (e) {
    debugPrint("Error checking ride status: $e");
    return false;
  }
}

/// Check ride status and navigate to appropriate screen
Future<void> checkAndNavigateToRideStatus(
  BuildContext context,
  WidgetRef ref,
) async {
  try {
    // Try to get the ride status from local storage/API
    final hasActiveRide = await checkAndNavigateToRideScreen(ref);

    if (!hasActiveRide) {
      // Use static demo data if needed
      final staticResponse = _getStaticDemoResponse();
      final rideStatusModel = RideStatusModel.fromJson(staticResponse);

      ref.read(rideStatusProvider.notifier).state = rideStatusModel;
      // ignore: use_build_context_synchronously
      handleRideStatusNavigation(context, rideStatusModel.data?.status!,ref);
    }
  } catch (e) {
    debugPrint("Error checking ride status: $e");
  }
}

/// Get static demo response for testing
Map<String, dynamic> _getStaticDemoResponse() {
  return {
    "responseCode": 0,
    "message": "Success",
    "data": {
      "status": "Ongoing", // Change status here for testing
      "driver": {
        "userGuid": "TEST_DRIVER_123",
        "firstName": "John",
        "lastName": "Doe",
        "countryCode": "US",
        "phoneNumber": "+1234567890",
        "rating": "4.8",
        "profilePic": "https://via.placeholder.com/150",
      },
      "vehicle": {
        "vehicleModel": "Toyota Prius",
        "vehicleYear": "2020",
        "vehicleRegNumber": "ABC-1234",
        "vehicleColor": "Red",
        "makeName": "Toyota",
      },
    },
  };
}

/// Fetch the current ride status from the API
Future<RideStatusModel?> fetchRideStatus(String rideGuid) async {
  try {
    final authStorage = GetIt.I<IAuthLocalStorageService>();
    var token = authStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    //  final staticResponse = _getStaticDemoResponse();
    // final rideStatusModel = RideStatusModel.fromJson(staticResponse);

    // return rideStatusModel;

    final dio = Dio();
    dio.options.headers['Authorization'] = 'Bearer $token';

    final response = await dio.get(
      '${APIService.instance.baseUrl}/ride/status/$rideGuid',
    );

    if (response.statusCode == 200 && response.data != null) {
      return RideStatusModel.fromJson(response.data);
    }

    return null;
  } catch (e) {
    debugPrint("Error fetching ride status: $e");
    return null;
  }
}

/// Handle navigation based on ride status
void handleRideStatusNavigation(BuildContext context, String? status, WidgetRef ref) {
  if (status == null) return;

  // Convert to lowercase for case-insensitive comparison
  final lowerStatus = status.toLowerCase();
  
  // Get current route name
  final currentRoute = GoRouterState.of(context).name;
  
  // Update the status in the centralized manager
  ref.read(rideStatusManagerProvider.notifier).updateStateBasedOnRideStatus();
  
  // Handle navigation based on status
  if (lowerStatus.contains('assigned')) {
    if (!currentRoute!.contains('assigned')) {
      context.go(AppRoutes.rideDriverAssignedScreen.withLeadingSlash());
    }
  } else if (lowerStatus.contains('arrived')) {
    if (!currentRoute!.contains('assigned')) {
      context.go(AppRoutes.rideDriverAssignedScreen.withLeadingSlash());
    }
  } else if (lowerStatus.contains('ongoing') || lowerStatus.contains('pickup')) {
    if (!currentRoute!.contains('ongoing')) {
      context.go(AppRoutes.rideStatusScreen.withLeadingSlash());
    }
  } else if (lowerStatus.contains('completed')) {
    // Handle ride completion
    if (!currentRoute!.contains('completed')) {
      // Redirect to ride completed screen if you have one
      context.go(AppRoutes.rideCompletedScreen.withLeadingSlash());
    }
  } else if (lowerStatus.contains('cancelled')) {
    // Handle ride cancellation
    if (!currentRoute!.contains('cancelled')) {
      // Redirect to cancelled screen if you have one
      context.go(AppRoutes.rideLocationScreen.withLeadingSlash());
    }
  }
}

/// Map ride status to route
String _getRouteForStatus(String status) {
  switch (status) {
    case 'Assigned':
    case 'Arrived':
      return AppRoutes.rideDriverAssignedScreen.withLeadingSlash();
    case 'Requested':
      return AppRoutes.rideFindingScreen.withLeadingSlash();
    case 'Ongoing':
      return AppRoutes.rideStatusScreen.withLeadingSlash();
    case 'Completed':
    case 'EndedEarly':
      return AppRoutes.rideCompletedScreen.withLeadingSlash();
    case 'Cancelled':
    default:
      return AppRoutes.rideLocationScreen.withLeadingSlash();
  }
}

/// Update rideGuid when a new ride is booked
void updateRideGuidOnBooking(WidgetRef ref) {
  final bookRideState = ref.read(bookRideProvider);
  // final rideGuid = bookRideState.rideGuid;
  final rideGuid =
      "da48719f6532f0734d019d9cc6b57618"; // Static GUID for testing

  if (rideGuid != null && rideGuid.isNotEmpty) {
    saveCurrentRideGuid(rideGuid);

    // Start polling for updates
    ref.read(rideStatusPollingProvider)(rideGuid: rideGuid, start: true);
  }
}
