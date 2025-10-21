import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/features/map/utils/route_marker_layer.dart';
import 'package:quicoo_driver_app/service/remote_data/next_billion_api.dart';

class RouteMapView extends StatefulWidget {
  final List<LatLng> coordinates;
  final LatLng? currentLocation;
  final double height;
  final Color polylineColor;
  final double polylineWidth;

  const RouteMapView({
    super.key,
    required this.coordinates,
    this.currentLocation,
    this.height = 350,
    this.polylineColor = Colors.black,
    this.polylineWidth = 5.5,
  });

  @override
  RouteMapViewState createState() => RouteMapViewState();
}

class RouteMapViewState extends State<RouteMapView> {
  final MapController mapController = MapController();
  List<LatLng> _routePoints = [];
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    if (widget.coordinates.length >= 2) {
      _fetchRoute();
      if (mounted) {
        setState(() {});
        fitOrZoomRoute(); // auto center after points are ready
      }
    }
  }

  Future<void> _fetchRoute() async {
    try {
      final api = NextBillionApi();
      final from = widget.coordinates.first;
      final to = widget.coordinates.last;
      final waypoints = widget.coordinates.length > 2
          ? widget.coordinates.sublist(1, widget.coordinates.length - 1)
          : [];

      final response = await api.fetchNavigationRoutes(
        origin: "${from.latitude},${from.longitude}",
        destination: "${to.latitude},${to.longitude}",
        waypoints: waypoints
            .map((e) => "${e.latitude},${e.longitude}")
            .toList(),
      );

      if (!response.isSuccess || response.data == null) return;

      _routePoints.clear();
      for (var route in response.data!.routes!) {
        if (route.geometry != null && route.geometry!.isNotEmpty) {
          _routePoints.addAll(_decodePolyline(route.geometry!));
        }
      }
      if (mounted) setState(() {});
    } catch (_) {}
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0, lat = 0, lng = 0;

    while (index < encoded.length) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      poly.add(LatLng(lat / 1e6, lng / 1e6));
    }
    return poly;
  }

  /// Move map center
  void moveToCenter() {
    if (_routePoints.isEmpty) return;
    final first = _routePoints.first;
    mapController.move(first, mapController.camera.zoom ?? 13);
  }

  /// Simple zoom in
  void zoomIn() {
    mapController.move(
      mapController.camera.center ?? LatLng(0, 0),
      (mapController.camera.zoom ?? 13) + 1,
    );
  }

  /// Simple zoom out
  void zoomOut() {
    mapController.move(
      mapController.camera.center ?? LatLng(0, 0),
      (mapController.camera.zoom ?? 13) - 1,
    );
  }

  void fitOrZoomRoute() {
    if (_routePoints.isEmpty) return;

    double minLat = _routePoints.map((p) => p.latitude).reduce(min);
    double maxLat = _routePoints.map((p) => p.latitude).reduce(max);
    double minLng = _routePoints.map((p) => p.longitude).reduce(min);
    double maxLng = _routePoints.map((p) => p.longitude).reduce(max);

    final center = LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2);

    // Calculate span for zoom
    final latSpan = (maxLat - minLat) * 1.2; // add some padding
    final lngSpan = (maxLng - minLng) * 1.2;
    final maxSpan = max(latSpan.abs(), lngSpan.abs());

    final targetZoom = _zoomForSpan(maxSpan);

    // If already centered, zoom out slightly
    final currentCenter = mapController.camera.center;
    final distance = Distance().as(LengthUnit.Kilometer, center, currentCenter);
    if (distance < 0.05) {
      mapController.move(center, (mapController.camera.zoom ?? targetZoom) - 1);
    } else {
      mapController.move(center, targetZoom);
    }
  }

  double _zoomForSpan(double span) {
    if (span < 0.002) return 17;
    if (span < 0.01) return 15.5;
    if (span < 0.025) return 14;
    if (span < 0.06) return 13;
    if (span < 0.15) return 12;
    if (span < 0.5) return 10.5;
    if (span < 1.5) return 9;
    if (span < 3.0) return 7.5;
    if (span < 8.0) return 6;
    return 5;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: FlutterMap(
        mapController: mapController,
        options: MapOptions(
          initialCenter: widget.coordinates.isNotEmpty
              ? widget.coordinates.first
              : LatLng(0, 0),
          initialZoom: 13,
          onMapReady: () => setState(() => _mapReady = true),
        ),
        children: [
          TileLayer(
            urlTemplate:
                'https://api.nextbillion.io/maps/light/256/{z}/{x}/{y}@2x.png?key=${AppConstants.nextBillionKey}',
            tileProvider: NetworkTileProvider(),
          ),
          if (_routePoints.isNotEmpty)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: _routePoints,
                  strokeWidth: widget.polylineWidth,
                  color: widget.polylineColor,
                ),
              ],
            ),
          RouteMarkerLayer(
            coordinates: widget.coordinates,
            currentLocation: widget.currentLocation,
          ),
        ],
      ),
    );
  }
}
