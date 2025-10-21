import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class RoutePolylineLayer extends StatelessWidget {
  final List<LatLng> fullRoutePoints;
  final Polyline? remainingPolyline;

  const RoutePolylineLayer({
    Key? key,
    required this.fullRoutePoints,
    this.remainingPolyline,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final polylines = <Polyline>[];

    if (fullRoutePoints.isNotEmpty) {
      polylines.add(
        Polyline(
          points: fullRoutePoints,
          strokeWidth: 6,
          color: Colors.black,
          borderColor: Colors.white,
          borderStrokeWidth: 2,
        ),
      );
    }

    if (remainingPolyline != null) {
      polylines.add(remainingPolyline!);
    }

    return PolylineLayer(polylines: polylines);
  }
}
