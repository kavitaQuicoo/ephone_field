import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';

class PlaceSuggestion {
  final String name;
  final String address;
  final String? distance; // Added distance in meter
  final double? latitude;
  final double? longitude;
  final String? placeId;
  final Map<String, dynamic>? highlights;

  PlaceSuggestion({
    required this.name,
    required this.address,
    required this.distance,
    this.latitude,
    this.longitude,
    this.placeId,
    this.highlights,
  });
}

final currentLocationProvider = StateProvider<Position?>((ref) => null);

// final placeSuggestionProvider = FutureProvider.family<List<PlaceSuggestion>, String>((ref, query) async {
//   if (query.length < 3) return [];

//   // Static data fallback if API is not working
//   // Remove/comment this block if API works
//   if (true) {
//     // Example static locations
//     final staticLocations = [
//       PlaceSuggestion(
//         name: "Central Park",
//         address: "Central Park, Melbourne, Victoria, Australia",
//         distance: '1200',
//         latitude: -37.8136,
//         longitude: 144.9631,
//         placeId: "static-1",
//         highlights: null,
//       ),
//       PlaceSuggestion(
//         name: "Federation Square",
//         address: "Federation Square, Melbourne, Victoria, Australia",
//         distance: "2500",
//         latitude: -37.8175,
//         longitude: 144.9671,
//         placeId: "static-2",
//         highlights: null,
//       ),
//       PlaceSuggestion(
//         name: "Flinders Street Station",
//         address: "Flinders St, Melbourne, Victoria, Australia",
//         distance: "2800",
//         latitude: -37.8183,
//         longitude: 144.9671,
//         placeId: "static-3",
//         highlights: null,
//       ),
//     ];
//     // Filter by query (case-insensitive)
//     return staticLocations
//         .where((loc) => loc.name.toLowerCase().contains(query.toLowerCase()))
//         .toList();
//   }


// });




final placeSuggestionProvider = FutureProvider.family<List<PlaceSuggestion>, String>((ref, query) async {
  if (query.length < 3) return [];

  try {
    // Use location from locationProvider
    final locationState = ref.watch(locationProvider);
    final lat = locationState.position?.latitude ?? 23.3039241;
    final lng = locationState.position?.longitude ?? 77.3925148;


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
            placeId: item['id'] as String?,
            highlights: null,
          );
        }).toList();
      }
    }
  } catch (e) {
  }

  return []; // Return empty list on any error
});
         