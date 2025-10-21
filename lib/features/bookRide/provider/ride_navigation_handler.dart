import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/models/ride_status_modal.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/book_ride_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_polling_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_manager_provider.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ride_status_modal.dart';
import '../provider/ride_status_provider.dart';

/// Provider for the app startup ride status check
final rideStartupCheckProvider = FutureProvider<bool>((ref) async {
  await Future.delayed(
    const Duration(milliseconds: 500),
  ); // Small delay for app to stabilize

  try {
    // Process ride status directly here instead of calling _processRideStatus
    final rideStatusModel = await fetchRideStatus();

    // Store the ride status in provider
    ref.read(rideStatusProvider.notifier).state = rideStatusModel;

    // Start polling for status updates
    final pollingFunction = ref.read(rideStatusPollingProvider);
    pollingFunction(rideGuid: rideStatusModel!.data?.rideGuid, start: true);

    return true;
  } catch (e) {
    debugPrint("Error checking ride status: $e");
    return false;
  }
});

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
Future<RideStatusModel?> fetchRideStatus() async {
  try {
    final authStorage = GetIt.I<IAuthLocalStorageService>();
    var token = authStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    final dio = Dio();
    dio.options.headers['Authorization'] = 'Bearer $token';

    final response = await dio.get(
      '${APIService.instance.baseUrl}/ride/status',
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
void handleRideStatusNavigation(
  BuildContext context,
  String? status,
  String? rideGuid,

  WidgetRef ref,
) {
  if (status == null) return;

  // Convert to lowercase for case-insensitive comparison
  final lowerStatus = status.toLowerCase();

  // Get current route name
  final currentRoute = GoRouterState.of(context).name;

  // Update the status in the centralized manager
  ref.read(rideStatusManagerProvider.notifier).updateStateBasedOnRideStatus();

  // Set up default locations for active rides if not already set
  _ensureLocationsAreSet(ref);

  // Handle navigation based on status
  if (lowerStatus.contains('assigned')) {
    if (!currentRoute!.contains('assigned')) {
      context.go(AppRoutes.rideFindingScreen.withLeadingSlash(),extra: rideGuid);
    }
  } else if (lowerStatus.contains('arrived')) {
    if (!currentRoute!.contains('assigned')) {
      context.go(AppRoutes.rideFindingScreen.withLeadingSlash(),extra: rideGuid );
    }
  } else if (lowerStatus.contains('requested')) {
    if (!currentRoute!.contains('requested')) {
      context.go(AppRoutes.rideFindingScreen.withLeadingSlash(),extra: rideGuid);
    }
  } else if (lowerStatus.contains('ongoing') ||
      lowerStatus.contains('pickup')) {
    if (!currentRoute!.contains('ongoing')) {
      context.go(AppRoutes.rideFindingScreen.withLeadingSlash(),extra: rideGuid);
    }
  } else if (lowerStatus.contains('completed')) {
    // Handle ride completion
    if (!currentRoute!.contains('completed')) {
      // Redirect to ride completed screen if you have one
      // context.go(AppRoutes.dashboard.withLeadingSlash());
    }
  } else if (lowerStatus.contains('cancelled')) {
    // Handle ride cancellation
    if (!currentRoute!.contains('cancelled')) {
      // Redirect to cancelled screen if you have one
      // context.go(AppRoutes.dashboard.withLeadingSlash());
    }
  }
}

void handleRideStatusNavigationActiveRide(
  BuildContext context,
  String? status,
  WidgetRef ref,
) {
  if (status == null) return;

  // Convert to lowercase for case-insensitive comparison
  final lowerStatus = status.toLowerCase();

  // Get current route name
  final currentRoute = GoRouterState.of(context).name;

  // Update the status in the centralized manager
  ref.read(rideStatusManagerProvider.notifier).updateStateBasedOnRideStatus();

  // Set up default locations for active rides if not already set
  _ensureLocationsAreSet(ref);

  // Handle navigation based on status
  if (lowerStatus.contains('assigned')) {
    if (!currentRoute!.contains('assigned')) {
      context.go(AppRoutes.rideToPickupScreen.withLeadingSlash());
    }
  } else if (lowerStatus.contains('arrived')) {
    if (!currentRoute!.contains('arrived')) {
      context.go(AppRoutes.rideToPickupScreen.withLeadingSlash());
    }
  } else if (lowerStatus.contains('requested')) {
    if (!currentRoute!.contains('requested')) {
      context.go(AppRoutes.rideFindingScreen.withLeadingSlash());
    }
  } else if (lowerStatus.contains('ongoing') ||
      lowerStatus.contains('pickup')) {
    if (!currentRoute!.contains('ongoing')) {
      context.go(AppRoutes.rideToPickupScreen.withLeadingSlash());
    }
  } else if (lowerStatus.contains('completed')) {
    // Handle ride completion
    if (!currentRoute!.contains('completed')) {
      // Redirect to ride completed screen if you have one
      // context.go(AppRoutes.dashboard.withLeadingSlash());
    }
  } else if (lowerStatus.contains('cancelled')) {
    // Handle ride cancellation
    if (!currentRoute!.contains('cancelled')) {
      // Redirect to cancelled screen if you have one
      // context.go(AppRoutes.dashboard.withLeadingSlash());
    }
  }
}

/// Ensure locations are set for active rides
void _ensureLocationsAreSet(WidgetRef ref) {
  // Import the location provider and model at the top of the file
  // This is a helper function to ensure locations are available
  final locationsState = ref.read(selectedLocationsProvider);

  if (locationsState.pickup == null || locationsState.destination == null) {
    // Set default Melbourne locations
    final pickupLocation = PlaceSuggestion(
      name: "Current Location",
      address: "Melbourne VIC, Australia",
      latitude: -37.8136,
      longitude: 144.9631,
      distance: "0",
    );

    final destinationLocation = PlaceSuggestion(
      name: "Destination",
      address: "Melbourne VIC, Australia",
      latitude: -37.8170,
      longitude: 144.9670,
      distance: "0",
    );

    if (locationsState.pickup == null) {
      ref.read(selectedLocationsProvider.notifier).setPickup(pickupLocation);
    }

    if (locationsState.destination == null) {
      ref
          .read(selectedLocationsProvider.notifier)
          .setDestination(destinationLocation);
    }

    debugPrint("Set default locations for navigation");
  }
}
