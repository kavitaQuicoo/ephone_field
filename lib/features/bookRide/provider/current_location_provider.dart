import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:quicoo_driver_app/core/constants/app_constants.dart';

/// ------------------ STATE ------------------
class LocationState {
  final bool permissionGranted;
  final Position? position;
  final String? locationName;
  final String? locationAddress;

  const LocationState({
    required this.permissionGranted,
    this.position,
    this.locationName,
    this.locationAddress,
  });

  LocationState copyWith({
    bool? permissionGranted,
    Position? position,
    String? locationName,
    String? locationAddress,
  }) {
    return LocationState(
      permissionGranted: permissionGranted ?? this.permissionGranted,
      position: position ?? this.position,
      locationName: locationName ?? this.locationName,
      locationAddress: locationAddress ?? this.locationAddress,
    );
  }
}

/// ------------------ PROVIDERS ------------------
final locationProvider = NotifierProvider<LocationNotifier, LocationState>(
  LocationNotifier.new,
);

final addressFromLatLngProvider = FutureProvider.family<String, LatLng>((
  ref,
  position,
) async {
  try {
    final url =
        'https://api.nextbillion.io/revgeocode?at=${position.latitude},${position.longitude}&key=${AppConstants.nextBillionKey}';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['items'] != null && data['items'].isNotEmpty) {
        final place = data['items'][0];
        final address = place['address'] as Map<String, dynamic>?;

        if (address != null) {
          final locationName = [address['street'], address['neighborhood']]
              .where((part) => part != null && part.toString().isNotEmpty)
              .join(', ');

          final fullAddress =
              [
                    address['street'],
                    address['neighborhood'],
                    address['city'],
                    address['postalCode'],
                    address['state'],
                  ]
                  .where((part) => part != null && part.toString().isNotEmpty)
                  .join(', ');

          return "$locationName|$fullAddress|${position.latitude},${position.longitude}";
        }
      }
    }
  } catch (e) {
  }
  return "Unknown|Unknown|${position.latitude},${position.longitude}";
});

/// ------------------ NOTIFIER ------------------
class LocationNotifier extends Notifier<LocationState> {
  @override
  LocationState build() {
    return const LocationState(
      permissionGranted: false,
      position: null,
      locationName: null,
      locationAddress: null,
    );
  }

  /// ✅ Request & check permission
  Future<void> requestPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      state = state.copyWith(permissionGranted: false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        state = state.copyWith(permissionGranted: false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      state = state.copyWith(permissionGranted: false);
      return;
    }

    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      state = state.copyWith(permissionGranted: true);
    }
  }

  /// ✅ Get current location and reverse geocode (Australia only)
  Future<void> getCurrentLocation() async {
    await requestPermission();

    if (!state.permissionGranted) return;

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      debugPrint("Latitude Raw: ${pos.latitude}");
      debugPrint("Longitude Raw: ${pos.longitude}");

      // ✅ Always set latitude negative for Australia
      double safeLat = pos.latitude.abs() * -1;
      double safeLng = pos.longitude;

      debugPrint("📍 Safe Pos (AU): $safeLat, $safeLng");

      // ✅ Reverse geocode
      final locationString = await ref.read(
        addressFromLatLngProvider(LatLng(safeLat, safeLng)).future,
      );

      final parts = locationString.split('|');
      final locationName = parts.isNotEmpty ? parts[0] : null;
      final locationAddress = parts.length > 1 ? parts[1] : null;

      // ✅ Save corrected position with all required fields
      state = state.copyWith(
        position: Position(
          latitude: safeLat,
          longitude: safeLng,
          timestamp: pos.timestamp,
          accuracy: pos.accuracy,
          altitude: pos.altitude,
          altitudeAccuracy: pos.altitudeAccuracy,
          heading: pos.heading,
          headingAccuracy: pos.headingAccuracy,
          speed: pos.speed,
          speedAccuracy: pos.speedAccuracy,
          floor: pos.floor,
          isMocked: pos.isMocked,
        ),
        locationName: locationName,
        locationAddress: locationAddress,
      );
    } catch (e) {

      // fallback last known position
      final lastPos = await Geolocator.getLastKnownPosition();
      if (lastPos != null) {
        state = state.copyWith(position: lastPos);
      }
    }
  }

  double get latitude => state.position?.latitude ?? 23.3039241;
  double get longitude => state.position?.longitude ?? 77.3925148;
}

/// ------------------ UI SCREEN ------------------
class LocationScreen extends ConsumerWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(locationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Location Example")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                ref.read(locationProvider.notifier).getCurrentLocation();
              },
              child: const Text("📍 Get Current Location"),
            ),
            const SizedBox(height: 20),
            if (!location.permissionGranted)
              const Text("❌ Location permission not granted"),
            if (location.position != null) ...[
              Text("Latitude: ${location.position!.latitude}"),
              Text("Longitude: ${location.position!.longitude}"),
              if (location.locationName != null)
                Text("Place: ${location.locationName}"),
              if (location.locationAddress != null)
                Text("Address: ${location.locationAddress}"),
            ],
          ],
        ),
      ),
    );
  }
}
