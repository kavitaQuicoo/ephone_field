import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/service/remote_data/next_billion_api.dart';

class NbMapWidget extends ConsumerStatefulWidget {
  final String apiKey;
  final double? initialZoom;
  final bool fitToRoute;
  final double height;

  const NbMapWidget({
    super.key,
    required this.apiKey,
    this.initialZoom = 13,
    this.fitToRoute = true,
    this.height = 300,
  });

  @override
  ConsumerState<NbMapWidget> createState() => _NbMapWidgetState();
}

class _NbMapWidgetState extends ConsumerState<NbMapWidget> {
  late final MapController _mapController = MapController();
  List<LatLng> _routeCoords = [];
  bool _mapReady = false;
  LatLng? _currentLocation;
  late INextBillionApi nextBillionApi;

  StreamSubscription<Position>? _locationSub;
  int _currentWaypointIndex = 0;

  @override
  void initState() {
    super.initState();
    nextBillionApi = NextBillionApi();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeMap());
    _listenToLocationUpdates(); // 🔥 Listen to movement
  }

  Future<void> _initializeMap() async {
    try {
      final locationData = await ref.read(locationProvider).value;
      if (!mounted) return;

      setState(() {
        _currentLocation = locationData != null
            ? LatLng(locationData.position!.latitude,
                locationData.position!.longitude)
            : const LatLng(37.7749, -122.4194);
        _mapReady = true;
      });

      _updateRoute();
    } catch (e) {
      developer.log('Error initializing map: $e');
      if (!mounted) return;
      setState(() {
        _currentLocation = const LatLng(37.7749, -122.4194);
        _mapReady = true;
      });
    }
  }

  void _listenToLocationUpdates() {
    _locationSub = Geolocator.getPositionStream(
      locationSettings:
          const LocationSettings(accuracy: LocationAccuracy.high),
    ).listen((pos) {
      if (!mounted) return;
      final current = LatLng(pos.latitude, pos.longitude);
      _checkProximityAndUpdate(current);
    });
  }

  void _checkProximityAndUpdate(LatLng current) async {
    final selectedLocations = ref.read(selectedLocationsProvider);
    final allCoords = selectedLocations.allCoordinates;

    if (allCoords.isEmpty || _currentWaypointIndex >= allCoords.length - 1) {
      return;
    }

    final nextTarget = allCoords[_currentWaypointIndex + 1];
    final distance = Distance().as(
      LengthUnit.Meter,
      current,
      LatLng(nextTarget.lat, nextTarget.lng),
    );

    // When driver is near next waypoint
    if (distance < 30) {
      _currentWaypointIndex++;
      developer.log(
          '🎯 Waypoint $_currentWaypointIndex reached, updating remaining route...');

      if (_currentWaypointIndex < allCoords.length - 1) {
        final origin = "${current.latitude},${current.longitude}";
        final destination = "${allCoords.last.lat},${allCoords.last.lng}";

        final remaining = allCoords
            .sublist(_currentWaypointIndex, allCoords.length - 1)
            .map((c) => "${c.lat},${c.lng}")
            .toList();

        await _fetchDynamicRoute(origin, destination, remaining);
      } else {
        developer.log("✅ Final destination reached!");
        setState(() => _routeCoords.clear());
      }
    }
  }

  void _updateRoute() async {
    final selectedLocations = ref.read(selectedLocationsProvider);
    final points = selectedLocations.allCoordinates
        .map((c) => LatLng(c.lat, c.lng))
        .toList();

    if (points.length > 1) {
      await _fetchFullRoute(points);
    } else {
      setState(() => _routeCoords = []);
    }

    if (widget.fitToRoute && points.isNotEmpty) {
      _fitMapToPoints(points);
    }
  }
  List<LatLng> decodePolyline6(String encoded) {
  List<LatLng> poly = [];
  int index = 0, len = encoded.length;
  int lat = 0, lng = 0;

  while (index < len) {
    int result = 0, shift = 0, b;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1F) << shift;
      shift += 5;
    } while (b >= 0x20);
    int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
    lat += dlat;

    result = 0;
    shift = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1F) << shift;
      shift += 5;
    } while (b >= 0x20);
    int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
    lng += dlng;

    poly.add(LatLng(lat / 1e6, lng / 1e6));
  }

  return poly;
}


Future<void> _fetchFullRoute(List<LatLng> points) async {
  final selectedLocations = ref.read(selectedLocationsProvider);
  final allCoords = selectedLocations.allCoordinates;

  if (allCoords.length < 2) return;

  final origin = "${allCoords.first.lat},${allCoords.first.lng}";
  final destination = "${allCoords.last.lat},${allCoords.last.lng}";

  String waypoints = '';
  if (allCoords.length > 2) {
    final intermediatePoints = allCoords.sublist(1, allCoords.length - 1);
    waypoints = intermediatePoints.map((c) => "${c.lat},${c.lng}").join('|');
  }

  try {
    final response = await nextBillionApi.fetchNavigationRoutes(
      origin: origin,
      destination: destination,
      waypoints: waypoints.isEmpty ? [] : waypoints.split('|'),
      mode: "car",
    );

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      final routes = response.data!.routes ?? [];

      final decodedPoints = <LatLng>[];
      for (final route in routes) {
        if (route.geometry != null && route.geometry!.isNotEmpty) {
          decodedPoints.addAll(decodePolyline6(route.geometry!));
        }
      }

      setState(() {
        _routeCoords = decodedPoints;
      });
    }
  } catch (e, st) {
    developer.log('Error fetching full route: $e\n$st');
    setState(() => _routeCoords = []);
  }
}


Future<void> _fetchDynamicRoute(
  String origin,
  String destination,
  List<String> remainingWaypoints,
) async {
  try {
    final response = await nextBillionApi.fetchNavigationRoutes(
      origin: origin,
      destination: destination,
      waypoints: remainingWaypoints,
      mode: "car",
    );

    if (!mounted) return;

    if (response.isSuccess && response.data != null) {
      final routes = response.data!.routes ?? [];

      // Decode all route geometry strings
      final decodedPoints = <LatLng>[];
      for (final route in routes) {
        if (route.geometry != null && route.geometry!.isNotEmpty) {
          decodedPoints.addAll(decodePolyline6(route.geometry!));
        }
      }

      setState(() {
        _routeCoords = decodedPoints;
      });

      _fitMapToPoints(_routeCoords);
    }
  } catch (e, st) {
    developer.log("Error fetching dynamic route: $e\n$st");
  }
}


  void _fitMapToPoints(List<LatLng> points) {
    if (points.isEmpty) return;
    try {
      final bounds = LatLngBounds.fromPoints(points);
      _mapController.fitCamera(
        CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(60)),
      );
    } catch (e) {
      developer.log('Error fitting map: $e');
    }
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: _mapReady ? _buildMap() : _buildLoading(),
    );
  }

  Widget _buildLoading() {
    return Container(
      color: Colors.grey[200],
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildMap() {
    final displayLocation =
        _currentLocation ?? const LatLng(37.7749, -122.4194);
    final selectedLocations = ref.watch(selectedLocationsProvider);
    final points = selectedLocations.allCoordinates
        .map((c) => LatLng(c.lat, c.lng))
        .toList();

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: displayLocation,
        initialZoom: widget.initialZoom ?? 13,
      ),
      children: [
        TileLayer(
          urlTemplate:
              'https://api.nextbillion.io/maps/light/256/{z}/{x}/{y}@2x.png?key=${widget.apiKey}',
          tileProvider: NetworkTileProvider(),
        ),

        // Draw polyline route
        if (_routeCoords.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: _routeCoords,
                color: Colors.black,
                strokeWidth: 6,
              ),
            ],
          ),

        // Pickup, waypoint, destination markers
        MarkerLayer(
          markers: [
            for (int i = 0; i < points.length; i++)
              Marker(
                point: points[i],
                width: 20,
                height: 20,
                child: Container(
                  decoration: BoxDecoration(
                    color: i == 0
                        ? Colors.black
                        : (i == points.length - 1
                            ? Colors.red
                            : Colors.orange),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Tween for LatLng interpolation (optional for driver animation)
class LatLngTween extends Tween<LatLng> {
  LatLngTween({LatLng? begin, LatLng? end}) : super(begin: begin, end: end);

  @override
  LatLng lerp(double t) => LatLng(
        begin!.latitude + (end!.latitude - begin!.latitude) * t,
        begin!.longitude + (end!.longitude - begin!.longitude) * t,
      );
}
