import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';

/// Provider for estimated time of arrival (ETA)
final etaProvider = FutureProvider.family<int, ({LatLng origin, LatLng destination})>((ref, params) async {
  return await calculateETA(params.origin, params.destination);
});

/// Calculate ETA between two points using the routing API
Future<int> calculateETA(LatLng origin, LatLng destination) async {
  final dio = Dio();
  int defaultEta = 10; // Default value in minutes
  
  try {
    final response = await dio.get(
      'https://api.nextbillion.io/directions/json',
      queryParameters: {
        'origin': '${origin.latitude},${origin.longitude}',
        'destination': '${destination.latitude},${destination.longitude}',
        'mode': 'car',
        'key': AppConstants.nextBillionKey,
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      if (data['routes']?.isNotEmpty == true) {
        final route = data['routes'][0];
        
        // Duration in seconds, convert to minutes
        if (route['duration'] != null) {
          final durationInSeconds = route['duration'] as num;
          return (durationInSeconds / 60).round();
        }
      }
    }
    
    return defaultEta;
  } catch (e) {
    debugPrint('Error calculating ETA: $e');
    return defaultEta;
  }
}
