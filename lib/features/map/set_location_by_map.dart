import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/utils/custum_divider.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';

class SetLocationBYMapWidget extends ConsumerStatefulWidget {
  final String apiKey;
  final Function(PlaceSuggestion) onLocationPicked;
  final VoidCallback onCancel;

  const SetLocationBYMapWidget({
    super.key,
    required this.apiKey,
    required this.onLocationPicked,
    required this.onCancel,
  });

  @override
  ConsumerState<SetLocationBYMapWidget> createState() =>
      _SetLocationBYMapWidgetState();
}

class _SetLocationBYMapWidgetState
    extends ConsumerState<SetLocationBYMapWidget> {
  LatLng? _currentLocation;
  LatLng? _pickedLocation;
  late final MapController _mapController = MapController();
  String? _locationName;
  String? _locationAddress;
  String? _locationDistance;
  String? _locationAddress2;

  double _zoom = 15;

  final double _minSheetExtent = 0.15;
  final double _maxSheetExtent = 0.45;
  double _sheetExtent = 0.36;

  @override
  void initState() {
    super.initState();
    // Initialize current location once
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeLocation();
    });
  }

  Future<void> _initializeLocation() async {
    final container = ProviderScope.containerOf(context, listen: false);
    await container.read(locationProvider.notifier).updateCurrentLocation();
  }

  Future<void> _fetchLocationName(LatLng latLng) async {
    try {
      final locationString = await ref.read(
        addressFromLatLngProvider(latLng).future,
      );
      _locationAddress2 = locationString;
      final parts = locationString.split('|');
      print("===== Fetched location: $locationString");

      if (!mounted) return;
      setState(() {
        _locationName = parts.isNotEmpty ? parts[0] : "Selected Location";
        _locationAddress = parts.length > 1 ? parts[1] : "";
        _locationDistance = parts.length > 4 ? parts[4] : "0";
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locationName = "Selected Location";
        _locationAddress = "";
        _locationDistance = "0";
      });
    }
  }

  void _onMapDrag() {
    final center = _mapController.camera.center;
    setState(() => _pickedLocation = center);
    _fetchLocationName(center);
  }

  void _goToCurrentLocation() {
    if (_currentLocation != null) {
      _mapController.move(_currentLocation!, _zoom);
      _fetchLocationName(_currentLocation!);
      setState(() {
        _pickedLocation = _currentLocation;
      });
    }
  }

  Widget _currentLocationButton() {
    return GestureDetector(
      onTap: _goToCurrentLocation,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.black,
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(8),
        child: const Icon(
          Icons.my_location,
          color: Color(0xFFB6FF00),
          size: 28,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    ref.listen<AsyncValue<LocationState>>(locationProvider, (previous, next) {
      next.whenData((locState) {
        if (locState.position != null) {
          final newLoc = LatLng(
            locState.position!.latitude,
            locState.position!.longitude,
          );

          // Only update current location marker
          if (_currentLocation == null || _currentLocation != newLoc) {
            _currentLocation = newLoc;

            if (mounted) setState(() {}); // refresh the marker
          }
        }
      });
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // --- Map ---
          Positioned.fill(
            bottom: _sheetExtent * screenHeight,
            child: _currentLocation == null
                ? const Center(child: CircularProgressIndicator())
                : FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _pickedLocation ?? _currentLocation!,
                      initialZoom: _zoom,
                      onMapEvent: (event) {
                        if (event is MapEventMoveEnd) _onMapDrag();
                      },
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                      initialRotation: 0.0,
                    ),
                    children: [
                      TileLayer(
                        tileProvider: NetworkTileProvider(),
                        urlTemplate:
                            'https://api.nextbillion.io/maps/light/256/{z}/{x}/{y}@2x.png?key=${widget.apiKey}',
                      ),
                      MarkerLayer(
                        markers: [
                          if (_currentLocation != null)
                            Marker(
                              point: _currentLocation!,
                              width: 50,
                              height: 50,
                              alignment: Alignment.center,
                              child: Container(
                                margin: const EdgeInsets.only(top: 20),
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.5),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (_pickedLocation != null)
                            Marker(
                              point: _pickedLocation!,
                              width: 60,
                              height: 60,
                              alignment: Alignment.center,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned(
                                    bottom: 20,
                                    child: Image.asset(
                                      "assets/images/pin_markar.png",
                                      width: 40,
                                      height: 40,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
          ),

          // --- Current Location Button ---
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            bottom: (_sheetExtent * screenHeight) + 16,
            right: 24,
            child: _currentLocationButton(),
          ),

          // --- Draggable Bottom Sheet ---
          DraggableScrollableSheet(
            initialChildSize: _sheetExtent,
            minChildSize: _minSheetExtent,
            maxChildSize: _maxSheetExtent,
            builder: (context, scrollController) {
              return NotificationListener<DraggableScrollableNotification>(
                onNotification: (notification) {
                  setState(() => _sheetExtent = notification.extent);
                  return true;
                },
                child: Container(
                  padding: const EdgeInsets.only(top: 24, bottom: 32),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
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
                              style: AppStyles.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Drag the map to move the pin",
                              textAlign: TextAlign.center,
                              style: AppStyles.title,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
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
                                color: const Color(0xFFB6FF00),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _locationName ?? "",
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.search,
                                color: Colors.black,
                                size: 26,
                              ),
                              onPressed: widget.onCancel,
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
                            style: AppStyles.primaryButton,
                            onPressed: () {
                              print(
                                "===== Confirm location pressed $_locationName",
                              );
                              print(
                                "===== Confirm location pressed=_pickedLocation $_pickedLocation",
                              );

                              if (_pickedLocation != null) {
                                final parts = _locationAddress2!.split('|');
                                print(
                                  "===== Fetched location: $_locationAddress2",
                                );

                                if (!mounted) return;
                                setState(() {
                                  _locationName = parts.isNotEmpty
                                      ? parts[0]
                                      : "Selected Location";
                                  _locationAddress = parts.length > 1
                                      ? parts[1]
                                      : "";
                                  _locationDistance = parts.length > 4
                                      ? parts[4]
                                      : "0";
                                });
                                final pickedPlace = PlaceSuggestion(
                                  name: _locationName ?? "Selected Location",
                                  address: _locationAddress ?? "",
                                  distance: _locationDistance,
                                  latitude: _pickedLocation!.latitude,
                                  longitude: _pickedLocation!.longitude,
                                );
                                widget.onLocationPicked(pickedPlace);
                                print(
                                  "===== picked location: _locationAddress $_locationAddress",
                                );

                                print(
                                  "===== picked location: ${pickedPlace.address}",

                                  
                                );
                                ref
                                    .read(selectedLocationsProvider.notifier)
                                    .setPickup(pickedPlace);
                              }
                            },
                            child: const Text("Confirm Destination"),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
