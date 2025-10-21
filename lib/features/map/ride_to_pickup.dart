import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/utils/vehicle_assets.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/bookRide/models/ride_status_modal.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/driver_info_card.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/manage_ride_button.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_detail_card.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_vehicle_details.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/route_steper.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/share_button.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/vehicleDrivercard.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/vehicle_card.dart';
import 'package:quicoo_driver_app/features/map/widgets/request_map.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';
import 'package:quicoo_driver_app/service/remote_data/next_billion_api.dart';

class DriverTrackingScreen extends StatefulWidget {
  final String rideId;

  const DriverTrackingScreen({Key? key, required this.rideId})
    : super(key: key);

  @override
  _DriverTrackingScreenState createState() => _DriverTrackingScreenState();
}

class _DriverTrackingScreenState extends State<DriverTrackingScreen>
    with TickerProviderStateMixin {
  late MapController _mapController;
  LatLng? _driverLocation;
  LatLng? _animatedDriverLocation;
  LatLng? _prevDriverLocation;

  String _rideStatus = 'Requested';
  String? _driverGuid;
  RideStatusModel? _rideStatusModel;

  late INextBillionApi nextBillionApi;
  late AnimationController _driverAnimController;
  late AnimationController _circleAnimController;
  double _rideSheetFraction = 0.38;

  Timer? _rideStatusPollingTimer;
  Timer? _routeUpdateTimer;
  final Set<String> _visitedWaypoints = {};
  List<CoordinateInfo> visibleWaypoints = [];
  double? distance;
  int eta = 0;
  int? maxEta;

  Polyline? _routePolyline;
  List<LatLng> _pickupRoutePoints = [];
  List<LatLng> _fullRoutePoints = [];
  bool _hasFitRouteOnce = false;

  VoidCallback? _driverAnimListener;

  @override
  void initState() {
    super.initState();
    nextBillionApi = NextBillionApi();
    _mapController = MapController();

    _driverAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _circleAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _startTracking();
  }

  @override
  void dispose() {
    _rideStatusPollingTimer?.cancel();
    _routeUpdateTimer?.cancel();
    _driverAnimController.dispose();
    _circleAnimController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _fetchRideStatus() async {
    try {
      final authStorage = GetIt.I<IAuthLocalStorageService>();
      var token = authStorage.getAccessToken();

      final response = await http.get(
        Uri.parse(
          '${APIService.instance.baseUrl}/ride/status/${widget.rideId}',
        ),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rideStatusModel = RideStatusModel.fromJson(data);
        _rideStatusModel = rideStatusModel;

        setState(() {
          _rideStatus = rideStatusModel.data?.status ?? "";
          _driverGuid = rideStatusModel.data?.driver?.userGuid;
        });

        if (_driverGuid != null && _driverGuid!.isNotEmpty) {
          _startDriverLocationUpdates();
        }

        // inside your polling/check function
        final status = _rideStatus.toLowerCase();

        if (status == 'completed' || status == 'endedearly') {
          // Stop timers and animations
          _rideStatusPollingTimer?.cancel();
          _routeUpdateTimer?.cancel();
          _driverAnimController.stop();
          _circleAnimController.stop();

          if (mounted) {
            context.go(
              AppRoutes.rideCompletedScreen.withLeadingSlash(),
              extra: _rideStatusModel,
            );
          }
        } else if (status == 'cancelled' || status == 'canceled') {
          // Ride cancelled
          _rideStatusPollingTimer?.cancel();
          _routeUpdateTimer?.cancel();
          _driverAnimController.stop();
          _circleAnimController.stop();

          if (mounted) {
            // Show Flutter toast
            Fluttertoast.showToast(
              msg: "Ride has been cancelled",
              toastLength: Toast.LENGTH_LONG,
              gravity: ToastGravity.BOTTOM,
              backgroundColor: Colors.yellow,
              textColor: Colors.black,
              fontSize: 16.0,
            );

            // Navigate to RideLocaScreen and remove all previous routes
            context.go(AppRoutes.rideLocationScreen.withLeadingSlash());
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching ride status: $e');
    }
  }

  Future<void> _startTracking() async {
    await _fetchRideStatus();
    if (_driverGuid != null && _driverGuid!.isNotEmpty) {
      _startDriverLocationUpdates();
    }
    _rideStatusPollingTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _fetchRideStatus(),
    );
  }

  void _startDriverLocationUpdates() {
    _routeUpdateTimer?.cancel();
    _routeUpdateTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted && _driverGuid != null && _driverGuid!.isNotEmpty) {
        _fetchDriverLocation(_driverGuid!);
      }
    });
  }

  Future<void> _fetchDriverLocation(String driverGuid) async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://api.nextbillion.io/skynet/asset/$driverGuid/location/last?key=${AppConstants.nextBillionKey}',
        ),
      );
      print("===response code ${response.body}");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final location = data['data']?['location']?['location'];

        if (location != null) {
          final LatLng newDriverLocation = LatLng(
            location['lat'] * 1.0,
            location['lon'] * 1.0,
          );

          if (_driverLocation == null ||
              _calculateDistance(_driverLocation!, newDriverLocation) > 1.0) {
            _animateDriverMovement(
              _driverLocation ?? newDriverLocation,
              newDriverLocation,
            );
            _driverLocation = newDriverLocation;
          }

          _animatedDriverLocation ??= newDriverLocation;

          // Fetch routes based on ride status
          if (_rideStatus.toLowerCase() == 'ongoing') {
            await _fetchFullRoute();
          } else {
            await _fetchPickupRoute();
          }

          _updateRoutePolylineBasedOnStatus();
        }
      }
    } catch (e) {
      debugPrint("Error fetching driver location: $e");
    }
  }

  Future<void> _fetchPickupRoute() async {
    final coordinates = _rideStatusModel?.data?.coordinates;

    // Return if driver location or coordinates are null or empty
    if (_driverLocation == null || coordinates == null || coordinates.isEmpty)
      return;

    final pickup = coordinates.first;

    if (pickup.lng == null) return;

    await _getRouteFromNextBillion(
      _driverLocation!,
      LatLng(pickup.lat, pickup.lng),
      isPickupRoute: true,
    );
  }

  Future<void> _fetchFullRoute() async {
    final coordinates = _rideStatusModel?.data?.coordinates;

    // Check if driver location is null or coordinates has fewer than 2 points
    if (_driverLocation == null ||
        coordinates == null ||
        coordinates.length < 2)
      return;

    final coords = _rideStatusModel!.data!.coordinates!;
    final waypoints = coords.length > 2
        ? coords
              .sublist(1, coords.length - 1)
              .map((c) => LatLng(c.lat, c.lng))
              .toList()
        : null;
    final destination = coords.last;

    await _getRouteFromNextBillion(
      _driverLocation!,
      LatLng(destination.lat, destination.lng),
      waypoints: waypoints,
      isPickupRoute: false,
    );
  }

  void _updateRoutePolylineBasedOnStatus() {
    if (_rideStatus.toLowerCase() == 'ongoing') {
      if (_fullRoutePoints.isNotEmpty) {
        _routePolyline = Polyline(
          points: _fullRoutePoints,
          strokeWidth: 8,
          color: Colors.black,
          borderStrokeWidth: 3,
          borderColor: Colors.white,
        );
      }
    } else {
      if (_pickupRoutePoints.isNotEmpty) {
        _routePolyline = Polyline(
          points: _pickupRoutePoints,
          strokeWidth: 8,
          color: Colors.black,
          borderStrokeWidth: 3,
          borderColor: Colors.white,
        );
      }
    }

    if (mounted) setState(() {});
  }

  Future<void> _getRouteFromNextBillion(
    LatLng from,
    LatLng to, {
    List<LatLng>? waypoints,
    bool isPickupRoute = false,
  }) async {
    try {
      final unvisitedWaypoints = <LatLng>[];

      if (waypoints != null) {
        for (final wp in waypoints) {
          final id = "${wp.latitude}_${wp.longitude}";
          if (!_visitedWaypoints.contains(id)) {
            unvisitedWaypoints.add(wp);
          } else {
            debugPrint("✅ Skipping visited waypoint $id");
          }
        }
      }

      final waypointsStrings = unvisitedWaypoints
          .map((p) => "${p.latitude},${p.longitude}")
          .toList();

      final response = await nextBillionApi.fetchNavigationRoutes(
        origin: "${from.latitude},${from.longitude}",
        destination: "${to.latitude},${to.longitude}",
        waypoints: waypointsStrings,
        mode: "car",
      );

      if (!response.isSuccess || response.data == null) return;

      final newPoints = <LatLng>[];
      for (final route in response.data!.routes ?? []) {
        final routeDistance = route.distance ?? 0; // distance in meters
        eta = route.duration != null ? (route.duration! / 60).ceil() : 0;

        // If distance < 100 meters, override ETA to 0

        print(
          "===route distance $routeDistance, duration ${route.duration}, eta $eta minutes",
        );

        if (maxEta == null) {
          maxEta = eta;
        } else if (eta != null && eta > maxEta!) {
          maxEta = eta;
        }

        print("===updated eta: $eta");
        setState(() {
          this.eta = eta ?? 0;
        });

        if (route.geometry != null && route.geometry!.isNotEmpty) {
          newPoints.addAll(decodePolyline6(route.geometry!));
        }
      }

      if (newPoints.isEmpty) return;

      if (isPickupRoute) {
        _pickupRoutePoints = newPoints;
      } else {
        _fullRoutePoints = newPoints;
      }

      if (!_hasFitRouteOnce && newPoints.isNotEmpty) {
        _fitMapToRoute(from, to, newPoints);
        _hasFitRouteOnce = true;
      }
    } catch (e, st) {
      debugPrint("Error fetching route: $e\n$st");
    }
  }

  void _fitMapToRoute(LatLng from, LatLng to, List<LatLng> routePoints) {
    if (routePoints.isEmpty) return;
    final bounds = LatLngBounds.fromPoints([from, to, ...routePoints]);
    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(60)),
    );
  }

  void _animateDriverMovement(LatLng from, LatLng to) {
    _driverAnimController.stop();
    _driverAnimController.reset();
    if (_driverAnimListener != null) {
      _driverAnimController.removeListener(_driverAnimListener!);
    }

    final latTween = Tween<double>(begin: from.latitude, end: to.latitude);
    final lngTween = Tween<double>(begin: from.longitude, end: to.longitude);

    _driverAnimListener = () {
      if (!mounted) return;
      setState(() {
        _animatedDriverLocation = LatLng(
          latTween.evaluate(_driverAnimController),
          lngTween.evaluate(_driverAnimController),
        );
      });
    };
    _driverAnimController.addListener(_driverAnimListener!);
    _driverAnimController.forward();
  }

  double _calculateDistance(LatLng p1, LatLng p2) {
    const double earthRadius = 6371000;
    final lat1Rad = p1.latitude * (pi / 180);
    final lat2Rad = p2.latitude * (pi / 180);
    final dLat = (p2.latitude - p1.latitude) * (pi / 180);
    final dLon = (p2.longitude - p1.longitude) * (pi / 180);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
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

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    visibleWaypoints = [];
    if (_rideStatusModel?.data?.coordinates != null &&
        _rideStatusModel!.data!.coordinates!.length > 2 &&
        _animatedDriverLocation != null) {
      final middleCoords = _rideStatusModel!.data!.coordinates!.sublist(
        1,
        _rideStatusModel!.data!.coordinates!.length - 1,
      );

      for (var coord in middleCoords) {
        final id = "${coord.lat}_${coord.lng}";
        final distance = Geolocator.distanceBetween(
          _animatedDriverLocation!.latitude,
          _animatedDriverLocation!.longitude,
          coord.lat,
          coord.lng,
        );
        print("===distance to waypoint $distance meters");
        if (distance < 100) {
          // Mark this waypoint as visited permanently
          _visitedWaypoints.add(id);
        }

        // Only show waypoint if not yet visited
        if (!_visitedWaypoints.contains(id)) {
          visibleWaypoints.add(coord);
        }
      }
    }

    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _animatedDriverLocation ?? LatLng(0, 0),
                initialZoom: 15.0,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://api.nextbillion.io/maps/light/256/{z}/{x}/{y}@2x.png?key=${AppConstants.nextBillionKey}',
                  tileProvider: NetworkTileProvider(),
                ),
                if (_routePolyline != null)
                  PolylineLayer(polylines: [_routePolyline!]),

                MarkerLayer(
                  markers: [
                    if (_animatedDriverLocation != null)
                      Marker(
                        point: _animatedDriverLocation!,
                        width: 50,
                        height: 50,
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          padding: const EdgeInsets.all(3),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black,
                            ),
                            child: const Icon(
                              Icons.directions_car,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ),

                    // Pickup marker (first coordinate)
                    if (_rideStatusModel?.data?.coordinates != null &&
                        _rideStatusModel!.data!.coordinates!.isNotEmpty)
                      Marker(
                        point: LatLng(
                          _rideStatusModel!.data!.coordinates!.first.lat,
                          _rideStatusModel!.data!.coordinates!.first.lng,
                        ),
                        width: 25,
                        height: 25,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ),

                    // Drop marker (last coordinate)
                    if (_rideStatusModel?.data?.coordinates != null &&
                        _rideStatusModel!.data!.coordinates!.length > 1)
                      Marker(
                        point: LatLng(
                          _rideStatusModel!.data!.coordinates!.last.lat,
                          _rideStatusModel!.data!.coordinates!.last.lng,
                        ),
                        width: 25,
                        height: 25,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.red,
                            border: Border.all(color: Colors.black, width: 3),
                          ),
                        ),
                      ),

                    ...visibleWaypoints.asMap().entries.map((entry) {
                      return Marker(
                        point: LatLng(entry.value.lat, entry.value.lng),
                        width: 25,
                        height: 25,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.orange,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Text(
                            '${entry.key + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
            if (_rideStatus == 'Requested' && _rideStatusModel?.data != null)
              Positioned.fill(
                child: RequestMap(
                  coordinates: _rideStatusModel!.data!.coordinates!,
                ),
              ),

            if (_rideStatusModel?.data != null &&
                _rideStatus != 'Requested' &&
                _driverLocation != null)
              Positioned(
                bottom: (0.2 * screenHeight) + (_rideSheetFraction / 2) - 50,
                right: 12,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _fitMapToFullRoute,
                      child: Container(
                        width: 40, // small size
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.fit_screen,
                          color: Colors.lightGreenAccent,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 📍 Current Location Button (Custom Circle)
                    GestureDetector(
                      onTap: _moveToCurrentLocation,
                      child: Container(
                        width: 40, // small size
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.my_location,
                          color: Colors.lightGreenAccent,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            _buildRideBottomSheet(),
          ],
        ),
      ),
    );
  }

  void _fitMapToFullRoute() {
    if (_fullRoutePoints.isEmpty) return;

    // Fit to full route (pickup -> waypoints -> drop)
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(_fullRoutePoints),
        padding: const EdgeInsets.all(40),
      ),
    );
  }

  void _moveToCurrentLocation() {
    if (_animatedDriverLocation == null) return;
    _mapController.moveAndRotate(_animatedDriverLocation!, 17.0, 0);
  }

  double _calculateProgressValue() {
    print("===eta: $eta, maxEta: $maxEta");

    if (_rideStatus.toLowerCase() == 'arrived') {
      return 0.99;
    }

    if (maxEta == null || eta <= 0 || maxEta! <= 0) {
      return 0.99; // 90% filled for very short trips
    }
    if (eta <= 2) {
      return 1;
    }

    if (eta <= 5) {
      return 0.9;
    }

    return (1.0 - (eta / maxEta!)).clamp(0.0, 1.0);
  }

  Widget _buildRideBottomSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.38,
      minChildSize: 0.1,
      maxChildSize: 0.75,
      builder: (context, scrollController) {
        final rideData = _rideStatusModel?.data;

        // Remove the immediate post-frame callback
        // Instead, use ScrollController.addListener
        if (scrollController.hasClients) {
          scrollController.position.isScrollingNotifier.addListener(() {
            if (mounted &&
                !scrollController.position.isScrollingNotifier.value) {
              setState(() {
                _rideSheetFraction =
                    scrollController.position.viewportDimension;
              });
            }
          });
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
          ),
          child: rideData == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Drag handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Requested status text
                            if (rideData.status == "Requested")
                              Center(
                                child: Text(
                                  'Booking your ride',
                                  style: AppStyles.titleLarge,
                                ),
                              ),

                            if (rideData.status != "Requested")
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    rideData.status == "Arrived"
                                        ? 'Your Ride has arrived'
                                        : rideData.status == "Ongoing"
                                        ? 'Reaching destination in next'
                                        : 'Your Ride is arriving in next',
                                    style: TextStyle(
                                      fontFamily: "SF UI Display",
                                      fontWeight: FontWeight.w500,
                                      fontSize: 19,
                                      height: 1.25,
                                      color: const Color(0xFF212121),
                                    ),
                                  ),
                                  if (rideData.status != "Arrived")
                                    Container(
                                      width: 40,
                                      height: 40,
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE3FFA8),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: const Color(0xFF66B447),
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${eta ?? 0}\nmins',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFamily: "SF UI Display",
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                            height: 1.0,
                                            color: Color(0xFF212121),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            SizedBox(height: 16),
                            // Progress
                            if (rideData.status == "Requested") ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: const LinearProgressIndicator(
                                  minHeight: 6,
                                  backgroundColor: Color(0xFFEEEEEE),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.green,
                                  ),
                                ),
                              ),
                            ] else ...[
                              LinearProgressIndicator(
                                value:
                                    _calculateProgressValue(), // fraction: 1 → 0
                                backgroundColor: const Color(0xFFE0E0E0),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFFCCFF00),
                                ),
                                minHeight: 6,
                              ),
                            ],
                            if (rideData.vehicle != null &&
                                rideData.driver != null)
                              const SizedBox(height: 16),

                            if (rideData.vehicle == null &&
                                rideData.driver == null)
                              const SizedBox(height: 16),

                            // OTP Section
                            if (rideData.status != "Requested" &&
                                rideData.status != "Ongoing")
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  if (rideData.status != "Requested")
                                    const Text(
                                      'Start your ride with OTP',
                                      style: TextStyle(
                                        fontFamily: "SF UI Display",
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                        color: Color(0xFF212121),
                                      ),
                                    ),
                                  if (rideData.status != "Requested" &&
                                      rideData.status != "Ongoing")
                                    Row(
                                      children: (rideData.otp ?? '1234')
                                          .split('')
                                          .map(
                                            (digit) => Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                  ),
                                              width: 35,
                                              height: 35,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: const Color.fromARGB(
                                                  84,
                                                  144,
                                                  217,
                                                  248,
                                                ),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xff6A6A6A,
                                                  ),
                                                  width: 0.5,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                digit,
                                                style: const TextStyle(
                                                  fontFamily: "SF UI Display",
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 16,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                ],
                              ),
                            if (rideData.vehicle != null &&
                                rideData.driver != null)
                              const SizedBox(height: 0),
                            if (rideData.vehicle == null &&
                                rideData.driver == null)
                              const SizedBox(height: 16),

                            // Vehicle details only when NOT requested
                            if (rideData.status == "Requested") ...[
                              // Route
                              if (rideData.coordinates != null)
                                RouteStepper(
                                  coordinates: rideData.coordinates!,
                                ),

                              if (rideData.vehicle != null &&
                                  rideData.driver != null)
                                const SizedBox(height: 0),
                              if (rideData.vehicle == null &&
                                  rideData.driver == null)
                                const SizedBox(height: 12),
                              const Divider(
                                color: Color(0xFFEAEAEA),
                                thickness: 2,
                              ),
                              RideVehicleDetails(
                                vehicleType: rideData.vehicleType ?? "",
                                distance: "3.3Km",
                                price: rideData.totalFare != null
                                    ? "\$${rideData.totalFare!.toStringAsFixed(2)}"
                                    : '',
                                imageAsset: VehicleAssets.getAsset(
                                  rideData.vehicleType ?? "",
                                ),
                              ),
                            ] else if (rideData.vehicle != null &&
                                rideData.driver != null) ...[
                              VehicleAndDriverCard(
                                vehicleImage: VehicleAssets.getAsset(
                                  rideData.vehicleType ?? "",
                                ),
                                vehicleCard: VehicleCard(
                                  vehicleType: rideData.vehicleType!,
                                  vehicleModel:
                                      rideData.vehicle?.vehicleModel ?? "",
                                  vehicleRegNumber:
                                      rideData.vehicle?.vehicleRegNumber ?? "",
                                  makeName: rideData.vehicle?.makeName ?? "",
                                  vehicleColor:
                                      rideData.vehicle?.vehicleColor ?? "",
                                  vehicleTypeImage: VehicleAssets.getAsset(
                                    rideData.vehicleType ?? "",
                                  ),
                                ),
                                driverInfoCard: DriverInfoCard(
                                  firstName:
                                      rideData.driver?.firstName ?? 'Driver',
                                  lastName: rideData.driver?.lastName ?? '',
                                  profilePic: rideData.driver?.profilePic ?? '',
                                  rating:
                                      (double.tryParse(
                                                rideData.driver?.rating
                                                        ?.toString() ??
                                                    '0.0',
                                              ) ??
                                              0.0) ==
                                          0.0
                                      ? 0.0
                                      : (double.tryParse(
                                                  rideData.driver?.rating
                                                          ?.toString() ??
                                                      '0.0',
                                                ) ??
                                                0.0) /
                                            20.0,

                                  onChatTap: () {},
                                  onCallTap: () {},
                                ),
                              ),
                            ],
                            if (rideData.status != "Requested")
                              const SizedBox(height: 16),

                            // Ride details card
                            if (rideData.status != "Requested")
                              RideDetailsCard(
                                fare: '\$${rideData.totalFare ?? ''}',
                                profileType: 'Personal',
                                paymentMethod: rideData.paymentBrand ?? '',
                                locationStepper: RouteStepper(
                                  coordinates: rideData.coordinates ?? [],
                                ),
                              ),

                            // Payment options row
                            if (rideData.status == "Requested")
                              Divider(color: Color(0xFFEAEAEA)),

                            if (rideData.status == "Requested")
                              Row(
                                children: [
                                  Expanded(
                                    child: OptionButton2(
                                      icon: AppSvgs.forMe,
                                      label: "Personal",
                                      onPressed: () {},
                                      showDividerRight: false,
                                    ),
                                  ),
                                  // Center divider
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    height: 40,
                                    width: 2,
                                    color: Colors.grey.shade300,
                                  ),
                                  Expanded(
                                    child: OptionButton2(
                                      icon: AppSvgs.visa,
                                      label:
                                          _rideStatusModel!
                                              .data!
                                              .paymentBrand! ??
                                          "",
                                      onPressed: () {},
                                      showDividerRight: false,
                                    ),
                                  ),
                                ],
                              ),
                            if (rideData.status == "Requested")
                              const Divider(
                                color: Color(0xFFEAEAEA),
                                thickness: 2,
                              ),

                            _buildManageRideButton(),

                            if (rideData.status != "requested")
                              _buildShareRideDetails(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildManageRideButton({VoidCallback? onPressed}) {
    return ManageRideButton(
      onPressed: () {
        // Navigate to Manage Ride Screen using context.push with proper route
        debugPrint('Navigating to manage ride screen');
        try {
          context.push(AppRoutes.manageRideScreen.withLeadingSlash());
        } catch (e) {
          debugPrint('Navigation error: $e');
          // Fallback navigation
          Navigator.pushNamed(
            context,
            AppRoutes.manageRideScreen.withLeadingSlash(),
          );
        }
      },
    );
  }

  Widget _buildShareRideDetails() {
    return ShareRideButton();
  }
}
