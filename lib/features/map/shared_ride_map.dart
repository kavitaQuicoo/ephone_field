import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latNew;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/driver_position_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';

enum MapScreenType {
  assigned, // When driver is assigned and moving to pickup
  arrived, // When driver has arrived at pickup location
  ongoing,
  rideEnd // When ride is in progress to destination
}

class SharedRideMap extends ConsumerStatefulWidget {
  final MapScreenType screenType;
  final bool showRoutesOnLoad;
  final bool showLabels;

  const SharedRideMap({
    Key? key,
    required this.screenType,
    this.showRoutesOnLoad = true,
    this.showLabels = true,
  }) : super(key: key);

  @override
  ConsumerState<SharedRideMap> createState() => _SharedRideMapState();
}

class LocationPoint {
  final latNew.LatLng position;
  final String label;
  final bool isPickup;
  final bool isDrop;
  final bool isStop;

  const LocationPoint({
    required this.position,
    required this.label,
    this.isPickup = false,
    this.isDrop = false,
    this.isStop = false,
  });
}

class _SharedRideMapState extends ConsumerState<SharedRideMap> {
  late MapController _mapController;
  Polyline? _routePolyline;
  final _dio = Dio();
  bool _isLoading = true;
  bool _routeLoaded = false;
  bool _mapInitialized = false;
  String _debugMessage = "Initializing map...";

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    
    // Load routes after a short delay to ensure map is fully rendered
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _debugMessage = "Attempting to load routes...";
        });
        _updateRoute();
      }
    });
  }

  void _updateRoute() {
    setState(() {
      _debugMessage = "Updating route for ${widget.screenType}...";
    });
    
    switch (widget.screenType) {
      case MapScreenType.assigned:
        _getRouteToPickup();
        break;
      case MapScreenType.arrived:
        _showWalkingRouteToDriver();
        break;
      case MapScreenType.ongoing:
      case MapScreenType.rideEnd:
        _getFullRoute();
        break;
    }
  }

  void _getFullRoute() async {
    setState(() => _isLoading = true);
    final locations = ref.read(selectedLocationsProvider);
    
    try {
      // Create waypoints string from all stops
      final waypoints = locations.stops
          .map((stop) => '${stop.latitude},${stop.longitude}')
          .join(';');

      if (locations.pickup == null || locations.destination == null) {
        setState(() => _isLoading = false);
        return;
      }

      final pickup = latNew.LatLng(
        locations.pickup!.latitude!,
        locations.pickup!.longitude!,
      );
      
      final drop = latNew.LatLng(
        locations.destination!.latitude!,
        locations.destination!.longitude!,
      );

      debugPrint("Getting route from ${pickup.latitude},${pickup.longitude} to ${drop.latitude},${drop.longitude}");
      
      final response = await _dio.get(
        'https://api.nextbillion.io/directions/json',
        queryParameters: {
          'origin': '${pickup.latitude},${pickup.longitude}',
          'destination': '${drop.latitude},${drop.longitude}',
          if (waypoints.isNotEmpty) 'waypoints': waypoints,
          'mode': 'car',
          'key': AppConstants.nextBillionKey,
        },
      );

      debugPrint("Route response status: ${response.statusCode}");
      
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['routes']?.isNotEmpty == true) {
          final route = data['routes'][0];
          if (route['geometry'] != null) {
            debugPrint("Got route geometry");
            final routePoints = _decodePolyline(route['geometry']);
            setState(() {
              _routePolyline = Polyline(
                points: routePoints,
                strokeWidth: 5,
                pattern: const StrokePattern.solid(),
                color: Colors.blue,
                borderStrokeWidth: 2,
                borderColor: Colors.white,
                strokeCap: StrokeCap.round,
                strokeJoin: StrokeJoin.round,
              );
              _routeLoaded = true;
              
              // Fit map to show entire route
              _fitMapToRoute([pickup, drop, ...routePoints]);
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error getting full route: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  void _fitMapToRoute(List<latNew.LatLng> points) {
    if (points.isNotEmpty) {
      try {
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(points),
            padding: const EdgeInsets.all(50),
          ),
        );
      } catch (e) {
        debugPrint('Error fitting camera to route: $e');
      }
    }
  }

  void _getRouteToPickup() async {
    setState(() {
      _debugMessage = "Getting route to pickup...";
      _isLoading = true;
    });
    
    final locations = ref.read(selectedLocationsProvider);
    final driverLocationAsync = ref.read(driverLatestLocationProvider("aced0d3fc26a44052404c2836ba9c046"));
    
    if (locations.pickup == null) {
      setState(() {
        _debugMessage = "ERROR: Pickup location is null";
        _isLoading = false;
      });
      return;
    }
    
    if (!driverLocationAsync.hasValue) {
      setState(() {
        _debugMessage = "ERROR: Driver location not available";
        _isLoading = false;
      });
      return;
    }

    final driverLocation = driverLocationAsync.value!;
    
    setState(() {
      _debugMessage = "Using static driver location: ${driverLocation.location.latitude},${driverLocation.location.longitude}\n" +
                      "Pickup at ${locations.pickup!.latitude},${locations.pickup!.longitude}";
    });
    
    // Create a direct polyline between driver and pickup without API call
    final driverPoint = driverLocation.location;
    final pickupPoint = latNew.LatLng(
      locations.pickup!.latitude!,
      locations.pickup!.longitude!
    );
    
    // Create a simple route with just two points
    final routePoints = [driverPoint, pickupPoint];
    
    setState(() {
      _routePolyline = Polyline(
        points: routePoints,
        strokeWidth: 5,
        pattern: const StrokePattern.solid(),
        color: Colors.blue,
        borderStrokeWidth: 2,
        borderColor: Colors.white,
        strokeCap: StrokeCap.round,
        strokeJoin: StrokeJoin.round,
      );
      _routeLoaded = true;
      _debugMessage = "Created direct route between driver and pickup";
      
      // Fit camera to show both driver and pickup location
      try {
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints([
              driverPoint,
              pickupPoint,
            ]),
            padding: const EdgeInsets.all(40),
          ),
        );
      } catch (e) {
        _debugMessage += "\nError fitting camera: $e";
      }
    });
    
    setState(() => _isLoading = false);
    
    // Optionally, try to get a more detailed route via API
    try {
      final response = await _dio.get(
        'https://api.nextbillion.io/directions/json',
        queryParameters: {
          'origin': '${driverPoint.latitude},${driverPoint.longitude}',
          'destination': '${pickupPoint.latitude},${pickupPoint.longitude}',
          'mode': 'car',
          'key': AppConstants.nextBillionKey,
        },
      );
      
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['routes']?.isNotEmpty == true) {
          final route = data['routes'][0];
          if (route['geometry'] != null) {
            final detailedRoutePoints = _decodePolyline(route['geometry']);
            
            if (detailedRoutePoints.length > 2) {
              setState(() {
                _debugMessage = "Updated with detailed route (${detailedRoutePoints.length} points)";
                _routePolyline = Polyline(
                  points: detailedRoutePoints,
                  strokeWidth: 5,
                  pattern: const StrokePattern.solid(),
                  color: Colors.blue,
                  borderStrokeWidth: 2,
                  borderColor: Colors.white,
                  strokeCap: StrokeCap.round,
                  strokeJoin: StrokeJoin.round,
                );
              });
            }
          }
        }
      }
    } catch (e) {
      // Just log the error but don't change the route we already have
      debugPrint('Error getting detailed route: $e');
    }
  }

  void _showWalkingRouteToDriver() {
    final locations = ref.read(selectedLocationsProvider);
    final driverLocationAsync = ref.read(driverLatestLocationProvider("aced0d3fc26a44052404c2836ba9c046"));
    
    if (locations.pickup == null || !driverLocationAsync.hasValue) return;

    final driverLocation = driverLocationAsync.value!;
    final pickup = latNew.LatLng(
      locations.pickup!.latitude!,
      locations.pickup!.longitude!,
    );

    _getWalkingRoute(
      origin: pickup,
      destination: driverLocation.location,
      mode: 'walk',
    );
  }

  Future<void> _getWalkingRoute({
    required latNew.LatLng origin,
    required latNew.LatLng destination,
    required String mode,
  }) async {
    try {
      final response = await _dio.get(
        'https://api.nextbillion.io/directions/json',
        queryParameters: {
          'origin': '${origin.latitude},${origin.longitude}',
          'destination': '${destination.latitude},${destination.longitude}',
          'mode': mode,
          'key': AppConstants.nextBillionKey,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['routes']?.isNotEmpty == true) {
          final route = data['routes'][0];
          if (route['geometry'] != null) {
            final routePoints = _decodePolyline(route['geometry']);
            setState(() {
              _routePolyline = Polyline(
                points: routePoints,
                strokeWidth: 4,
                pattern: StrokePattern.dashed(
                  segments: [10, 5], // [dashLength, gapLength]
                  patternFit: PatternFit.scaleUp,
                ),
                color: Colors.blue,
                borderStrokeWidth: 1,
                borderColor: Colors.white,
                strokeCap: StrokeCap.round,
                strokeJoin: StrokeJoin.round,
              );
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error getting $mode route: $e');
    }
  }

  List<latNew.LatLng> _decodePolyline(String encoded) {
    List<latNew.LatLng> poly = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int shift = 0;
      int result = 0;

      do {
        int b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (result & 0x20 != 0);

      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;

      do {
        int b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (result & 0x20 != 0);

      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      poly.add(latNew.LatLng(lat / 1E5, lng / 1E5));
    }

    return poly;
  }

  @override
  Widget build(BuildContext context) {
    final locations = ref.watch(selectedLocationsProvider);

    // Add debug overlay to every view
    Widget addDebugOverlay(Widget child) {
      return Stack(
        children: [
          child,
          Positioned(
            top: 40,
            left: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.all(8),
              color: Colors.black.withOpacity(0.7),
              child: Text(
                _debugMessage,
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        ],
      );
    }

    // Show a static map first to ensure something is visible
    if (!_mapInitialized) {
      return addDebugOverlay(
        Stack(
          children: [
            // Static map placeholder
            Image.asset(
              "assets/bookRide/Basemap.png",
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
            // Loading indicator
            const Center(
              child: CircularProgressIndicator(),
            ),
          ],
        )
      );
    }
    
    // For assigned/arrived rides, we need to show driver to pickup route
    if (widget.screenType == MapScreenType.assigned || widget.screenType == MapScreenType.arrived) {
      // For driver location based routes
      final driverLocationAsync = ref.watch(driverLatestLocationProvider("aced0d3fc26a44052404c2836ba9c046"));

      return driverLocationAsync.when(
        data: (driverLocation) {
          final routePoints = [
            if (locations.pickup != null)
              LocationPoint(
                position: latNew.LatLng(
                  locations.pickup!.latitude!,
                  locations.pickup!.longitude!,
                ),
                label: locations.pickup!.name,
                isPickup: true,
              ),
            // Don't add stops or destination in assigned mode
            if ((widget.screenType == MapScreenType.ongoing || widget.screenType == MapScreenType.rideEnd) && 
                locations.destination != null)
              LocationPoint(
                position: latNew.LatLng(
                  locations.destination!.latitude!,
                  locations.destination!.longitude!,
                ),
                label: locations.destination!.name,
                isDrop: true,
              ),
          ];

          final markers = [
            // Driver marker
            Marker(
              point: driverLocation.location,
              child: _buildDriverMarker(),
            ),
            // Route point markers (only pickup for assigned state)
            ...routePoints.map((point) => Marker(
              point: point.position,
              child: _buildLocationMarker(
                isPickup: point.isPickup,
                isDrop: point.isDrop,
                isStop: point.isStop,
                label: point.label,
              ),
            )),
          ];
          
          return addDebugOverlay(
            _buildMap(
              center: driverLocation.location,
              markers: markers,
              onMapReady: () {
                // Don't call updateRoute again if we already have a route
                if (!_routeLoaded) {
                  _updateRoute();
                }
              },
            )
          );
        },
        loading: () => addDebugOverlay(
          Stack(
            children: [
              Image.asset(
                "assets/bookRide/Basemap.png",
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
              const Center(child: CircularProgressIndicator()),
            ],
          )
        ),
        error: (error, stack) => addDebugOverlay(
          Stack(
            children: [
              Image.asset(
                "assets/bookRide/Basemap.png",
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
              Center(
                child: Text(
                  'Error: ${error.toString()}', 
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          )
        ),
      );
    }
    
    // For ongoing/rideEnd rides, just show pickup to destination
    // Ensure we have valid locations
    if (locations.pickup == null || locations.destination == null) {
      return addDebugOverlay(
        Stack(
          children: [
            Image.asset(
              "assets/bookRide/Basemap.png",
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
            const Center(
              child: Text("Location data missing", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
    
    final routePoints = [
      if (locations.pickup != null)
        LocationPoint(
          position: latNew.LatLng(
            locations.pickup!.latitude!,
            locations.pickup!.longitude!,
          ),
          label: locations.pickup!.name,
          isPickup: true,
        ),
      ...locations.stops.map((stop) => LocationPoint(
        position: latNew.LatLng(stop.latitude!, stop.longitude!),
        label: stop.name,
        isStop: true,
      )),
      if (locations.destination != null)
        LocationPoint(
          position: latNew.LatLng(
            locations.destination!.latitude!,
            locations.destination!.longitude!,
          ),
          label: locations.destination!.name,
          isDrop: true,
        ),
    ];

    return addDebugOverlay(
      _buildMap(
        center: locations.pickup != null 
            ? latNew.LatLng(locations.pickup!.latitude!, locations.pickup!.longitude!)
            : const latNew.LatLng(37.78, -122.43), // Default center (San Francisco)
        markers: routePoints.map((point) => Marker(
          point: point.position,
          child: _buildLocationMarker(
            isPickup: point.isPickup,
            isDrop: point.isDrop,
            isStop: point.isStop,
            label: point.label,
          ),
        )).toList(),
      )
    );
  }
  
  // Extract map building into a separate method
  Widget _buildMap({
    required latNew.LatLng center,
    required List<Marker> markers,
    VoidCallback? onMapReady,
  }) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 15,
        minZoom: 3,
        maxZoom: 18,
        keepAlive: true,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.pinchZoom | 
                 InteractiveFlag.drag | 
                 InteractiveFlag.pinchMove,
          enableMultiFingerGestureRace: false,
        ),
        onMapReady: () {
          setState(() {
            _mapInitialized = true;
          });
          if (onMapReady != null) onMapReady();
          if (!_routeLoaded) _updateRoute();
        },
      ),
      children: [
        // Use a different tile provider for debugging
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          // Fallback if NextBillion tiles aren't loading
          // urlTemplate: 'https://api.nextbillion.io/maps/light/256/{z}/{x}/{y}@2x.png?key=${AppConstants.nextBillionKey}',
          userAgentPackageName: 'com.example.app',
        ),
        if (_routePolyline != null)
          PolylineLayer(
            polylines: [_routePolyline!],
          ),
        MarkerLayer(
          markers: markers,
        ),
      ],
    );
  }

  Widget _buildLocationMarker({
    required bool isPickup,
    required bool isDrop,
    required bool isStop,
    required String label,
  }) {
    // Fix overflow by using a more compact design with fixed size constraints
    return SizedBox(
      width: 30,
      height: 30,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.showLabels && label.isNotEmpty)
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                margin: const EdgeInsets.only(bottom: 2),
                constraints: const BoxConstraints(maxWidth: 100),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 2,
                    ),
                  ],
                ),
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          Icon(
            isPickup ? Icons.my_location :
            isDrop ? Icons.location_on :
            Icons.circle,
            color: isPickup ? Colors.blue :
                   isDrop ? Colors.red :
                   Colors.orange,
            size: isStop ? 16 : 24,
          ),
        ],
      ),
    );
  }

  Widget _buildDriverMarker() {
    return SizedBox(
      width: 30,
      height: 30,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 3,
                ),
              ],
            ),
            child: const Icon(Icons.directions_car, color: Colors.blue, size: 16),
          ),
        ],
      ),
    );
  }
}
