import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';

final currentLocationProvider = StateProvider<Position?>((ref) => null);

final placeSuggestionProvider =
    FutureProvider.family<List<PlaceSuggestion>, String>((ref, query) async {
      if (query.length < 3) return [];

      try {
        final selectedLocations = ref.watch(selectedLocationsProvider);
        double lat;
        double lng;

        if (selectedLocations.pickup != null &&
            selectedLocations.pickup!.latitude != null &&
            selectedLocations.pickup!.longitude != null &&
            query.toLowerCase().contains('destination')) {
          lat = selectedLocations.pickup!.latitude!;
          lng = selectedLocations.pickup!.longitude!;
        } else {
          final locationAsync = ref.watch(locationProvider);
          final locationState = locationAsync.value;
          lat = locationState?.position?.latitude ?? 23.3039241;
          lng = locationState?.position?.longitude ?? 77.3925148;
        }

        final dio = Dio();
        print(
          "url: https://api.nextbillion.io/autosuggest?key=${AppConstants.nextBillionKey}&at=$lat,$lng&q=$query&limit=5",
        );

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

              final houseNumber = address['houseNumber']?.toString() ?? '';
              final street = address['street']?.toString() ?? '';
              final neighborhood = address['neighborhood']?.toString() ?? '';
              final title2 = item['title']?.toString() ?? '';

              var labelStr = [
                houseNumber,
                street,
                neighborhood,
              ].where((s) => s.isNotEmpty).join(', ');

              if (title2.length < 25) {
                labelStr = "$title2, $labelStr".trim().replaceAll(
                  RegExp(r'^,\s*'),
                  '',
                );
              }

              final subtext = [
                address['county'],
                address['state'],
                address['postalCode'],
              ].where((s) => s != null && s.toString().isNotEmpty).join(', ');

              return PlaceSuggestion(
                name: labelStr,
                address: subtext,
                distance: item['distance']?.toString() ?? '',
                latitude: position['lat'] as double?,
                longitude: position['lng'] as double?,
              );
            }).toList();
          }
        }
      } catch (e) {
        print('Error fetching place suggestions: $e');
      }

      return [];
    });
