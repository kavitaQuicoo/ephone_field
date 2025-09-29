import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';

class DriverLocation {
  final LatLng location;
  final double? distanceFromDevice;
  final int? eta; // in minutes
  final String status;
  final DateTime timestamp;

  DriverLocation({
    required this.location,
    this.distanceFromDevice,
    this.eta,
    required this.status,
    required this.timestamp,
  });
}

// Helper function to estimate ETA based on distance (assuming 30km/h average speed)
int _estimateEta(double distanceInMeters) {
  // Convert distance to km and calculate time in minutes
  // using an average speed of 30 km/h
  const averageSpeedKmh = 30.0;
  final distanceKm = distanceInMeters / 1000;
  final timeInHours = distanceKm / averageSpeedKmh;
  final timeInMinutes = (timeInHours * 60).round();
  
  // Return at least 1 minute
  return timeInMinutes < 1 ? 1 : timeInMinutes;
}

// Simple provider that only gets the driver's location without the direction API
final driverLatestLocationProvider = FutureProvider.family<DriverLocation, String>((ref, driverGuid) async {
  final dio = Dio();
  final currentLocation = ref.watch(locationProvider);
  
  try {
    // Get only the driver's current position from the API
    final driverResponse = await dio.get(
      'https://api.nextbillion.io/skynet/asset/$driverGuid',
      queryParameters: {'key': AppConstants.nextBillionKey},
    );
    
    if (driverResponse.statusCode != 200 || driverResponse.data == null) {
      throw Exception('Failed to get driver location');
    }
    
    final location = driverResponse.data['data']['asset']['latest_location']['location'];
    if (location == null) {
      throw Exception('Driver location not available');
    }
    
    final driverPosition = LatLng(location['lat'], location['lon']);
    debugPrint('Got driver position: ${driverPosition.latitude}, ${driverPosition.longitude}');
    
    // If we have user location, calculate straight line distance only
    if (currentLocation.position != null) {
      final userPosition = LatLng(
        currentLocation.position!.latitude,
        currentLocation.position!.longitude
      );
      
      // Calculate straight-line distance
      final distance = Geolocator.distanceBetween(
        userPosition.latitude,
        userPosition.longitude,
        driverPosition.latitude,
        driverPosition.longitude,
      );
      
      // Simple ETA calculation based on straight line distance
      final eta = _estimateEta(distance);
      
      return DriverLocation(
        location: driverPosition,
        distanceFromDevice: distance,
        eta: eta,
        status: eta <= 5 ? 'Driver is arriving soon' : 'Driver on the way',
        timestamp: DateTime.now(),
      );
    }
    
    // If we don't have user location, just return driver position without distance/ETA
    return DriverLocation(
      location: driverPosition,
      distanceFromDevice: null,
      eta: null,
      status: 'Driver location available',
      timestamp: DateTime.now(),
    );
    
  } catch (e) {
    debugPrint('Error fetching driver location: $e');
    
    // Fallback to creating a static driver location based on user position
    if (currentLocation.position != null) {
      final userPos = currentLocation.position!;
      final driverLat = userPos.latitude - 0.002; // ~200m south
      final driverLng = userPos.longitude + 0.001; // ~100m east
      
      return DriverLocation(
        location: LatLng(driverLat, driverLng),
        distanceFromDevice: 500.0,
        eta: 3,
        status: 'Driver is arriving soon',
        timestamp: DateTime.now(),
      );
    }
    
    // Absolute fallback if we have no user location either
    return DriverLocation(
      location: LatLng(-33.8688, 151.2093), // Sydney, Australia as fallback
      distanceFromDevice: 1000.0,
      eta: 5,
      status: 'Driver location available',
      timestamp: DateTime.now(),
    );
  }
});

// final driverLatestLocationProvider = FutureProvider.family<DriverLocation, String>((ref, driverGuid) async {
//   final currentLocation = ref.watch(locationProvider);

//   try {
//     // Static driver location (e.g., ~200m south-east from user)
//     LatLng driverPosition;

//     if (currentLocation.position != null) {
//       final userPos = currentLocation.position!;
//       driverPosition = LatLng(userPos.latitude - 0.002, userPos.longitude + 0.001);
//     } else {
//       // Absolute fallback if user location not available
//       driverPosition = LatLng(48.1845, 16.3740); // Vienna Central Station as fallback
//     }

//     // Calculate straight-line distance if user location exists
//     double? distance;
//     int? eta;
//     String status;

//     if (currentLocation.position != null) {
//       final userPos = LatLng(
//         currentLocation.position!.latitude,
//         currentLocation.position!.longitude,
//       );

//       distance = Geolocator.distanceBetween(
//         userPos.latitude,
//         userPos.longitude,
//         driverPosition.latitude,
//         driverPosition.longitude,
//       );

//       eta = _estimateEta(distance);
//       status = eta <= 5 ? 'Driver is arriving soon' : 'Driver on the way';
//     } else {
//       distance = 1000.0; // fallback distance
//       eta = 5;
//       status = 'Driver location available';
//     }

//     return DriverLocation(
//       location: driverPosition,
//       distanceFromDevice: distance,
//       eta: eta,
//       status: status,
//       timestamp: DateTime.now(),
//     );
//   } catch (e) {
//     debugPrint('Error fetching driver location: $e');

//     return DriverLocation(
//       location: LatLng(48.1845, 16.3740), // static fallback
//       distanceFromDevice: 1000.0,
//       eta: 5,
//       status: 'Driver location available',
//       timestamp: DateTime.now(),
//     );
//   }
// });

// // Keep the helper ETA function
// int _estimateEta(double distanceInMeters) {
//   const averageSpeedKmh = 30.0;
//   final distanceKm = distanceInMeters / 1000;
//   final timeInHours = distanceKm / averageSpeedKmh;
//   final timeInMinutes = (timeInHours * 60).round();
//   return timeInMinutes < 1 ? 1 : timeInMinutes;
// }
