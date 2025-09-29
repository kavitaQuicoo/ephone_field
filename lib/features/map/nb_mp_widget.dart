import 'dart:convert';
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/map/ride_to_pickup.dart';

/// ✅ Stream provider for continuous location
final locationStreamProvider = StreamProvider<LatLng>((ref) {
  const locationSettings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 5,
  );
  return Geolocator.getPositionStream(
    locationSettings: locationSettings,
  ).map((pos) => LatLng(pos.latitude, pos.longitude));
});

class NbMapWidget extends ConsumerStatefulWidget {
  final String apiKey;
  final List<LatLng>? routePoints;
  final List<LatLng> geofencePoints;

  const NbMapWidget({
    super.key,
    required this.apiKey,
    this.routePoints,
    this.geofencePoints = const [],
  });

  @override
  ConsumerState<NbMapWidget> createState() => _NbMapWidgetState();
}

class _NbMapWidgetState extends ConsumerState<NbMapWidget> {
  late final MapController _mapController = MapController();

  LatLng? _currentLocation;
  List<LatLng> _routeCoords = [];
  List<LatLng> _selectedPolylinePoints = [];

  bool _isLoadingRoute = false;
  bool isNavigationActive = false;
  int navigationIndex = 0;

  StreamSubscription<LatLng>? _locationSubscription;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initMap();
    });
  }

  void _initMap() {
    _listenLocationStream();
    _updateSelectedPolyline();
  }

  void _listenLocationStream() {
    _locationSubscription = ref.watch(locationStreamProvider.stream).listen((
      pos,
    ) {
      if (!mounted) return;
      setState(() {
        _currentLocation = pos;
      });
    });
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  /// Safe setState helper
  void safeSetState(VoidCallback fn) {
    if (!mounted) return;
    setState(fn);
  }

  /// Fetch polyline for selected points
  Future<void> _fetchDirectionsForWaypoints(List<LatLng> points) async {
    if (points.length < 2) {
      safeSetState(() {
        _routeCoords = [];
        _isLoadingRoute = false;
      });
      return;
    }

    safeSetState(() => _isLoadingRoute = true);

    final waypoints = points
        .map((p) => "${p.latitude},${p.longitude}")
        .toList();
    final origin = waypoints.first;
    final destination = waypoints.last;
    final via = waypoints.length > 2
        ? waypoints.sublist(1, waypoints.length - 1).join('|')
        : '';

    final url = via.isNotEmpty
        ? "https://api.nextbillion.io/directions/json?origin=$origin&destination=$destination&via=$via&mode=car&key=${widget.apiKey}"
        : "https://api.nextbillion.io/directions/json?origin=$origin&destination=$destination&mode=car&key=${widget.apiKey}";

    try {
      final res = await http.get(Uri.parse(url));
      if (!mounted) return; // Prevent setState after dispose

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        List<LatLng> coords = [];

        if (data['routes'] != null &&
            data['routes'].isNotEmpty &&
            data['routes'][0]['geometry'] != null) {
          final geometry = data['routes'][0]['geometry'];
          if (geometry is String) {
            coords = _decodePolyline(geometry);
          } else if (geometry is Map && geometry['coordinates'] != null) {
            final rawCoords = geometry['coordinates'] as List;
            coords = rawCoords
                .map((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
                .toList();
          }
        }

        safeSetState(() {
          _routeCoords = coords;
          _isLoadingRoute = false;
        });
      } else {
        safeSetState(() {
          _routeCoords = [];
          _isLoadingRoute = false;
        });
      }
    } catch (_) {
      safeSetState(() {
        _routeCoords = [];
        _isLoadingRoute = false;
      });
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      poly.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return poly;
  }

  void _updateSelectedPolyline() {
    final selectedLocations = ref.read(selectedLocationsProvider);
    final coords = selectedLocations.allCoordinates;

    safeSetState(() {
      _selectedPolylinePoints = coords
          .where((c) => c.lat != null && c.lng != null)
          .map((c) => LatLng(c.lat, c.lng))
          .toList();
    });

    if (_selectedPolylinePoints.length > 1) {
      _fetchDirectionsForWaypoints(_selectedPolylinePoints);
    } else {
      safeSetState(() => _routeCoords = []);
    }
  }

  void _startNavigation() {
    if (_selectedPolylinePoints.isEmpty) return;

    safeSetState(() {
      isNavigationActive = !isNavigationActive;
      navigationIndex = 0;
    });

    if (isNavigationActive) {
      _moveToNavigationPoint(navigationIndex);
    } else if (_currentLocation != null) {
      _mapController.move(_currentLocation!, 13);
    }
  }

  void _moveToNavigationPoint(int idx) {
    if (idx < 0 || idx >= _selectedPolylinePoints.length) return;
    _mapController.move(_selectedPolylinePoints[idx], 16);
  }

  void _nextNavigationPoint() {
    if (navigationIndex < _selectedPolylinePoints.length - 1) {
      safeSetState(() => navigationIndex++);
      _moveToNavigationPoint(navigationIndex);
    }
  }

  void _prevNavigationPoint() {
    if (navigationIndex > 0) {
      safeSetState(() => navigationIndex--);
      _moveToNavigationPoint(navigationIndex);
    }
  }

  String _getLocationName(int idx) {
    final selectedLocations = ref.read(selectedLocationsProvider);
    if (idx == 0 && selectedLocations.pickup != null) {
      return selectedLocations.pickup!.name;
    }
    if (idx == _selectedPolylinePoints.length - 1 &&
        selectedLocations.destination != null) {
      return selectedLocations.destination!.name;
    }
    final stopIdx = idx - 1;
    if (stopIdx >= 0 && stopIdx < selectedLocations.stops.length) {
      return selectedLocations.stops[stopIdx].name;
    }
    return "";
  }

  double _validateZoom(double zoom) {
    if (zoom < 3) return 3;
    if (zoom > 18) return 18;
    return zoom;
  }

  void _safeMapMove(LatLng center, double zoom) {
    if (!mounted) return;
    _mapController.move(center, zoom);
  }

/// Safely fit map to a list of points
void _fitMapToRoute(List<LatLng> points) {
  if (points.isEmpty) return;

  // Filter invalid points
  final validPoints = points.where((p) => p.latitude.isFinite && p.longitude.isFinite).toList();
  if (validPoints.isEmpty) return;

  if (validPoints.length == 1) {
    _safeMapMove(validPoints.first, 13);
    return;
  }

  try {
    final bounds = LatLngBounds.fromPoints(validPoints);

    // Check bounds validity
    if (bounds.south.isFinite &&
        bounds.north.isFinite &&
        bounds.west.isFinite &&
        bounds.east.isFinite &&
        bounds.north > bounds.south) {
      final screenSize = MediaQuery.of(context).size;
      final padding = EdgeInsets.all(max(40, min(screenSize.width, screenSize.height) * 0.15));

      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: padding,
        ),
      );
    } else {
      _safeMapMove(validPoints.first, 13);
    }
  } catch (e) {
    debugPrint("❌ Fit route error: $e");
    _safeMapMove(validPoints.first, 13);
  }
}



  @override
  Widget build(BuildContext context) {
    if (_currentLocation == null || _isLoadingRoute) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text("Loading map..."),
          ],
        ),
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentLocation!,
              initialZoom: 13,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://api.nextbillion.io/maps/light/256/{z}/{x}/{y}@2x.png?key=${widget.apiKey}',
              ),
              if (widget.geofencePoints.isNotEmpty)
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: widget.geofencePoints,
                      color: Colors.red.withOpacity(0.3),
                      borderStrokeWidth: 2,
                      borderColor: Colors.red,
                    ),
                  ],
                ),
              if (_routeCoords.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routeCoords,
                      strokeWidth: 5,
                      color: Colors.black,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _currentLocation!,
                    width: 60,
                    height: 60,
                    child: SvgPicture.asset(
                      'assets/svg/current_location.svg',
                      width: 40,
                      height: 40,
                    ),
                  ),
                  ..._selectedPolylinePoints.map((point) {
                    final idx = _selectedPolylinePoints.indexOf(point);
                    Color circleColor;
                    if (idx == 0) {
                      circleColor = Colors.red;
                    } else if (idx == _selectedPolylinePoints.length - 1) {
                      circleColor = Colors.green;
                    } else {
                      circleColor = Colors.orange;
                    }
                    return Marker(
                      point: point,
                      width: 80,
                      height: 50,
                      child: Column(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: circleColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black, width: 2),
                            ),
                          ),
                          Text(
                            _getLocationName(idx),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
        Positioned(
        top: 150,
          right: 16,
          child: Column(
            children: [
              buildMapControlButton(
                icon: Icons.add,
                onTap: () =>
                    _safeMapMove(_currentLocation!, _validateZoom(13 + 1)),
              ),
              const SizedBox(height: 8),
              buildMapControlButton(
                icon: Icons.remove,
                onTap: () =>
                    _safeMapMove(_currentLocation!, _validateZoom(13 - 1)),
              ),
              const SizedBox(height: 8),
              buildMapControlButton(
                icon: Icons.my_location,
                onTap: () => _safeMapMove(_currentLocation!, 13),
              ),
              const SizedBox(height: 8),
              buildMapControlButton(
                icon: Icons.route,
                onTap: () => _fitMapToRoute(_routeCoords),
              ),
            ],
          ),
        ),

        if (_selectedPolylinePoints.length > 1)
          Positioned(
            bottom: 32,
            left: 24,
            right: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: navigationIndex > 0 ? _prevNavigationPoint : null,
                  child: const Icon(Icons.arrow_back),
                ),
                ElevatedButton(
                  onPressed: _startNavigation,
                  child: Icon(
                    isNavigationActive ? Icons.navigation : Icons.near_me,
                  ),
                ),
                ElevatedButton(
                  onPressed:
                      navigationIndex < _selectedPolylinePoints.length - 1
                      ? _nextNavigationPoint
                      : null,
                  child: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
