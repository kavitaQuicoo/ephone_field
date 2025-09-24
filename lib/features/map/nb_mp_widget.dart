import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';

class NbMapWidget extends StatefulWidget {
  final String apiKey;
  final List<LatLng> routePoints; // Driver & user ke liye navigation
  final List<LatLng> geofencePoints; // Polygon points
  final Function(LatLng) onLocationPicked;

  const NbMapWidget({
    super.key,
    required this.apiKey,
    this.routePoints = const [],
    this.geofencePoints = const [],
    required this.onLocationPicked,
  });

  @override
  State<NbMapWidget> createState() => _NbMapWidgetState();
}

class _NbMapWidgetState extends State<NbMapWidget> {
  LatLng? _currentLocation;
  LatLng? _pickedLocation;
  List<LatLng> _routeCoords = [];
  List<LatLng> _selectedPolylinePoints = [];
  late final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _getCurrentLocationWithProvider();
    if (widget.routePoints.length >= 2) {
      _fetchRoute(widget.routePoints);
    }
    _updateSelectedPolyline();
  }

  Future<void> _getCurrentLocationWithProvider() async {
    final container = ProviderScope.containerOf(context, listen: false);
    await container.read(locationProvider.notifier).getCurrentLocation();
    final locState = container.read(locationProvider);
    if (locState.position != null) {
      setState(() {
        _currentLocation = LatLng(locState.position!.latitude, locState.position!.longitude);
      });
    }
  }

  /// ✅ Fetch route from NextBillion Directions API
  Future<void> _fetchRoute(List<LatLng> points) async {
    final start = "${points.first.longitude},${points.first.latitude}";
    final end = "${points.last.longitude},${points.last.latitude}";

    final url =
        "https://api.nextbillion.io/directions/json?origin=$start&destination=$end&mode=car&key=${widget.apiKey}";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final coords = data['routes'][0]['geometry']['coordinates'] as List;
      setState(() {
        _routeCoords =
            coords.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
      });
    }
  }

  void _updateSelectedPolyline() {
    final container = ProviderScope.containerOf(context, listen: false);
    final selectedLocations = container.read(selectedLocationsProvider);
    final coords = selectedLocations.allCoordinates;
    setState(() {
      _selectedPolylinePoints = coords
          .where((c) => c.lat != null && c.lng != null)
          .map((c) => LatLng(c.lat, c.lng))
          .toList();
    });

    // Fetch directions for all waypoints (pickup, stops, drop)
    if (_selectedPolylinePoints.length > 1) {
      _fetchDirectionsForWaypoints(_selectedPolylinePoints);
    }
  }

  Future<void> _fetchDirectionsForWaypoints(List<LatLng> points) async {
    if (points.length < 2) return;
    final waypoints = points.map((p) => "${p.longitude},${p.latitude}").toList();
    final origin = waypoints.first;
    final destination = waypoints.last;
    final via = waypoints.sublist(1, waypoints.length - 1).join('|');
    final url = via.isNotEmpty
        ? "https://api.nextbillion.io/directions/json?origin=$origin&destination=$destination&via=$via&mode=car&key=${widget.apiKey}"
        : "https://api.nextbillion.io/directions/json?origin=$origin&destination=$destination&mode=car&key=${widget.apiKey}";

    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final coords = data['routes'][0]['geometry']['coordinates'] as List;
      setState(() {
        _routeCoords =
            coords.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _currentLocation == null
        ? const Center(child: CircularProgressIndicator())
        : Stack(
            children: [
              Positioned.fill(
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _currentLocation!,
                    initialZoom: 13,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                        "https://api.nextbillion.io/maps/light/256/15/29577/20105@2x.png?key=${widget.apiKey}",
                      minZoom: 0,
                      maxZoom: 20,
                    ),
                    if (widget.geofencePoints.isNotEmpty)
                      PolygonLayer(
                        polygons: [
                          Polygon(
                            points: widget.geofencePoints,
                            color: Colors.red.withOpacity(0.3),
                            borderStrokeWidth: 2,
                            borderColor: Colors.red,
                          )
                        ],
                      ),
                    if (_routeCoords.isNotEmpty)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: _routeCoords,
                            strokeWidth: 4,
                            color: Colors.blue,
                          )
                        ],
                      ),
                    if (_selectedPolylinePoints.length > 1)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: _selectedPolylinePoints,
                            strokeWidth: 5,
                            color: Colors.green,
                          )
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _currentLocation!,
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.my_location,
                              color: Colors.green, size: 30),
                        ),
                        // Show markers for each selected location with name
                        ..._selectedPolylinePoints.map((point) {
                          final idx = _selectedPolylinePoints.indexOf(point);
                          Color circleColor;
                          Color borderColor;
                          IconData iconData;
                          if (idx == 0) {
                            // Pickup: red circle, black border
                            circleColor = Colors.red;
                            borderColor = Colors.black;
                            iconData = Icons.circle;
                          } else if (idx == _selectedPolylinePoints.length - 1) {
                            // Drop: green circle, black border
                            circleColor = Colors.green;
                            borderColor = Colors.black;
                            iconData = Icons.circle;
                          } else {
                            // Stops: orange circle, no border
                            circleColor = Colors.orange;
                            borderColor = Colors.black;
                            iconData = Icons.circle;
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
                                    border: Border.all(
                                      color: borderColor,
                                      width: 2,
                                    ),
                                  ),
                                 
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 2,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    _getLocationName(idx),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ],
                ),
              ),
              // Zoom In Button
              Positioned(
                top: 100,
                right: 24,
                child: GestureDetector(
                  onTap: () {
                    final zoom = _mapController.camera.zoom + 1;
                    _mapController.move(_mapController.camera.center, zoom);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.zoom_in,color: Color(0xffBFFA39),size: 28),
                  ),
                ),
              ),
              // Zoom Out Button
              Positioned(
                top: 40,
                right: 24,
                child: GestureDetector(
                  onTap: () {
                    final zoom = _mapController.camera.zoom - 1;
                    _mapController.move(_mapController.camera.center, zoom);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.zoom_out, color: Color(0xffBFFA39), size: 28),
                  ),
                ),
              ),
              // ...existing code for overlays, sheets, etc...
            ],
          );
  }

  String _getLocationName(int idx) {
    final container = ProviderScope.containerOf(context, listen: false);
    final selectedLocations = container.read(selectedLocationsProvider);
    if (idx == 0 && selectedLocations.pickup != null) {
      return selectedLocations.pickup!.name;
    }
    if (idx == _selectedPolylinePoints.length - 1 && selectedLocations.destination != null) {
      return selectedLocations.destination!.name;
    }
    final stopIdx = idx - 1;
    if (stopIdx >= 0 && stopIdx < selectedLocations.stops.length) {
      return selectedLocations.stops[stopIdx].name;
    }
    return "";
  }
}

