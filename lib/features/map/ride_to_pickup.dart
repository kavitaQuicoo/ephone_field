import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latNew;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_provider.dart'
    show rideStatusProvider;
import 'package:url_launcher/url_launcher.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';

class RideToPickupScreen extends ConsumerStatefulWidget {
  static const String routeName = "RideToPickupScreen";
  const RideToPickupScreen({super.key});

  @override
  ConsumerState<RideToPickupScreen> createState() => _RideToPickupScreenState();
}

class _RideToPickupScreenState extends ConsumerState<RideToPickupScreen> {
  late final MapController _mapController;
  final Dio _dio = Dio();
  Polyline? _routePolyline;
  bool _routeLoaded = false;
  double? distanceKm;
  int? etaMinutes;
  latNew.LatLng? _lastOrigin;
  latNew.LatLng? _lastDestination;
  bool _initialCameraSet = false;

  // Define valid zoom range for map
  static const double _minZoom = 2.0;
  static const double _maxZoom = 18.0;
  static const double _defaultZoom = 15.0;
  // Default safe center if we encounter problems
  static final latNew.LatLng _defaultCenter = latNew.LatLng(0.0, 0.0);

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(locationProvider.notifier).getCurrentLocation();
    });
  }

  // Safe map move method that validates inputs
  void _safeMapMove(latNew.LatLng? point, double? zoom) {
    // Validate point
    final center = _isValidCoordinate(point)
        ? point!
        : _mapController.camera.center;

    // Validate and clamp zoom
    final validZoom = _validateZoom(zoom ?? _defaultZoom);

    try {
      _mapController.move(center, validZoom);
    } catch (e) {
      debugPrint("⚠️ Map move error: $e");
      // Last resort fallback to prevent crash
      try {
        _mapController.move(_defaultCenter, _minZoom);
      } catch (e) {
        // If all else fails, just log and continue
        debugPrint("❌ Critical map move error: $e");
      }
    }
  }

  // Validate and clamp zoom level to valid range
  double _validateZoom(double zoom) {
    if (zoom.isNaN || zoom.isInfinite) return _defaultZoom;
    return zoom.clamp(_minZoom, _maxZoom);
  }

  Stream<RideData> rideStream() async* {
    while (true) {
      final currentLocation = ref.read(locationProvider);
      final pickup = ref.read(selectedLocationsProvider).pickup;

      if (currentLocation.position != null && pickup != null) {
        latNew.LatLng driverLatLng = latNew.LatLng(
          currentLocation.position!.latitude,
          currentLocation.position!.longitude,
        );

        yield RideData(
          driverLocation: driverLatLng,
          userLocation: latNew.LatLng(pickup.latitude!, pickup.longitude!),
          destination: latNew.LatLng(pickup.latitude!, pickup.longitude!),
          rideStatus: "Assigned",
        );
      }
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  Future<void> _fetchRoute(
    latNew.LatLng origin,
    latNew.LatLng destination,
  ) async {
    debugPrint("== _fetchRoute called ==");

    // Validate input coordinates before proceeding
    if (!_isValidCoordinate(origin) || !_isValidCoordinate(destination)) {
      debugPrint("❌ Invalid coordinates for route fetch");
      return;
    }

    try {
      // Avoid repeated same requests
      if (_lastOrigin != null &&
          _lastDestination != null &&
          _isCloseToPoint(origin, _lastOrigin!) &&
          _isCloseToPoint(destination, _lastDestination!)) {
        return;
      }

      _lastOrigin = origin;
      _lastDestination = destination;

      // 🔹 Fallback distance & ETA (safe)
      double fallbackDistanceKm =
          Geolocator.distanceBetween(
            origin.latitude,
            origin.longitude,
            destination.latitude,
            destination.longitude,
          ) /
          1000;
      fallbackDistanceKm = fallbackDistanceKm.isFinite && fallbackDistanceKm > 0
          ? fallbackDistanceKm
          : 1.0;

      distanceKm = fallbackDistanceKm;
      etaMinutes = (fallbackDistanceKm * 2).round();

      final response = await _dio.get(
        "https://api.nextbillion.io/directions/json",
        queryParameters: {
          "origin": "${origin.latitude},${origin.longitude}",
          "destination": "${destination.latitude},${destination.longitude}",
          "mode": "car",
          "key": AppConstants.nextBillionKey,
        },
      );

      print("======response==${response.data}");

      if (response.statusCode == 200 &&
          response.data['routes']?.isNotEmpty == true) {
        final route = response.data['routes'][0];

        // ✅ Safe distance/ETA parse
        final apiDistance = (route['distance'] as num?)?.toDouble() ?? 0;
        final apiDuration = (route['duration'] as num?)?.toDouble() ?? 0;

        distanceKm = (apiDistance.isFinite && apiDistance > 0)
            ? apiDistance / 1000
            : fallbackDistanceKm;
        etaMinutes = (apiDuration.isFinite && apiDuration > 0)
            ? (apiDuration / 60).round()
            : (distanceKm! * 2).round();

        debugPrint(
          "✅ API route data - distance: ${distanceKm!.toStringAsFixed(2)} km, ETA: $etaMinutes min",
        );

        // Update provider
        Future.microtask(() {
          ref
              .read(rideInfoProvider.notifier)
              .updateRide("ongoing", distanceKm, etaMinutes);
        });

        // 🔹 Polyline decode & safety
        if (route['geometry'] != null) {
          final points = _decodePolyline(route['geometry']);
          final validPoints = points
              .where((p) => p.latitude.isFinite && p.longitude.isFinite)
              .toList();

          if (validPoints.isNotEmpty) {
            setState(() {
              _routePolyline = Polyline(
                points: validPoints,
                strokeWidth: 5,
                color: Colors.black87,
              );
              _routeLoaded = true;
            });

            if (!_initialCameraSet) {
              _fitMapToRoute(validPoints);
              _initialCameraSet = true;
            }
          } else {
            debugPrint(
              "⚠️ Route has no valid polyline points, centering pickup",
            );
            _safeMapMove(origin, _defaultZoom);
          }
        } else {
          debugPrint("⚠️ Route geometry missing, centering pickup");
          _safeMapMove(origin, _defaultZoom);
        }
      } else {
        debugPrint("⚠️ No routes found, fallback to pickup");
        _safeMapMove(origin, _defaultZoom);
      }
    } catch (e) {
      debugPrint("❌ Route fetch error: $e");
      _safeMapMove(origin, _defaultZoom);
    }
  }

  bool _isCloseToPoint(latNew.LatLng p1, latNew.LatLng p2) =>
      (p1.latitude - p2.latitude).abs() < 0.0001 &&
      (p1.longitude - p2.longitude).abs() < 0.0001;

  bool _isValidCoordinate(latNew.LatLng? point) =>
      point != null &&
      point.latitude.isFinite &&
      point.longitude.isFinite &&
      point.latitude >= -90 &&
      point.latitude <= 90 &&
      point.longitude >= -180 &&
      point.longitude <= 180;

  void _fitMapToRoute(List<latNew.LatLng> points) {
    if (points.isEmpty) {
      debugPrint("⚠️ Empty points list for route fitting");
      return;
    }

    // Filter out any invalid points to prevent crashes
    final validPoints = points.where(_isValidCoordinate).toList();

    if (validPoints.isEmpty) {
      debugPrint("⚠️ No valid points for route fitting");
      return;
    }

    if (validPoints.length < 2) {
      // If only one point, just center on it
      _safeMapMove(validPoints.first, _defaultZoom);
      return;
    }

    try {
      final screenSize = MediaQuery.of(context).size;
      final padding = max(
        40.0,
        min(screenSize.width, screenSize.height) * 0.15,
      );

      final bounds = LatLngBounds.fromPoints(validPoints);

      // Verify bounds are valid before fitting
      if (bounds.north.isFinite &&
          bounds.south.isFinite &&
          bounds.east.isFinite &&
          bounds.west.isFinite &&
          bounds.north > bounds.south) {
        _mapController.fitCamera(
          CameraFit.bounds(bounds: bounds, padding: EdgeInsets.all(padding)),
        );
      } else {
        debugPrint("⚠️ Invalid bounds for route fitting");
        _safeMapMove(validPoints.first, _defaultZoom);
      }
    } catch (e) {
      debugPrint("❌ Fit route error: $e");
      if (validPoints.isNotEmpty) _safeMapMove(validPoints.first, _defaultZoom);
    }
  }

  List<latNew.LatLng> _decodePolyline(String encoded) {
    List<latNew.LatLng> poly = [];
    int index = 0, lat = 0, lng = 0;
    try {
      while (index < encoded.length) {
        int b, shift = 0, result = 0;
        do {
          b = encoded.codeUnitAt(index++) - 63;
          result |= (b & 0x1f) << shift;
          shift += 5;
        } while (b >= 0x20);
        int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
        lat += dlat;

        shift = 0;
        result = 0;
        do {
          b = encoded.codeUnitAt(index++) - 63;
          result |= (b & 0x1f) << shift;
          shift += 5;
        } while (b >= 0x20);
        int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
        lng += dlng;

        poly.add(latNew.LatLng(lat / 1E5, lng / 1E5));
      }
    } catch (e) {
      debugPrint("Polyline decode error: $e");
    }
    return poly;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<RideData>(
      stream: rideStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        final rideData = snapshot.data!;

        // Validate coordinates before using them
        if (_isValidCoordinate(rideData.driverLocation) &&
            _isValidCoordinate(rideData.userLocation) &&
            !_routeLoaded) {
          _fetchRoute(rideData.driverLocation, rideData.userLocation);
        }

        return Scaffold(
          body: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _isValidCoordinate(rideData.userLocation)
                      ? rideData.userLocation
                      : _defaultCenter,
                  initialZoom: _defaultZoom,
                  minZoom: _minZoom,
                  maxZoom: _maxZoom,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://api.nextbillion.io/maps/light/256/{z}/{x}/{y}@2x.png?key=${AppConstants.nextBillionKey}',
                  ),
                  if (_routePolyline != null)
                    PolylineLayer(polylines: [_routePolyline!]),
                  MarkerLayer(
                    markers: [
                      if (_isValidCoordinate(rideData.driverLocation))
                        Marker(
                          point: rideData.driverLocation,
                          alignment: Alignment.center,
                          child: driverMarker(),
                        ),
                      if (_isValidCoordinate(rideData.userLocation))
                        Marker(
                          point: rideData.userLocation,
                          alignment: Alignment.center,
                          child: customMarker(),
                        ),
                    ],
                  ),
                ],
              ),

              // Map controls
              Positioned(
                bottom: 200,
                right: 16,
                child: Column(
                  children: [
                    buildMapControlButton(
                      icon: Icons.add,
                      onTap: () => _safeMapMove(
                        _mapController.camera.center,
                        _validateZoom(_mapController.camera.zoom + 1),
                      ),
                    ),
                    const SizedBox(height: 8),
                    buildMapControlButton(
                      icon: Icons.remove,
                      onTap: () => _safeMapMove(
                        _mapController.camera.center,
                        _validateZoom(_mapController.camera.zoom - 1),
                      ),
                    ),
                    const SizedBox(height: 8),
                    buildMapControlButton(
                      icon: Icons.my_location,
                      onTap: () =>
                          _safeMapMove(rideData.userLocation, _defaultZoom),
                    ),
                    const SizedBox(height: 8),
                    buildMapControlButton(
                      icon: Icons.route,
                      onTap: () {
                        if (_routePolyline != null &&
                            _routePolyline!.points.isNotEmpty)
                          _fitMapToRoute(_routePolyline!.points);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class RideData {
  final latNew.LatLng driverLocation;
  final latNew.LatLng userLocation;
  final latNew.LatLng destination;
  final String rideStatus;
  RideData({
    required this.driverLocation,
    required this.userLocation,
    required this.destination,
    required this.rideStatus,
  });
}

Widget buildMapControlButton({
  required IconData icon,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, size: 28, color: Color(0xffBFFA39)),
    ),
  );
}

// MARKERS
Widget customMarker() => Container(
  width: 8,
  height: 8,
  decoration: BoxDecoration(
    color: Colors.red,
    shape: BoxShape.circle,
    border: Border.all(color: Colors.black, width: 4),
  ),
);
Widget driverMarker() => Container(
  width: 40,
  height: 40,
  decoration: BoxDecoration(
    color: Colors.black,
    shape: BoxShape.circle,
    border: Border.all(color: Colors.white, width: 4),
  ),
  child: const Center(
    child: Icon(
      Icons.car_rental,
      color: Colors.green,
      size: 20, // 👈 size adjust karo yahan
    ),
  ),
);

Widget stopMarker({required int number}) => Container(
  width: 12,
  height: 12,
  decoration: BoxDecoration(
    color: Colors.orange,
    shape: BoxShape.circle,
    border: Border.all(color: Colors.white, width: 2),
  ),
  alignment: Alignment.center,
  child: Text(
    "$number",
    style: const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 10,
    ),
  ),
);

// No changes needed for these classes
class RideInfo {
  final String status;
  final double? distanceKm;
  final int? etaMinutes;

  RideInfo({required this.status, this.distanceKm, this.etaMinutes});
}

class RideInfoNotifier extends StateNotifier<RideInfo?> {
  RideInfoNotifier() : super(null);

  void updateRide(String status, double? distanceKm, int? etaMinutes) {
    state = RideInfo(
      status: status,
      distanceKm: distanceKm,
      etaMinutes: etaMinutes,
    );
  }

  void clear() {
    state = null;
  }
}

final rideInfoProvider = StateNotifierProvider<RideInfoNotifier, RideInfo?>(
  (ref) => RideInfoNotifier(),
);
