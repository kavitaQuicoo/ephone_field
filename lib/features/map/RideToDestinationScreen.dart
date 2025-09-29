import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latNew;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_provider.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/map/ride_received_screen.dart';
import 'package:quicoo_driver_app/features/map/ride_to_pickup.dart' hide rideInfoProvider;

class RideToDestinationScreen extends ConsumerStatefulWidget {
  static const String routeName = "RideToDestinationScreen";
  const RideToDestinationScreen({super.key});

  @override
  ConsumerState<RideToDestinationScreen> createState() =>
      _RideToDestinationScreenState();
}

class _RideToDestinationScreenState
    extends ConsumerState<RideToDestinationScreen> {
  late final MapController _mapController;
  final Dio _dio = Dio();
  Polyline? _routePolyline;
  bool _routeLoaded = false;
  double? distanceKm;
  int? etaMinutes;
  latNew.LatLng? _lastOrigin;
  latNew.LatLng? _lastDestination;
  bool _initialCameraSet = false;
  
  // Stream controller for safe stream management
  final _rideDataController = StreamController<RideData>();
  bool _isDisposed = false;
  Timer? _rideDataTimer;
  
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
      if (!_isDisposed) {
        ref.read(locationProvider.notifier).getCurrentLocation();
        _startRideDataStream();
      }
    });
  }
  
  @override
  void dispose() {
    _isDisposed = true;
    _rideDataTimer?.cancel();
    _rideDataController.close();
    super.dispose();
  }
  
  // Safe map move method that validates inputs
  void _safeMapMove(latNew.LatLng? point, double? zoom) {
    if (_isDisposed) return;
    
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

  void _startRideDataStream() {
    _rideDataTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_isDisposed) {
        timer.cancel();
        return;
      }
      
      try {
        final currentLocation = ref.read(locationProvider);
        final destination = ref.read(selectedLocationsProvider).destination;

        if (currentLocation.position != null && destination != null) {
          latNew.LatLng driverLatLng = latNew.LatLng(
            currentLocation.position!.latitude,
            currentLocation.position!.longitude,
          );

          if (!_isDisposed) {
            _rideDataController.add(RideData(
              driverLocation: driverLatLng,
              destination:
                  latNew.LatLng(destination.latitude!, destination.longitude!),
              rideStatus: "Ongoing",
            ));
          }
        }
      } catch (e) {
        debugPrint("❌ Error in ride data stream: $e");
      }
    });
  }

  Stream<RideData> get rideStream => _rideDataController.stream;

  Future<void> _fetchRoute(
    latNew.LatLng origin,
    latNew.LatLng destination,
  ) async {
    if (_isDisposed) return;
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

      // 🔹 Fallback distance & ETA
      double fallbackDistanceKm = Geolocator.distanceBetween(
            origin.latitude,
            origin.longitude,
            destination.latitude,
            destination.longitude,
          ) / 1000;
          
      // Ensure fallbackDistanceKm is valid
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

      if (_isDisposed) return;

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

        String rideStatus = "unknown";
        try {
          rideStatus = ref.read(rideStatusProvider)?.data?.status?.toLowerCase() ?? "unknown";
        } catch (e) {
          debugPrint("❌ Error reading ride status: $e");
        }

        debugPrint(
          "✅ API route data - distance: ${distanceKm!.toStringAsFixed(2)} km, ETA: $etaMinutes min",
        );

        // Only update if not disposed
        if (!_isDisposed) {
          try {
            ref
                .read(rideInfoProvider.notifier)
                .updateRide(rideStatus, distanceKm, etaMinutes);
          } catch (e) {
            debugPrint("❌ Error updating ride info: $e");
          }
        }

        // 🔹 Polyline decode
        if (route['geometry'] != null && !_isDisposed) {
          final points = _decodePolyline(route['geometry']);
          final validPoints = points.where(_isValidCoordinate).toList();

          if (validPoints.isNotEmpty && !_isDisposed) {
            setState(() {
              _routePolyline = Polyline(
                points: validPoints,
                strokeWidth: 5,
                color: Colors.black87,
              );
              _routeLoaded = true;
            });

            if (!_initialCameraSet && !_isDisposed) {
              _fitMapToRoute(validPoints);
              _initialCameraSet = true;
            }
          } else {
            // ⚠️ No polyline fallback
            debugPrint("⚠️ Route has no valid polyline points, centering pickup");
            _safeMapMove(origin, _defaultZoom);
          }
        } else {
          // ⚠️ No geometry fallback
          debugPrint("⚠️ Route geometry missing, centering pickup");
          _safeMapMove(origin, _defaultZoom);
        }
      } else {
        debugPrint("⚠️ No routes found, fallback to pickup");
        _safeMapMove(origin, _defaultZoom);
      }
    } catch (e) {
      debugPrint("❌ Route fetch error: $e");
      if (!_isDisposed) _safeMapMove(origin, _defaultZoom);
    }
  }

  bool _isCloseToPoint(latNew.LatLng p1, latNew.LatLng p2) =>
      (p1.latitude - p2.latitude).abs() < 0.0001 &&
      (p1.longitude - p2.longitude).abs() < 0.0001;

  bool _isValidCoordinate(latNew.LatLng? point) =>
      point != null && 
      point.latitude.isFinite && 
      point.longitude.isFinite &&
      point.latitude >= -90 && point.latitude <= 90 &&
      point.longitude >= -180 && point.longitude <= 180;

  void _fitMapToRoute(List<latNew.LatLng> points) {
    if (_isDisposed) return;
    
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
      if (bounds.north.isFinite && bounds.south.isFinite && 
          bounds.east.isFinite && bounds.west.isFinite &&
          bounds.north > bounds.south) {
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: EdgeInsets.all(padding),
          ),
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
      stream: rideStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final rideData = snapshot.data!;
        
        // Validate coordinates before using them
        if (_isValidCoordinate(rideData.driverLocation) && 
            _isValidCoordinate(rideData.destination) &&
            !_routeLoaded) {
          _fetchRoute(rideData.driverLocation, rideData.destination);
        }

        List stops = [];
        try {
          stops = ref.watch(selectedLocationsProvider).stops;
        } catch (e) {
          debugPrint("❌ Error reading stops: $e");
        }

        return Scaffold(
          body: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _isValidCoordinate(rideData.driverLocation) 
                      ? rideData.driverLocation 
                      : _defaultCenter,
                  initialZoom: _defaultZoom,
                  minZoom: _minZoom,
                  maxZoom: _maxZoom,
                ),
                children: [
                  TileLayer(
                      urlTemplate:
                          'https://api.nextbillion.io/maps/light/256/{z}/{x}/{y}@2x.png?key=${AppConstants.nextBillionKey}'),
                  if (_routePolyline != null)
                    PolylineLayer(polylines: [_routePolyline!]),
                  MarkerLayer(
                    markers: [
                      // 🚖 Driver Source
                      if (_isValidCoordinate(rideData.driverLocation))
                        Marker(
                          point: rideData.driverLocation,
                          alignment: Alignment.center,
                          child: _driverMarker(),
                        ),
                      // 🏁 Destination
                      if (_isValidCoordinate(rideData.destination))
                        Marker(
                          point: rideData.destination,
                          alignment: Alignment.center,
                          child: _dropMarker(),
                        ),
                      // 🅿️ Stops (if available)
                      ...List.generate(stops.length, (index) {
                        final stop = stops[index];
                        if (stop.latitude == null || stop.longitude == null ||
                            !_isValidCoordinate(latNew.LatLng(stop.latitude!, stop.longitude!))) {
                          return const Marker(
                            point: latNew.LatLng(0, 0),
                            child: SizedBox(),
                          );
                        }
                        return Marker(
                          point: latNew.LatLng(
                              stop.latitude!, stop.longitude!),
                          alignment: Alignment.center,
                          child: _stopMarker(number: index + 1),
                        );
                      }),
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
                      onTap: () => _safeMapMove(rideData.driverLocation, _defaultZoom),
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
  Widget _driverMarker() => Container(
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

  Widget _dropMarker() => Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4)),
      );

  Widget _stopMarker({required int number}) => Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
            color: Colors.orange,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4)),
        alignment: Alignment.center,
        child: Text(
          "$number",
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
        ),
      );
}

class RideData {
  final latNew.LatLng driverLocation;
  final latNew.LatLng destination;
  final String rideStatus;
  RideData({
    required this.driverLocation,
    required this.destination,
    required this.rideStatus,
  });
}
