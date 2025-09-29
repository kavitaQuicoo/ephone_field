import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart' as latNew;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/current_location_container.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/driver_position_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_manager_provider.dart'
    show rideStatusManagerProvider;
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:url_launcher/url_launcher.dart'; // Add URL launcher for external navigation

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latNew;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/driver_position_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_manager_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';

class RideReceivedScreen extends ConsumerStatefulWidget {
  static const String routeName = "RideReceivedScreen";
  const RideReceivedScreen({super.key});

  @override
  ConsumerState<RideReceivedScreen> createState() => _RideReceivedScreenState();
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

class _RideReceivedScreenState extends ConsumerState<RideReceivedScreen> {
  late final MapController _mapController;
  final _dio = Dio();
  Polyline? _routePolyline;
  bool _routeLoaded = false;
  double? distanceKm;
  int? etaMinutes;
  latNew.LatLng? _lastOrigin;
  latNew.LatLng? _lastDestination;
  bool _initialCameraSet = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(locationProvider.notifier).getCurrentLocation();
      ref
          .read(rideStatusManagerProvider.notifier)
          .startRideStatusPolling("--000888");
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  Stream<RideData> rideStream() async* {
    while (true) {
      final rideStatusData = ref.read(rideStatusProvider)?.data;
      final currentLocation = ref.read(locationProvider);
      final dest = ref.read(selectedLocationsProvider).destination;

      if (rideStatusData != null &&
          currentLocation.position != null &&
          dest != null) {
        final driverGuid = rideStatusData.driver?.userGuid ?? "";

        latNew.LatLng driverLatLng = latNew.LatLng(
          currentLocation.position!.latitude,
          currentLocation.position!.longitude,
        );

        if (driverGuid.isNotEmpty) {
          final driverLocAsync = ref.read(
            driverLatestLocationProvider(driverGuid),
          );
          driverLocAsync.maybeWhen(
            data: (loc) => driverLatLng = loc.location,
            orElse: () {},
          );
        }

        yield RideData(
          driverLocation: driverLatLng,
          userLocation: latNew.LatLng(
            currentLocation.position!.latitude,
            currentLocation.position!.longitude,
          ),
          destination: latNew.LatLng(dest.latitude!, dest.longitude!),
          rideStatus: rideStatusData.status!,
        );
      }

      await Future.delayed(const Duration(seconds: 3));
    }
  }

  // Helper method to fetch route and polyline
  Future<void> _fetchRoute(
    latNew.LatLng origin,
    latNew.LatLng destination,
  ) async {
    print("====_fetchRoute called");
    try {
      if (_lastOrigin != null &&
          _lastDestination != null &&
          _isCloseToPoint(origin, _lastOrigin!) &&
          _isCloseToPoint(destination, _lastDestination!))
        return;

      _lastOrigin = origin;
      _lastDestination = destination;

      if (!_isValidCoordinate(origin) || !_isValidCoordinate(destination))
        return;

      // Fallback distance/ETA
      final fallbackDistanceKm =
          Geolocator.distanceBetween(
            origin.latitude,
            origin.longitude,
            destination.latitude,
            destination.longitude,
          ) /
          1000;
      final fallbackEtaMinutes = (fallbackDistanceKm * 2).round();

      distanceKm = fallbackDistanceKm;

      etaMinutes = fallbackEtaMinutes;
      print(
        "url: https://api.nextbillion.io/directions/json?origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&mode=car&key=${AppConstants.nextBillionKey}",
      );

      final response = await _dio.get(
        "https://api.nextbillion.io/directions/json",
        queryParameters: {
          "origin": "${origin.latitude},${origin.longitude}",
          "destination": "${destination.latitude},${destination.longitude}",
          "mode": "car",
          "key": AppConstants.nextBillionKey,
        },
      );

      print(
        "url: https://api.nextbillion.io/directions/json?origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&mode=car&key=${AppConstants.nextBillionKey}",
      );
      print("====response ${response.data}");
      if (response.statusCode == 200 &&
          response.data['routes']?.isNotEmpty == true) {
        final route = response.data['routes'][0];
        distanceKm = (route['distance'] as num).toDouble() / 1000;
        etaMinutes = ((route['duration'] as num) / 60).round();

        if (route['geometry'] != null) {
          final points = _decodePolyline(route['geometry']);
          final validPoints = points.where(_isValidCoordinate).toList();
          if (validPoints.isNotEmpty) {
            setState(() {
              _routePolyline = Polyline(
                points: validPoints,
                strokeWidth: 5,
                color: Color(0xff212121),
              );
              _routeLoaded = true;
            });
            print("=====_routePolyline ${_routePolyline!.points.length}");

            if (!_initialCameraSet) {
              _fitMapToRoute(validPoints);
              _initialCameraSet = true;
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Route fetch error: $e");
    }
  }

  bool _isCloseToPoint(latNew.LatLng p1, latNew.LatLng p2) {
    const threshold = 0.0001;
    return (p1.latitude - p2.latitude).abs() < threshold &&
        (p1.longitude - p2.longitude).abs() < threshold;
  }

  bool _isValidCoordinate(latNew.LatLng? point) {
    if (point == null) return false;
    return point.latitude.isFinite &&
        point.longitude.isFinite &&
        point.latitude >= -90 &&
        point.latitude <= 90 &&
        point.longitude >= -180 &&
        point.longitude <= 180;
  }

  void _fitMapToRoute(List<latNew.LatLng> points) {
    if (points.length < 2) return;
    try {
      final screenSize = MediaQuery.of(context).size;
      final padding = max(
        40.0,
        min(screenSize.width, screenSize.height) * 0.15,
      );

      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: EdgeInsets.all(padding),
        ),
      );
    } catch (_) {
      if (points.isNotEmpty && _isValidCoordinate(points.first)) {
        _mapController.move(points.first, 14);
      }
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

        final decodedLat = lat / 1E5;
        final decodedLng = lng / 1E5;
        if (_isValidCoordinate(latNew.LatLng(decodedLat, decodedLng))) {
          poly.add(latNew.LatLng(decodedLat, decodedLng));
        }
      }
    } catch (e) {
      debugPrint("Polyline decode error: $e");
    }
    return poly;
  }

  double _safeCalculateBearing(latNew.LatLng from, latNew.LatLng to) {
    try {
      if (!_isValidCoordinate(from) || !_isValidCoordinate(to)) return 0;
      final dLon = (to.longitude - from.longitude) * pi / 180;
      final lat1 = from.latitude * pi / 180;
      final lat2 = to.latitude * pi / 180;
      final y = sin(dLon) * cos(lat2);
      final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);
      if (x.isNaN || y.isNaN || (x == 0 && y == 0)) return 0;
      final brng = atan2(y, x);
      return (brng * 180 / pi + 360) % 360 * pi / 180;
    } catch (_) {
      return 0;
    }
  }

  void _launchMapsNavigation(double lat, double lng) async {
    final url =
        'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildMapControlButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: Colors.black87),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<RideData>(
      stream: rideStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final rideData = snapshot.data!;
        final origin =
            (rideData.rideStatus == "Assigned" ||
                rideData.rideStatus == "Arrived")
            ? rideData.driverLocation
            : rideData.userLocation;
        final destination =
            (rideData.rideStatus == "Assigned" ||
                rideData.rideStatus == "Arrived")
            ? rideData.userLocation
            : rideData.destination;

        if (!_routeLoaded) _fetchRoute(origin, destination);

        return Scaffold(
          body: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: rideData.userLocation,
                  initialZoom: 15,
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
                      // Driver location marker (green icon, black background)
                      Marker(
                        point: rideData.driverLocation,
                        alignment: Alignment.center,
                        child: _dropMarker(),
                      ),

                      // Pickup location (red icon, black background)
                      Marker(
                        point: rideData.userLocation,
                        alignment: Alignment.center,
                        child: _customMarker(),
                      ),

                      // Stops locations (orange background, white border, numbered)
                      // Stops markers
                      ...List.generate(
                        ref.watch(selectedLocationsProvider).stops.length,
                        (index) {
                          final stop = ref
                              .watch(selectedLocationsProvider)
                              .stops[index];
                          return Marker(
                            point: latNew.LatLng(
                              stop.latitude!,
                              stop.longitude!,
                            ),
                            alignment: Alignment.center,
                            child: _stopMarker(number: index + 1),
                          );
                        },
                      ),

                      // Destination location (green icon, white background)
                      Marker(
                        point: rideData.destination,
                        alignment: Alignment.center,
                        child: _dropMarker(),
                      ),
                    ],
                  ),
                ],
              ),
              // Back button
              Positioned(
                top: MediaQuery.of(context).padding.top + 10,
                left: 16,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back, color: Colors.black),
                  ),
                ),
              ),
              // Map controls
              Positioned(
                bottom: 150,
                right: 16,
                child: Column(
                  children: [
                    _buildMapControlButton(
                      icon: Icons.add,
                      onTap: () => _mapController.move(
                        _mapController.camera.center,
                        _mapController.camera.zoom + 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildMapControlButton(
                      icon: Icons.remove,
                      onTap: () => _mapController.move(
                        _mapController.camera.center,
                        _mapController.camera.zoom - 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildMapControlButton(
                      icon: Icons.my_location,
                      onTap: () =>
                          _mapController.move(rideData.userLocation, 15),
                    ),
                    const SizedBox(height: 8),
                    _buildMapControlButton(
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
              // Distance/ETA overlay
              Positioned(
                top: MediaQuery.of(context).padding.top + 20,
                left: 20,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        rideData.rideStatus == "Ongoing"
                            ? Icons.navigation
                            : Icons.access_time,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          distanceKm != null && etaMinutes != null
                              ? "${distanceKm!.toStringAsFixed(1)} km • ETA: $etaMinutes min"
                              : "Calculating route...",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Navigate button
              if (rideData.rideStatus == "Ongoing")
                Positioned(
                  bottom: 100,
                  left: 20,
                  right: 20,
                  child: ElevatedButton.icon(
                    onPressed: () => _launchMapsNavigation(
                      rideData.destination.latitude,
                      rideData.destination.longitude,
                    ),
                    icon: const Icon(Icons.directions),
                    label: const Text("Navigate to Destination"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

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

Widget _customMarker() {
  return Container(
    width: 5,
    height: 5,
    decoration: BoxDecoration(
      color: Colors.red,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.black, width: 2),
    ),
  );
}

Widget _dropMarker() {
  return Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      color: Colors.green,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2),
    ),
  );
}

Widget _stopMarker({required int number}) {
  return Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      color: Colors.orange,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2),
    ),
    alignment: Alignment.center,
    child: Text(
      "$number",
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
  );
}
