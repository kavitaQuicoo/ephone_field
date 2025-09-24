import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart' hide State;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';

// App imports
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_stop_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/services/ride_date_time_sheet.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_options_selector.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/place_suggestion_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/map/set_location_by_map.dart';

import 'package:sizer/sizer.dart';

class RideBookingScreen extends ConsumerStatefulWidget {
  final String? pickupLocation;
  const RideBookingScreen({super.key, this.pickupLocation});

  @override
  ConsumerState<RideBookingScreen> createState() => _RideBookingScreenState();
}

class _RideBookingScreenState extends ConsumerState<RideBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final pickupController = TextEditingController();
  final destinationController = TextEditingController();
  final _destinationFocusNode = FocusNode();
  Timer? _debounceTimer;
  String selected = "Ride Now";

  PlaceSuggestion? selectedPickupLocation;
  PlaceSuggestion? selectedDestLocation;
  bool setlocationByMap = false;

  bool _showPickupSuggestions = false;
  bool _showDestinationSuggestions = false;

  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    // Request location permission and get location via provider
    Future.microtask(() async {
      await ref.read(locationProvider.notifier).requestPermission();
      await ref.read(locationProvider.notifier).getCurrentLocation();
      final locState = ref.read(locationProvider);

      setState(() {
        _currentLocation = locState.position != null
            ? LatLng(locState.position!.latitude, locState.position!.longitude)
            : null;
      });

      // Only set selectedPickupLocation if locationName and locationAddress are not null
      if (locState.locationName != null && locState.locationAddress != null && locState.position != null) {
        selectedPickupLocation = PlaceSuggestion(
          name: locState.locationName!,
          address: locState.locationAddress!,
          latitude: locState.position!.latitude,
          longitude: locState.position!.longitude,
          distance: '0',
        );
        _selectPickupLocation(selectedPickupLocation!);
      }
    });

    // Pre-fill pickup location if available
    if (widget.pickupLocation != null) {
      final parts = widget.pickupLocation!.split('|');
      if (parts.isNotEmpty) {
        pickupController.text = parts[0];

        if (parts.length > 2) {
          final latLng = parts[2].split(',');
          if (latLng.length == 2) {
            final lat = double.tryParse(latLng[0]);
            final lng = double.tryParse(latLng[1]);
            if (lat != null && lng != null) {
              _currentLocation = LatLng(lat, lng);
            }
          }
        }
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_destinationFocusNode);
    });
  }

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  // Filter locations for pickup field
  void _filterPickupLocations(String value) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (value.length >= 3) {
        setState(() {
          _showPickupSuggestions = true;
        });
      }
    });
  }

  // Filter locations for destination field
  void _filterDestinationLocations(String value) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (value.length >= 3) {
        setState(() {
          _showPickupSuggestions = false;
          _showDestinationSuggestions = true;
        });
      }
    });
  }

  // Select a suggestion for pickup
  void _selectPickupLocation(PlaceSuggestion suggestion) {
    setState(() {
      pickupController.text = suggestion.name;
      selectedPickupLocation = suggestion;
      _showPickupSuggestions = false;
    });

    // Store in provider
    ref.read(selectedLocationsProvider.notifier).setPickup(suggestion);

    // Check if both fields have content and navigate
    if (destinationController.text.isNotEmpty) {
      _navigateToChooseRideScreen();
    }
  }

  // Select a suggestion for destination
  void _selectDestinationLocation(PlaceSuggestion suggestion) {
    setState(() {
      destinationController.text = suggestion.name;
      selectedDestLocation = suggestion;
      _showDestinationSuggestions = false;
    });

    // Store in provider
    ref.read(selectedLocationsProvider.notifier).setDestination(suggestion);

    // Check if both fields have content and navigate
    if (pickupController.text.isNotEmpty) {
      // _navigateToChooseRideScreen();
    }
  }

  // Navigate to choose ride screen
  void _navigateToChooseRideScreen() async {
    final locationsState = ref.read(selectedLocationsProvider);
   

    if (locationsState.pickup == null || locationsState.destination == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select both pickup and destination locations"),
        ),
      );
      return;
    }

    final rideOptions = ref.read(rideOptionsProvider);

    if (rideOptions.selectedRideTime == "For Later") {
      // Show date time picker for scheduled rides
      final confirmed = await RideDateTimeSheet.show(context, ref);
      if (!confirmed) return; // Don't navigate if user cancels
    }

    // Get coordinates from provider
    final coordinates = locationsState.allCoordinates;


    // Small delay to allow the UI to update
    Future.delayed(const Duration(milliseconds: 300), () {
      context.push(
        AppRoutes.chooseRideScreen.withLeadingSlash(),
        extra: coordinates,
      );
    });
  }

  Widget _buildSuggestions() {
    if (!_showDestinationSuggestions && !_showPickupSuggestions) {
      return _buildRecentLocations();
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      constraints: const BoxConstraints(maxHeight: 300),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "Suggestions",
              style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Colors.black,
              ),
            ),
          ),
          SizedBox(height: 12),
          Expanded(
            child: _SuggestionsList(
              controller: _showPickupSuggestions
                  ? pickupController
                  : destinationController,
              onSelect: _showPickupSuggestions
                  ? _selectPickupLocation
                  : _selectDestinationLocation,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentLocations() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Recent Locations",
              style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w600,
                fontSize: 16,
                height: 1.0,
                color: Colors.black,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        _RecentLocationTile(
          title: "Circular Quay",
          subtitle: "30 Pitt Street, Sydney Harbour Marriott, 2000",
          distance: "12 Km",
        ),
        _RecentLocationTile(
          title: "Adelaide Oval",
          subtitle: "War Memorial Dr, North Adelaide",
          distance: "5.5 Km",
        ),
        _RecentLocationTile(
          title: "Semaphore Beach",
          subtitle: "Esplanade, Semaphore, SA, 5019",
          distance: "13 Km",
        ),

        // Add Set Location by Map option
        ListTile(
          visualDensity: VisualDensity.compact,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: Color(0XFFE9E9E9),
            child: SvgPicture.asset("assets/svg/map-pin1.svg"),
          ),
          title: Text(
            "Pin your location on the map",
            style: const TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Colors.black,
            ),
          ),
        

          onTap: () async {
            setState(() {
              setlocationByMap = true;
            });
            // // Show real map for picking location
            // final pickedLocation = await Navigator.push(
            //   context,
            //   MaterialPageRoute(
            //     builder: (context) => SetLocationBYMapWidget(
            //       apiKey: AppConstants.nextBillionKey,
            //       onLocationPicked: (PlaceSuggestion latLng) {
            //         ref
            //             .read(selectedLocationsProvider.notifier)
            //             .setPickup(latLng);

            //         setState(() {
            //           _currentLocation = LatLng(
            //             latLng.latitude!,
            //             latLng.longitude!,
            //           );
            //           pickupController.text = "${latLng.name}";
            //         });
            //       },
            //     ),
            //   ),
            // );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: SetLocationBYMapWidget(
              apiKey: AppConstants.nextBillionKey,
              onLocationPicked: (PlaceSuggestion latLng) {
                ref.read(selectedLocationsProvider.notifier).setPickup(latLng);

                setState(() {
                  _currentLocation = LatLng(
                    latLng.latitude!,
                    latLng.longitude!,
                  );
                  pickupController.text = "${latLng.name}";
                  setlocationByMap = false;
                });
              },
            ),
          ),
          if (setlocationByMap)
            Positioned(
              top: 32,
              left: 18,
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () {
                    setState(() {
                      setlocationByMap = false;
                    });
                  },
                ),
              ),
            ),
          if (!setlocationByMap)
            DraggableScrollableSheet(
              initialChildSize: 0.9,
              minChildSize: 0.2,
              maxChildSize: 0.95,
              expand: true,
              builder: (context, scrollController) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      controller: scrollController,
                      children: [
                        // Drag handle
                        Center(
                          child: Container(
                            width: 40,
                            height: 5,
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),

                        // Header with Back Arrow + Title
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.arrow_back,
                                color: Colors.black,
                              ),
                              onPressed: () =>
                                  Navigator.pop(context), // or custom action
                            ),
                            Expanded(
                              child: Text(
                                "Book a Ride",
                                style: AppStyles.titleLarge,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(width: 48),
                          ],
                        ),
                        const SizedBox(height: 12),

                        const RideOptionsSelector(),

                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: pickupController,
                                validator: (value) => value?.isEmpty ?? true
                                    ? "Please enter pickup"
                                    : null,
                                onTap: () {
                                  setState(() {
                                    _showPickupSuggestions =
                                        pickupController.text.isNotEmpty;
                                    _showDestinationSuggestions = false;
                                  });
                                },
                                onChanged: _filterPickupLocations,
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 16,
                                  ),
                                  hintText: "Pickup Location",
                                  prefixIcon: Padding(
                                    padding: const EdgeInsets.only(
                                      left: 24,
                                      right: 8,
                                    ), // 👈 extra left spacing
                                    child: Container(
                                      height: 10,
                                      width: 10,
                                      decoration: const BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  prefixIconConstraints: const BoxConstraints(
                                    minWidth: 30, // 👈 enough width for spacing
                                    minHeight: 30,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 45),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: destinationController,
                                focusNode: _destinationFocusNode,
                                validator: (value) => value?.isEmpty ?? true
                                    ? "Please enter destination"
                                    : null,
                                onTap: () {
                                  setState(() {
                                    _showDestinationSuggestions =
                                        destinationController.text.isNotEmpty;
                                    _showPickupSuggestions = false;
                                  });
                                },
                                onChanged: _filterDestinationLocations,
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 16,
                                  ),
                                  hintText: "Where to?",
                                  prefixIcon: Padding(
                                    padding: const EdgeInsets.only(
                                      left: 24,
                                      right: 8,
                                    ),
                                    child: Container(
                                      height: 10,
                                      width: 10,
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  prefixIconConstraints: const BoxConstraints(
                                    minWidth: 30,
                                    minHeight: 30,
                                  ),

                                  // Add suffix icon for clear/close
                                ),
                              ),
                            ),
                            destinationController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.black54,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        destinationController.clear();
                                        selectedDestLocation = null;
                                        _showDestinationSuggestions = false;
                                      });
                                    },
                                  )
                                : SizedBox(width: 45),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Add Stops button
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () {
                              if (selectedPickupLocation == null ||
                                  selectedDestLocation == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please select both pickup and destination locations",
                                    ),
                                  ),
                                );
                                return;
                              }

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddStopsScreen(),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                SizedBox(width: 10),

                                SvgPicture.asset(
                                  AppSvgs.addStop,
                                  width: 5.w,
                                  height: 5.w,
                                ),
                                SizedBox(width: 10),

                                Text(
                                  "Add Stops",
                                  style: TextStyle(
                                    fontFamily: "SF UI Display",
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15,
                                    color: Color(0xFF212121),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        Wrap(
                          children: [
                            OptionButton(
                              icon: AppSvgs.home,
                              label: "Home",
                              isSelected: true,
                              arrowDirection: OptionArrowDirection.forward,
                              onPressed: () {},
                            ),
                            OptionButton(
                              icon: AppSvgs.work,
                              label: "Work",
                              isSelected: true,
                              arrowDirection: OptionArrowDirection.forward,
                              onPressed: () {},
                            ),
                            OptionButton(
                              icon: AppSvgs.star,
                              label: "Favourite",
                              isSelected: true,
                              arrowDirection: OptionArrowDirection.forward,
                              onPressed: () {},
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Suggestions or Recent Locations
                        _buildSuggestions(),

                        const SizedBox(height: 20),

                        // Continue button
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _navigateToChooseRideScreen,
                          child: const Text(
                            "Continue",
                            style: TextStyle(fontSize: 16, color: Colors.white),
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

// Fixing the _RecentLocationTile widget that has jumbled code
class _RecentLocationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String distance;

  const _RecentLocationTile({
    required this.title,
    required this.subtitle,
    required this.distance,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: Color(0XFFE9E9E9),
            child: Padding(
              padding: const EdgeInsets.all(2.0),
              child: SvgPicture.asset(AppSvgs.location),
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500,
              fontSize: 14,
              height: 17 / 14,
              letterSpacing: 0.0,
              color: Colors.black,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500,
              fontSize: 12,
              height: 17 / 12,
              letterSpacing: 0.0,
              color: Colors.black54,
            ),
          ),
          trailing: Text(
            distance,
            style: const TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500,
              fontSize: 12,
              height: 17 / 12,
              letterSpacing: 0.0,
              color: Colors.black54,
            ),
          ),
          dense: true,
          visualDensity: VisualDensity.compact,
        ),
        const Divider(
          height: 1,
          thickness: 0.8,
          color: Color(0xFFE0E0E0),
          indent: 50,
          endIndent: 12,
        ),
      ],
    );
  }
}

// Suggestions list widget
class _SuggestionsList extends ConsumerWidget {
  final TextEditingController controller;
  final Function(PlaceSuggestion) onSelect;

  const _SuggestionsList({required this.controller, required this.onSelect});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestionsAsync = ref.watch(
      placeSuggestionProvider(controller.text),
    );

    return suggestionsAsync.when(
      data: (suggestions) => ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const Divider(
          height: 0.2,
          thickness: 0.8,
          color: Color(0xFFE0E0E0),
          indent: 50,
          endIndent: 12,
        ),
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            leading: CircleAvatar(
              radius: 20,
              backgroundColor: Color(0XFFE9E9E9),
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: SvgPicture.asset(AppSvgs.location),
              ),
            ),
            title: Text(
              suggestion.name,
              style: const TextStyle(
                fontFamily: "SF UI Display",
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Colors.black,
              ),
            ),
            subtitle: Text(
              suggestion.address,
              style: const TextStyle(
                fontFamily: "SF UI Display",
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
            trailing: Text(
              "${double.parse("${suggestion.distance}") / 1000}Km",
              style: const TextStyle(
                fontFamily: "SF UI Display",
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
            onTap: () => onSelect(suggestion),
          );
        },
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          Center(child: Text('Error loading suggestions: $error')),
    );
  }
}
