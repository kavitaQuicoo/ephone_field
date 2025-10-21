import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/utils/custum_divider.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_options_selector.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';

class NbPickLocationWidget extends ConsumerStatefulWidget {
  final String apiKey;

  const NbPickLocationWidget({super.key, required this.apiKey});

  @override
  ConsumerState<NbPickLocationWidget> createState() =>
      _NbPickLocationWidgetState();
}

class _NbPickLocationWidgetState extends ConsumerState<NbPickLocationWidget> {
  LatLng? _currentLocation;
  LatLng? _pickedLocation;
  late final MapController _mapController = MapController();
  double _zoom = 15.0;
  double _bottomSheetExtent = 0.58;
  bool _mapReady = false;
  bool _showConfirmSheet = false;
  String? _locationName;
  String? _locationAddress;
  String? _locationString2;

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

  void _onMapReady() {
    _mapReady = true;
    if (_currentLocation != null) _moveTo(_currentLocation!, _zoom);
  }

  void _onMapDrag() {
    if (!_mapReady) return;
    final center = _mapController.camera.center;
    _pickedLocation = center;
    _fetchLocationName(center);
    setState(() => _showConfirmSheet = true);
  }

  void _moveTo(LatLng target, double zoom) {
    if (!_mapReady || !mounted) return;
    _zoom = zoom;
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted && _mapReady) _mapController.move(target, zoom);
    });
  }

  void _goToCurrentLocation() {
    if (_currentLocation != null && _mapReady) {
      setState(() {
        _pickedLocation = _currentLocation;
      });
      _moveTo(_currentLocation!, _zoom);
    }
  }

  void _onLocationPicked(LatLng latLng) {
    _pickedLocation = latLng;

    _fetchLocationName(latLng);
    _moveTo(latLng, _zoom);
    setState(() => _showConfirmSheet = true);
  }

  Future<void> _fetchLocationName(LatLng latLng) async {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      final locationString = await container.read(
        addressFromLatLngProvider(latLng).future,
      );

      if (!mounted) return;

      print("===locationString===$locationString");

      final parts = locationString.split('|');
      print("===parts===$parts");
      _locationName = parts.isNotEmpty ? parts[0] : "Selected Location";
      _locationAddress = parts.length > 1 ? parts[1] : "";
      print("===new address===${_locationAddress}");
      _locationString2 = locationString;
      setState(() {});
    } catch (_) {
      if (!mounted) return;
      _locationName = "Selected Location";
      _locationAddress = "";
      setState(() {});
    }
  }

  Widget _zoomButton(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: const BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
      ),
      padding: const EdgeInsets.all(8),
      child: Icon(icon, color: const Color(0xFFB6FF00), size: 28),
    ),
  );

  double get _activeSheetHeight =>
      _showConfirmSheet ? 0.40 : _bottomSheetExtent;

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

            _pickedLocation = newLoc;
            _fetchLocationName(
              previous?.value?.position != locState.position
                  ? newLoc
                  : _pickedLocation!,
            );

            if (mounted) setState(() {}); // refresh the marker
          }
        }
      });
    });

    return SafeArea(
      child: Stack(
        children: [
          // Map
          Positioned.fill(
            bottom: _activeSheetHeight * screenHeight,
            child: _currentLocation == null
                ? const Center(child: CircularProgressIndicator())
                : FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _currentLocation!,
                      initialZoom: _zoom,
                      onMapEvent: (event) {
                        if (event is MapEventMoveEnd) _onMapDrag();
                      },
                      onMapReady: _onMapReady,
                      onTap: (tap, latLng) => _onLocationPicked(latLng),
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                      initialRotation: 0.0,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://api.nextbillion.io/maps/light/256/{z}/{x}/{y}@2x.png?key=${widget.apiKey}',
                        tileProvider: NetworkTileProvider(),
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

          // Back button
          Positioned(
            top: 10,
            left: 26,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  if (_showConfirmSheet) {
                    setState(() => _showConfirmSheet = false);
                  } else {
                    GoRouter.of(
                      context,
                    ).go(AppRoutes.dashboard.withLeadingSlash());
                  }
                },
              ),
            ),
          ),

          // Current location button
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            bottom: 16 + (_activeSheetHeight * screenHeight),
            right: 24,
            child: _zoomButton(Icons.my_location, _goToCurrentLocation),
          ),

          // Bottom sheet
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            bottom: 0,
            left: 0,
            right: 0,
            height: _activeSheetHeight * screenHeight,
            child: _showConfirmSheet
                ? _buildConfirmSheet()
                : _buildMainSheetScrollable(),
          ),
        ],
      ),
    );
  }

  // Scrollable main sheet with same active height
  Widget _buildMainSheetScrollable() {
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: _activeSheetHeight * screenHeight, // match confirm sheet
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Book a Ride",
              style: AppStyles.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 3),
            Text(
              "Select Your Destination",
              style: AppStyles.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            const RideOptionsSelector(),
            const SizedBox(height: 24),
            TextFormField(
              onTap: () {
                if (_currentLocation != null) {
                  print("===${_locationString2}=");
                  context.push(
                    AppRoutes.rideBookScreen.withLeadingSlash(),
                    extra: _locationString2,
                  );
                }
              },
              readOnly: true,
              decoration: const InputDecoration(hintText: 'Where to?'),
            ),
            const SizedBox(height: 16),
            _buildPromoBanner("assets/bookRide/banner1.png"),
            const SizedBox(height: 20),
            _buildPromoBanner("assets/bookRide/banner2.png"),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmSheet() {
    final screenHeight = MediaQuery.of(context).size.height;
    final sheetHeight = screenHeight * 0.45; // same as your initialChildSize

    return Container(
      height: sheetHeight,
      padding: const EdgeInsets.only(top: 24, bottom: 22),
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
            width:
                double.infinity, // make container take full width of the sheet
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400, width: 1.5),
              borderRadius: BorderRadius.circular(32),
              color: Colors.white,
            ),
            child: Text(
              _locationName ?? "",
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: AppStyles.primaryButton,
                onPressed: () {
                  if (_pickedLocation != null) {
                    final pickedPlace = PlaceSuggestion(
                      name: _locationName ?? "Selected Location",
                      address: _locationAddress ?? "",
                      distance: '0.0',
                      latitude: _pickedLocation!.latitude,
                      longitude: _pickedLocation!.longitude,
                    );

                    print(
                      '✅ Confirmed pickup: ${pickedPlace.address} (${pickedPlace.latitude}, ${pickedPlace.longitude})',
                    );

                    ref
                        .read(selectedLocationsProvider.notifier)
                        .setPickup(pickedPlace);

                    setState(() {
                      _showConfirmSheet = false;
                    });
                  }
                },
                child: const Text("Confirm Destination"),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner(String imagePath) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(width: double.infinity, imagePath, fit: BoxFit.cover),
    );
  }
}
