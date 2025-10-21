// current_location_provider.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:quicoo_driver_app/core/constants/app_constants.dart';

/// --------------------
/// LOCATION STATE MODEL
/// --------------------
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

/// --------------------
/// REVERSE GEOCODE PROVIDER
/// --------------------
final addressFromLatLngProvider = FutureProvider.family<String, LatLng>((ref, position) async {
  try {
    final url =
        'https://api.nextbillion.io/revgeocode?at=${position.latitude},${position.longitude}&key=${AppConstants.nextBillionKey}';
    debugPrint("🌍 Fetching reverse geocode: $url");

    final response = await http.get(Uri.parse(url));
    debugPrint("📨 Reverse geocode response: ${response.statusCode}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      debugPrint("📦 Reverse geocode data: $data");

      final items = data['items'];
      if (items != null && items.isNotEmpty) {
        final place = items[0];
        final address = place['address'] as Map<String, dynamic>?;
        final distance = place['distance']?.toString() ?? "0";

        if (address != null) {
          final locationName = [
            if (address['houseNumber'] != null) address['houseNumber'],
            if (address['street'] != null) address['street'],
            if (address['neighborhood'] != null) address['neighborhood'],
          ].where((part) => part != null && part.toString().isNotEmpty).join(', ');

          final subtext = [
            if (address['county'] != null) address['county'],
            if (address['state'] != null) address['state'],
            if (address['postalCode'] != null) address['postalCode'],
          ].where((part) => part != null && part.toString().isNotEmpty).join(', ');
          print("===subtext===$subtext");
          print("===locationName===$locationName");

          debugPrint("✅ Parsed address: $locationName | $subtext | $distance");
          print("✅ Parsed address: $locationName | $subtext | $distance");
          return "$locationName|$subtext|${position.latitude},${position.longitude}|$distance";
        }
      }
    }
  } catch (e) {
    debugPrint("💥 Reverse geocode error: $e");
  }

  return "Unknown|Unknown|${position.latitude},${position.longitude}|0";
});

/// --------------------
/// LOCATION PROVIDER
/// --------------------
final locationProvider =
    StreamNotifierProvider<LocationNotifier, LocationState>(LocationNotifier.new);

class LocationNotifier extends StreamNotifier<LocationState> {
  StreamSubscription<Position>? _positionStream;
  Timer? _debounceTimer;

  @override
  Stream<LocationState> build() async* {
    ref.onDispose(() {
      _positionStream?.cancel();
      _debounceTimer?.cancel();
    });

    // Initial state
    yield const LocationState(
      permissionGranted: false,
      position: null,
      locationName: null,
      locationAddress: null,
      locationDistance: null,
    );

    // Check permission
    final granted = await ensurePermission();
    if (!granted) {
      yield const LocationState(permissionGranted: false);
      return;
    }

    // Permission OK
    yield const LocationState(permissionGranted: true);

    // Get initial position
    final currentPos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    final initialAddress = await _reverseAndParse(currentPos);

    yield LocationState(
      permissionGranted: true,
      position: currentPos,
      locationName: initialAddress.$1,
      locationAddress: initialAddress.$2,
      locationDistance: initialAddress.$3,
    );

    // Start streaming updates
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Reduce frequency
      ),
    ).listen((pos) {
      // Debounce reverse geocoding (avoid API spam)
      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(seconds: 2), () async {
        debugPrint("📍 New position: ${pos.latitude}, ${pos.longitude}");
        final result = await _reverseAndParse(pos);

        update((prev) => prev.copyWith(
              permissionGranted: true,
              position: pos,
              locationName: result.$1,
              locationAddress: result.$2,
              locationDistance: result.$3,
            ));

        debugPrint("✅ Updated state: ${result.$1} | ${result.$2}");
      });
    });
  }

  /// Helper: Reverse geocode + parse result into tuple
  Future<(String?, String?, String?)> _reverseAndParse(Position pos) async {
    try {
      final response = await ref.read(
        addressFromLatLngProvider(LatLng(pos.latitude, pos.longitude)).future,
      );

      final parts = response.split('|');
      final name = parts.isNotEmpty ? parts[0] : null;
      final address = parts.length > 1 ? parts[1] : null;
      final distance = parts.length > 3 ? parts[3] : '0';
      return (name, address, distance);
    } catch (e) {
      debugPrint("💥 Reverse parse error: $e");
      return (null, null, '0');
    }
  }

  /// Manual one-time update
  Future<void> updateCurrentLocation() async {
    final granted = await ensurePermission();
    if (!granted) return;

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final result = await _reverseAndParse(pos);

      update((prev) => prev.copyWith(
            position: pos,
            locationName: result.$1,
            locationAddress: result.$2,
            locationDistance: result.$3,
          ));
    } catch (e) {
      debugPrint("💥 Manual update error: $e");
      final lastPos = await Geolocator.getLastKnownPosition();
      if (lastPos != null) {
        update((prev) => prev.copyWith(position: lastPos));
      }
    }
  }

  /// Check & request permission
  Future<bool> ensurePermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint("⚠️ Location service disabled");
      await Geolocator.openLocationSettings();
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint("❌ Permission denied");
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint("🚫 Permission denied forever");
      await Geolocator.openAppSettings();
      return false;
    }

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }
}
