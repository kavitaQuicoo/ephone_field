import 'dart:developer' as developer;
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';
import 'package:quicoo_driver_app/service/remote_data/next_billion_api.dart';

class RequestMap extends ConsumerStatefulWidget {
  final List<CoordinateInfo> coordinates; // pickup → waypoints → drop
  final double height;
  final double? initialZoom;
  final bool fitToRoute;
  final bool showControls;

  const RequestMap({
    super.key,
    required this.coordinates,
    this.height = 300,
    this.initialZoom = 13,
    this.fitToRoute = true,
    this.showControls = true,
  });

  @override
  ConsumerState<RequestMap> createState() => _RequestMapState();
}

class _RequestMapState extends ConsumerState<RequestMap> {
  late final MapController _mapController = MapController();
  late final INextBillionApi nextBillionApi;
  LatLng? _driverLocation;
  bool _mapReady = false;

  List<LatLng> _fullRoutePoints = []; // Entire route from API
  Polyline? _remainingRoutePolyline; // Black line from driver location
  int _driverRouteIndex = 0;

  double? distance;
  int? eta;
  int? maxEta;
  bool _hasFitRouteOnce = false;
  String _rideStatus = "ongoing";

  @override
  void initState() {
    super.initState();
    nextBillionApi = NextBillionApi();

    if (widget.coordinates.length >= 2) {
      _fetchRouteFromAPI();
    }
  }

  // Decode polyline6 string to List<LatLng>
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

  Future<void> _fetchRouteFromAPI() async {
    final from = LatLng(
      widget.coordinates.first.lat,
      widget.coordinates.first.lng,
    );
    final to = LatLng(widget.coordinates.last.lat, widget.coordinates.last.lng);
    final waypoints = widget.coordinates.length > 2
        ? widget.coordinates
              .sublist(1, widget.coordinates.length - 1)
              .map((e) => LatLng(e.lat, e.lng))
              .toList()
        : null;

    try {
      final waypointStrings =
          waypoints?.map((p) => "${p.latitude},${p.longitude}").toList() ?? [];
      final response = await nextBillionApi.fetchNavigationRoutes(
        origin: "${from.latitude},${from.longitude}",
        destination: "${to.latitude},${to.longitude}",
        waypoints: waypointStrings,
      );

      if (!response.isSuccess || response.data == null) return;

      _fullRoutePoints = [];
      _driverRouteIndex = 0;

      double totalDistance = 0;
      double totalDuration = 0;

      _fullRoutePoints = [];

      for (final route in response.data!.routes!) {
        if (route.geometry != null && route.geometry!.isNotEmpty) {
          _fullRoutePoints.addAll(decodePolyline6(route.geometry!));
        }
      }

      distance = totalDistance / 1000; // km
      eta = (totalDuration / 60).round(); // minutes
      if (eta! < 0) eta = 0;

      if (_rideStatus.toLowerCase() == "arrived") {
        maxEta = 1;
        eta = 0;
      } else {
        if (maxEta == null || eta! > maxEta!) maxEta = eta;
        if (maxEta! <= 0) maxEta = 1;
      }

      if (!_hasFitRouteOnce && _fullRoutePoints.isNotEmpty) {
        _fitMapToRoute(_fullRoutePoints); // zoom/fit map to route
        _hasFitRouteOnce = true;
      }

      setState(() {}); // redraw map with polyline
    } catch (e) {
      developer.log("Error fetching route: $e");
    }
  }

  void updateDriverLocation(LatLng driverLoc) {
    _driverLocation = driverLoc;
    _updateRemainingRoute();
  }

  void _updateRemainingRoute() {
    if (_fullRoutePoints.isEmpty || _driverLocation == null) return;

    for (int i = _driverRouteIndex; i < _fullRoutePoints.length - 1; i++) {
      final start = _fullRoutePoints[i];
      final end = _fullRoutePoints[i + 1];
      final distToStart = _calculateDistance(start, _driverLocation!);
      final distToEnd = _calculateDistance(end, _driverLocation!);

      if ((distToStart + distToEnd - _calculateDistance(start, end)) < 2.0) {
        _driverRouteIndex = i;
        break;
      }
    }

    final remainingPoints = [
      _driverLocation!,
      ..._fullRoutePoints.sublist(_driverRouteIndex + 1),
    ];
    _remainingRoutePolyline = Polyline(
      points: remainingPoints,
      color: Colors.black,
      strokeWidth: 8,
      borderColor: Colors.white,
      borderStrokeWidth: 3,
    );

    setState(() {});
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

  void _fitMapToRoute(List<LatLng> points) {
    if (points.isEmpty) return;
    final bounds = LatLngBounds.fromPoints(points);
    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(60)),
    );
  }

  void safeSetState(VoidCallback fn) {
    if (!mounted) return;
    setState(fn);
  }

  void _safeMapMove(LatLng center, double zoom) {
    if (!_mapReady) return;
    _mapController.move(center, zoom);
  }

  @override
  Widget build(BuildContext context) {
    final polylines = <Polyline>[];
    if (_fullRoutePoints.isNotEmpty) {
      polylines.add(
        Polyline(
          points: _fullRoutePoints,
          strokeWidth: 6,
          color: Colors.black,
          borderColor: Colors.white,
          borderStrokeWidth: 2,
        ),
      );
    }
    if (_remainingRoutePolyline != null) {
      polylines.add(_remainingRoutePolyline!);
    }

    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.coordinates == []
                  ? LatLng(0.0, 0.0)
                  : LatLng(
                      widget.coordinates.first.lat,
                      widget.coordinates.first.lng,
                    ),
              initialZoom: widget.initialZoom ?? 13,
              onMapReady: () => safeSetState(() => _mapReady = true),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://api.nextbillion.io/maps/light/256/{z}/{x}/{y}@2x.png?key=${AppConstants.nextBillionKey}',
                tileProvider: NetworkTileProvider(),
              ),
              PolylineLayer(polylines: polylines),
              MarkerLayer(
                markers: widget.coordinates.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final point = entry.value;
                  Color color;
                  String label;
                  if (idx == 0) {
                    color = Colors.green;
                    label = '';
                  } else if (idx == widget.coordinates.length - 1) {
                    color = Colors.red;
                    label = '';
                  } else {
                    color = Colors.orange;
                    label = '${idx}';
                  }
                  return Marker(
                    point: LatLng(point.lat, point.lng),
                    width: 60,
                    height: 60,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }


}
