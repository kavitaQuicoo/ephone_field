import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:quicoo_driver_app/core/utils/custum_divider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/place_suggestion_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';

class SetLocationBYMapWidget extends StatefulWidget {
  final String apiKey;
  final Function(PlaceSuggestion) onLocationPicked;

  const SetLocationBYMapWidget({
    super.key,
    required this.apiKey,
    required this.onLocationPicked,
  });

  @override
  State<SetLocationBYMapWidget> createState() => _SetLocationBYMapWidgetState();
}

class _SetLocationBYMapWidgetState extends State<SetLocationBYMapWidget> {
  LatLng? _currentLocation;
  LatLng? _pickedLocation;
  late final MapController _mapController = MapController();

  bool _showNorthUp = true;
  bool _secureMode = false;
  String? _locationName;
  String? _locationAddress;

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
    }
    _fetchLocationName(_currentLocation!);
  }

  @override
  void dispose() {
    // Cancel any async operations or listeners here if needed
    super.dispose();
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
        _locationAddress = parts.length > 1 ? parts[1] : "";
      });
    } catch (_) {
      setState(() {
        _locationName = "Selected Location";
        _locationAddress = "";
      });
    }
  }

  void _onLocationPicked(LatLng latLng) async {
    if (!mounted) return;
    setState(() => _pickedLocation = latLng);
    await _fetchLocationName(latLng);
    _mapController.move(latLng, _mapController.camera.zoom);
  }

  @override
  Widget build(BuildContext context) {
    final mapHeight = MediaQuery.of(context).size.height;
    final markerTop = (mapHeight * 0.5) - 100;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Map
          _currentLocation == null
              ? const Center(child: CircularProgressIndicator())
              : FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _pickedLocation ?? _currentLocation!,
                    initialZoom: 15,
                    onTap: (tapPos, latlng) {
                      _onLocationPicked(latlng);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://api.nextbillion.io/maps/light/256/15/29577/20105@2x.png?key=${widget.apiKey}",
                      minZoom: 0,
                      maxZoom: 20,
                    ),
                  ],
                ),
          // Back Button (top left, circular)
          // Positioned(
          //   top: 48,
          //   left: 16,
          //   child: CircleAvatar(
          //     backgroundColor: Colors.white,
          //     radius: 28,
          //     child: IconButton(
          //       icon: const Icon(
          //         Icons.arrow_back,
          //         color: Colors.black,
          //         size: 32,
          //       ),
          //       onPressed: () => Navigator.of(context).pop(),
          //     ),
          //   ),
          // ),
          // Marker fixed at center
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.location_pin, color: Colors.black, size: 44),
                    Positioned(
                      top: 8,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Color(0xFFB6FF00),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_locationName != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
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
                      _locationName!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Bottom Sheet
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.only(
                top: 24,
                left: 0, // <-- Remove left padding
                right: 0, // <-- Remove right padding
                bottom: 32,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 12,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        Text(
                          "Set your destination",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'SF UI Display',
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.normal,
                            fontSize: 19,
                            height: 1.4,
                            letterSpacing: 0.0,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Drag the map to move the pin",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'SF UI Display',
                            fontWeight: FontWeight.w500,
                            fontStyle: FontStyle.normal,
                            fontSize: 16,
                            height: 1.25,
                            letterSpacing: 0.0,
                            color: Color(0xFF6A6A6A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Full width divider
                  Container(width: double.infinity, child: CustomDivider()),
                  const SizedBox(height: 24),

                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.grey.shade400,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(32),
                      color: Colors.white,
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Color(0xFFB6FF00),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _locationName ?? "",
                            style: TextStyle(
                              fontFamily: 'SF UI Display',
                              fontWeight: FontWeight.w500,
                              fontStyle: FontStyle.normal,
                              fontSize: 19,
                              height: 1.4,
                              letterSpacing: 0.0,
                              color: Colors.black,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.search,
                            color: Colors.black,
                            size: 26,
                          ),
                          onPressed: () {
                            // TODO: Implement search
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Color(0xFFB6FF00),
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          if (_pickedLocation != null) {
                            final pickedPlace = PlaceSuggestion(
                              name: _locationName ?? "Selected Location",
                              address: _locationAddress ?? "",
                              distance: "0",
                              latitude: _pickedLocation!.latitude,
                              longitude: _pickedLocation!.longitude,
                              placeId: "manual-pick",
                              highlights: null,
                            );
                            widget.onLocationPicked(pickedPlace);
                          }
                        },
                        child: const Text(
                          "Confirm Destination",
                          style: TextStyle(
                            fontFamily: 'SF UI Display',
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.normal,
                            fontSize: 19,
                            height: 1.4,
                            letterSpacing: 0.0,
                            color: Color(0xFFBFFA39),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
