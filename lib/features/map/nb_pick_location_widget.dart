import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';

class NbPickLocationWidget extends StatefulWidget {
  final String apiKey;
  final Function(LatLng) onLocationPicked;

  const NbPickLocationWidget({
    super.key,
    required this.apiKey,
    required this.onLocationPicked,
  });

  @override
  State<NbPickLocationWidget> createState() => _NbPickLocationWidgetState();
}

class _NbPickLocationWidgetState extends State<NbPickLocationWidget> {
  LatLng? _currentLocation;
  LatLng? _pickedLocation;
  late final MapController _mapController = MapController();

  bool _showNorthUp = true;
  bool _secureMode = false;
  String? _locationName;

  void _toggleCompass() {
    setState(() {
      _showNorthUp = !_showNorthUp;
      _mapController.rotate(_showNorthUp ? 0 : 90); // 90 is just for demo
    });
  }

  void _toggleSecurity() {
    setState(() {
      _secureMode = !_secureMode;
      // Example: show a dialog or overlay for security mode
      if (_secureMode) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Security mode enabled')));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Security mode disabled')));
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _getCurrentLocationWithProvider();
  }

  Future<void> _getCurrentLocationWithProvider() async {
    final container = ProviderScope.containerOf(context, listen: false);
    await container.read(locationProvider.notifier).getCurrentLocation();
    final locState = container.read(locationProvider);
    if (locState.position != null) {
      setState(() {
        _currentLocation = LatLng(
          locState.position!.latitude,
          locState.position!.longitude,
        );
      });

      _fetchLocationName(_currentLocation!);
    }
  }

  Future<void> _fetchLocationName(LatLng latLng) async {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      final locationString = await container.read(
        addressFromLatLngProvider(latLng).future,
      );
      final parts = locationString.split('|');
      setState(() {
        _locationName = parts.isNotEmpty ? parts[0] : "Selected Location";
        // You can also set address if needed:
        // _locationAddress = parts.length > 1 ? parts[1] : "";
      });
    } catch (_) {
      setState(() {
        _locationName = "Selected Location";
      });
    }
  }

  void _onLocationPicked(LatLng latLng) async {
    setState(() => _pickedLocation = latLng);
    widget.onLocationPicked(latLng);
    await _fetchLocationName(latLng);
    _mapController.move(latLng, _mapController.camera.zoom);
  }

  void _safeMapMove(LatLng center, double zoom) {
    if (!mounted) return;
    _mapController.move(center, zoom);
  }

  @override
  Widget build(BuildContext context) {
    final mapHeight = MediaQuery.of(context).size.height;
    final markerTop =
        (mapHeight * 0.2) - 60; // 20% from top, 60 is half marker height

    return Stack(
      children: [
        _currentLocation == null
            ? const Center(child: CircularProgressIndicator())
            : FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _pickedLocation ?? _currentLocation!,
                  onTap: (tapPos, latlng) {
                    _onLocationPicked(latlng);
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://api.nextbillion.io/maps/light/256/{z}/{x}/{y}@2x.png?key=${widget.apiKey}',
                  ),

                  // Remove MarkerLayer, use only the Positioned marker
                ],
              ),
        // Marker fixed at top center (above bottom sheet)
        Positioned(
          top: markerTop,
          left:
              MediaQuery.of(context).size.width / 2 -
              80, // 80 is half marker width
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/svg/current_location.svg',
                  width: 40,
                  height: 40,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  _locationName ?? "Loading...",
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        // Compass Icon (top right)
        Positioned(
          top: 280,
          right: 18,
          child: InkWell(
            onTap: () => _safeMapMove(_currentLocation!, 13),

            child: SvgPicture.asset(
              'assets/svg/location_camera.svg',
              width: 28,
              height: 28,
            ),
          ),
        ),
        // Security Icon (below compass)
        Positioned(
          top: 280,
          left: 18,
          child: SvgPicture.asset(
            'assets/svg/security.svg',
            width: 28,
            height: 28,
          ),
        ),
        // Zoom In Button
        Positioned(
          bottom: 100,
          left: 24,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black, // new green background
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(8),
            child: Icon(Icons.zoom_in, color: Color(0xFFB6FF00), size: 28),
          ),
        ),
        // Zoom Out Button
        Positioned(
          bottom: 40,
          left: 24,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black, // new green background
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(8),
            child: Icon(Icons.zoom_out, color: Color(0xFFB6FF00), size: 28),
          ),
        ),
      ],
    );
  }
}
