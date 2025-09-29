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
  final String? locationDistance;


  const LocationState({
    required this.permissionGranted,
    this.position,
    this.locationName,
    this.locationAddress,
    this.locationDistance,
  });

  LocationState copyWith({
    bool? permissionGranted,
    Position? position,
    String? locationName,
    String? locationAddress,
    String? locationDistance,
  }) {
    return LocationState(
      permissionGranted: permissionGranted ?? this.permissionGranted,
      position: position ?? this.position,
      locationName: locationName ?? this.locationName,
      locationAddress: locationAddress ?? this.locationAddress,
      locationDistance: locationDistance ?? this.locationDistance,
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

    print("===url: $url");

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['items'] != null && data['items'].isNotEmpty) {
        final place = data['items'][0];
        final address = place['address'] as Map<String, dynamic>?;
        final distance = place['distance']; // ✅ distance from API

        if (address != null) {
          // ✅ Short location name
          final locationName = [
            if (address['houseNumber'] != null) address['houseNumber'],
            if (address['street'] != null) address['street'],
            if (address['neighborhood'] != null) address['neighborhood'],
          ].where((part) => part != null && part.toString().isNotEmpty).join(', ');

          // ✅ Full formatted address
          final fullAddress = [
            if (address['houseNumber'] != null) address['houseNumber'],
            if (address['street'] != null) address['street'],
            if (address['neighborhood'] != null) address['neighborhood'],
            if (address['city'] != null) address['city'],
            if (address['postalCode'] != null) address['postalCode'],
            if (address['state'] != null) address['state'],
            if (address['countryName'] != null) address['countryName'],
          ].where((part) => part != null && part.toString().isNotEmpty).join(', ');

          return "$locationName|$fullAddress|${position.latitude},${position.longitude}|${distance ?? '0'}";
        }
      }
    }
  } catch (e) {
    print("Reverse geocode error: $e");
  }
  return "Unknown|Unknown|${position.latitude},${position.longitude}|0m";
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
      locationDistance: null,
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

  /// ✅ Get current location and reverse geocode
  Future<void> getCurrentLocation() async {
    await requestPermission();

    if (!state.permissionGranted) return;

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      debugPrint("Latitude Raw: ${pos.latitude}");
      debugPrint("Longitude Raw: ${pos.longitude}");

      // Use actual position data without forcing to Australia
      final locationString = await ref.read(
        addressFromLatLngProvider(LatLng(pos.latitude, pos.longitude)).future,
      );

      final parts = locationString.split('|');
      final locationName = parts.isNotEmpty ? parts[0] : null;
      final locationAddress = parts.length > 1 ? parts[1] : null;
      final locationDistance = parts.length > 4 ? parts[4] : '0';

      // Save position with all required fields
      state = state.copyWith(
        position: pos,
        locationName: locationName,
        locationAddress: locationAddress,
        locationDistance: locationDistance,
      );
    } catch (e) {
      // fallback last known position
      final lastPos = await Geolocator.getLastKnownPosition();
      if (lastPos != null) {
        state = state.copyWith(position: lastPos);
      }
    }
  }

  double get latitude => state.position?.latitude ?? 0.0;
  double get longitude => state.position?.longitude ?? 0.0;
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
            