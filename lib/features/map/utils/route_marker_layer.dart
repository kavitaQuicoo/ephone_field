import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/features/map/utils/location_marker_widget.dart';

class RouteMarkerLayer extends StatelessWidget {
  final List<LatLng> coordinates;
  final LatLng? currentLocation;

  const RouteMarkerLayer({
    Key? key,
    required this.coordinates,
    this.currentLocation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];

    for (int i = 0; i < coordinates.length; i++) {
      final point = coordinates[i];
      Color color;
      Color borderColor;

      if (i == 0) {
        color = Colors.black;
        borderColor = Colors.white;
      } else if (i == coordinates.length - 1) {
        color = Colors.red;
        borderColor = Colors.black;
      } else {
        color = Colors.orange;
        borderColor = Colors.white;
      }

      markers.add(
        Marker(
          point: point,
          width: 50,
          height: 50,
          child: LocationMarkerWidget(
            color: color,
            borderColor: borderColor,
            label: i == 0 || i == coordinates.length - 1 ? '' : '$i',
          ),
        ),
      );
    }

    if (currentLocation != null) {
      markers.add(
        Marker(
          point: currentLocation!,
          width: 50,
          height: 50,
          child: LocationMarkerWidget(
            color: Colors.black,
            borderColor: Colors.white,
            label: '',
          ),
        ),
      );
    }

    return MarkerLayer(markers: markers);
  }
}
