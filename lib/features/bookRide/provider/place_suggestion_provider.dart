import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';

final currentLocationProvider = StateProvider<Position?>((ref) => null);





final placeSuggestionProvider = FutureProvider.family<List<PlaceSuggestion>, String>((ref, query) async {
  if (query.length < 3) return [];

  try {
    // Use pickup location lat/lng if searching for destination, else use current location
    final selectedLocations = ref.watch(selectedLocationsProvider);
    double lat;
    double lng;

    // If searching for pickup, use current location
    // If searching for destination, use pickup's lat/lng if available
    if (selectedLocations.pickup != null &&
        selectedLocations.pickup!.latitude != null &&
        selectedLocations.pickup!.longitude != null &&
        query.toLowerCase().contains('destination')) {
      lat = selectedLocations.pickup!.latitude!;
      lng = selectedLocations.pickup!.longitude!;
    } else {
      final locationState = ref.watch(locationProvider);
      lat = locationState.position?.latitude ?? 23.3039241;
      lng = locationState.position?.longitude ?? 77.3925148;
    }

    final dio = Dio();
    final response = await dio.get(
      'https://api.nextbillion.io/autosuggest',
      queryParameters: {
        'key': AppConstants.nextBillionKey,
        'at': '$lat,$lng',
        'q': query,
        'limit': 5,
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final items = data['items'] as List?;

      if (items != null) {
        return items.map((item) {
          final address = item['address'] as Map<String, dynamic>;
          final position = item['position'] as Map<String, dynamic>;
          return PlaceSuggestion(
            name: item['title'] as String? ?? '',
            address: "${address['street'] ?? ''}, ${address['city'] ?? ''}, ${address['state'] ?? ''}, ${address['countryName'] ?? ''}"
                .split(', ')
                .where((s) => s.isNotEmpty)
                .join(', '),
            distance: item['distance']?.toString() ?? '',
            latitude: position['lat'] as double?,
            longitude: position['lng'] as double?,
          
          );
        }).toList();
      }
    }
  } catch (e) {
    // Print error for debugging but don't crash
    print('Error fetching place suggestions: $e');
  }

  return []; // Return empty list on any error
});
       