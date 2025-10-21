import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart' hide State;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/helpers/formated_distance_utils.dart.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/utils/custum_divider.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_stop_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/services/ride_date_time_sheet.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_options_selector.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/place_suggestion_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/map/set_location_by_map.dart';
import 'package:quicoo_driver_app/service/local_data/recent_locations_storage.dart';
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

  PlaceSuggestion? selectedPickupLocation;
  PlaceSuggestion? selectedDestLocation;
  bool setlocationByMap = false;
  bool _showPickupSuggestions = false;
  bool _showDestinationSuggestions = false;
  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    _initializeLocation();

    // Move focus request to after frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        FocusScope.of(context).requestFocus(_destinationFocusNode);
      }
    });
  }

  Future<void> _initializeLocation() async {
    await ref.read(locationProvider.notifier).updateCurrentLocation();
    final locState = ref.read(locationProvider).value!;

    setState(() {
      _currentLocation = locState.position != null
          ? LatLng(locState.position!.latitude, locState.position!.longitude)
          : null;
    });

    // Check if we have the current location details
    if (locState.locationName != null &&
        locState.locationAddress != null &&
        locState.position != null) {
      // Create a PlaceSuggestion from current location
      final currentLocationSuggestion = PlaceSuggestion(
        name: locState.locationName!,
        address: locState.locationAddress!,
        latitude: locState.position!.latitude,
        longitude: locState.position!.longitude,
        distance: locState.locationDistance ?? '0',
      );

      // If pickup is null or empty, assign the current location as pickup
      final selectedLocations = ref.read(selectedLocationsProvider);
      if (selectedLocations.pickup == null) {
        selectedPickupLocation = currentLocationSuggestion;
        _selectPickupLocation(selectedPickupLocation!);
      } else {
        // If pickup already exists, keep the existing selection
        selectedPickupLocation = selectedLocations.pickup;
        if (selectedPickupLocation != null) {
          pickupController.text = selectedPickupLocation!.name;
        }
      }
    }
  }

  @override
  void dispose() {
    // Cancel focus before disposal
    _destinationFocusNode.unfocus();
    _destinationFocusNode.dispose();
    pickupController.dispose();
    destinationController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _filterPickupLocations(String value) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (value.length >= 3) {
        setState(() {
          _showPickupSuggestions = true;
          _showDestinationSuggestions = false;
        });
      }
    });
  }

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

  void _selectPickupLocation(PlaceSuggestion suggestion) {
    setState(() {
      pickupController.text = suggestion.name;
      selectedPickupLocation = suggestion;
      _showPickupSuggestions = false;
    });

    // Store in provider
    ref.read(selectedLocationsProvider.notifier).setPickup(suggestion);

    // Save to recent locations
    recentLocationsStorage.addRecentLocation(suggestion);

    // Check if both fields have content and navigate
    if (destinationController.text.isNotEmpty) {
      _navigateToChooseRideScreen();
    }
  }

  void _selectDestinationLocation(PlaceSuggestion suggestion) {
    setState(() {
      destinationController.text = suggestion.name;
      selectedDestLocation = suggestion;
      _showDestinationSuggestions = false;
    });

    // Store in provider
    ref.read(selectedLocationsProvider.notifier).setDestination(suggestion);

    // Save to recent locations
    recentLocationsStorage.addRecentLocation(suggestion);
  }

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
      final confirmed = await RideDateTimeSheet.show(context, ref);
      if (!confirmed) return;
    }

    final coordinates = locationsState.allCoordinates;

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

    return SizedBox(
      height: 35.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 0),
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
          const SizedBox(height: 12),
          Expanded(
            child: SuggestionsList(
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
    final recentLocations = recentLocationsStorage.getRecentLocations();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recentLocations.isNotEmpty) ...[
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
          const SizedBox(height: 12),
          ...recentLocations.map(
            (location) => _RecentLocationTile(
              title: location.name,
              subtitle: location.address ?? '',
              distance: formatDistance(location.distance),
              onTap: () => _showPickupSuggestions
                  ? _selectPickupLocation(location)
                  : _selectDestinationLocation(location),
            ),
          ),
        ],

        const SizedBox(height: 16),
        // Map pin option
        ListTile(
          visualDensity: VisualDensity.compact,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0XFFE9E9E9),
            child: SvgPicture.asset("assets/svg/map-pin1.svg"),
          ),
          title: const Text(
            "Pin your location on the map",
            style: TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Colors.black,
            ),
          ),
          onTap: () => setState(() => setlocationByMap = true),
        ),
      ],
    );
  }

  Widget _buildLocationFields() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: pickupController,
                validator: (value) =>
                    value?.isEmpty ?? true ? "Please enter pickup" : null,
                onTap: () {
                  setState(() {
                    _showPickupSuggestions = pickupController.text.isNotEmpty;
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
                    padding: const EdgeInsets.only(left: 24, right: 8),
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
                    minWidth: 30,
                    minHeight: 30,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 45),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: destinationController,
                focusNode: _destinationFocusNode,
                validator: (value) =>
                    value?.isEmpty ?? true ? "Please enter destination" : null,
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
                    padding: const EdgeInsets.only(left: 24, right: 8),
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
                ),
              ),
            ),
            destinationController.text.isNotEmpty
                ? GestureDetector(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10, right: 10),
                      child: Image.asset(
                        "assets/images/close.png",
                        width: 30,
                        height: 30,
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        destinationController.clear();
                        selectedDestLocation = null;
                        _showDestinationSuggestions = false;
                      });
                    },
                  )
                : const SizedBox(width: 45),
          ],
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
              onCancel: () {
                setState(() {
                  setlocationByMap = false;
                });
              },
              apiKey: AppConstants.nextBillionKey,
              onLocationPicked: (PlaceSuggestion latLng) {
                ref.read(selectedLocationsProvider.notifier).setPickup(latLng);
                setState(() {
                  _currentLocation = LatLng(
                    latLng.latitude!,
                    latLng.longitude!,
                  );
                  pickupController.text = latLng.name;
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
              minChildSize: 0.9,
              maxChildSize: 0.95,
              expand: true,
              builder: (context, scrollController) {
                return Container(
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
                        // Header
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.arrow_back,
                                      color: Colors.black,
                                    ),
                                    onPressed: () => Navigator.pop(context),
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
                              _buildLocationFields(),
                              const SizedBox(height: 16),
                              // Add Stops button
                              Align(
                                alignment: Alignment.centerLeft,
                                child: GestureDetector(
                                  onTap: () {
                                    if (selectedPickupLocation == null ||
                                        selectedDestLocation == null) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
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
                                      const SizedBox(width: 10),
                                      SvgPicture.asset(
                                        AppSvgs.addStop,
                                        width: 5.w,
                                        height: 5.w,
                                      ),
                                      const SizedBox(width: 10),
                                      const Text(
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
                              SizedBox(height: 6),
                              if (!_showDestinationSuggestions &&
                                  !_showPickupSuggestions)
                                const SizedBox(height: 12),
                              if (!_showDestinationSuggestions &&
                                  !_showPickupSuggestions)
                                // Option buttons
                                SizedBox(
                                  width: double.infinity,
                                  // height: 60, // adjust height as needed
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        OptionButton(
                                          icon: AppSvgs.home,
                                          label: "Home",
                                          isSelected: true,
                                          arrowDirection:
                                              OptionArrowDirection.forward,
                                          onPressed: () {},
                                        ),

                                        OptionButton(
                                          icon: AppSvgs.work,
                                          label: "Work",
                                          isSelected: true,
                                          arrowDirection:
                                              OptionArrowDirection.forward,
                                          onPressed: () {},
                                        ),
                                        OptionButton(
                                          icon: AppSvgs.star,
                                          label: "Favourite",
                                          isSelected: true,
                                          arrowDirection:
                                              OptionArrowDirection.forward,
                                          onPressed: () {},
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                              const SizedBox(height: 5),
                            ],
                          ),
                        ),

                        CustomDivider(),
                        const SizedBox(height: 12),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            children: [
                              _buildSuggestions(),
                              const SizedBox(height: 20),
                              // Continue button
                              ElevatedButton(
                                style: AppStyles.primaryButton,
                                onPressed: _navigateToChooseRideScreen,
                                child: const Text("Continue"),
                              ),
                              const SizedBox(height: 20),
                            ],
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

class _RecentLocationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String distance;
  final VoidCallback onTap; // Add this line

  const _RecentLocationTile({
    required this.title,
    required this.subtitle,
    required this.distance,
    required this.onTap, // Add this line
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap, // Add this line
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0XFFE9E9E9),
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

class SuggestionsList extends ConsumerWidget {
  final TextEditingController controller;
  final Function(PlaceSuggestion) onSelect;

  const SuggestionsList({
    super.key,
    required this.controller,
    required this.onSelect,
  });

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
          indent: 10,
          endIndent: 12,
        ),
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];
          return ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            leading: CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0XFFE9E9E9),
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
              "${formatDistance(suggestion.distance)}",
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
