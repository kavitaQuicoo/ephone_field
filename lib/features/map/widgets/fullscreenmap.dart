import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/features/map/widgets/add_stop_map.dart';

class FullScreenMapScreen extends StatefulWidget {
  final List<LatLng> coordinates;
  final LatLng currentLocation;

  const FullScreenMapScreen({
    super.key,
    required this.coordinates,
    required this.currentLocation,
  });

  @override
  State<FullScreenMapScreen> createState() => _FullScreenMapScreenState();
}

class _FullScreenMapScreenState extends State<FullScreenMapScreen> {
  final GlobalKey<RouteMapViewState> _mapKey = GlobalKey<RouteMapViewState>();
@override
void initState() {
  super.initState();

  WidgetsBinding.instance.addPostFrameCallback((_) {
    _mapKey.currentState?.fitOrZoomRoute();
  });
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          RouteMapView(
            key: _mapKey,
            coordinates: widget.coordinates,
            currentLocation: widget.currentLocation,
            height: double.infinity,
            polylineColor: Colors.black,
            polylineWidth: 5.5,
          ),

          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 10,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // Fit route button
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              shape: const CircleBorder(),
              mini: true, // makes it small
              backgroundColor: Colors.black,
              onPressed: () {
                _mapKey.currentState?.fitOrZoomRoute();
              },
              child: const Icon(
                Icons.center_focus_strong,
                color: Colors.lightGreenAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
