import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle_request.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_addrees_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_options_selector.dart';
// ignore: unused_import
import 'package:quicoo_driver_app/features/bookRide/provider/place_suggestion_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:sizer/sizer.dart';

class AddStopsScreen extends ConsumerStatefulWidget {
  const AddStopsScreen({super.key});

  @override
  ConsumerState<AddStopsScreen> createState() => _AddStopsScreenState();
}

class _AddStopsScreenState extends ConsumerState<AddStopsScreen> {
  late final List<TextEditingController> stopControllers;
  final List<Coordinate> coordinates = [];
  int? selectedStopIndex;

  // List of dummy locations for suggestions
  final List<PlaceSuggestion> _dummyLocations = [
    PlaceSuggestion(
      name: "Adelaide Oval",
      address: "War Memorial Dr, North Adelaide",
      distance: "5.5 km",
    ),
    PlaceSuggestion(
      name: "Rundle Mall",
      address: "Rundle Mall, Adelaide, SA, 5000",
      distance: "3.2 km",
    ),
    PlaceSuggestion(
      name: "Adelaide Airport",
      address: "1 James Schofield Dr, Adelaide Airport",
      distance: "7.8 km",
    ),
    // ...existing locations...
  ];

  // Filtered suggestions
  List<PlaceSuggestion> _filteredSuggestions = [];
  bool _showSuggestions = false;

  void _showPlaceSuggestions(int index) {
    setState(() {
      selectedStopIndex = index;
      _showSuggestions = true;
      _filteredSuggestions = _dummyLocations;
    });
  }

  void _selectLocation(PlaceSuggestion suggestion) {
    if (selectedStopIndex != null) {
      setState(() {
        stopControllers[selectedStopIndex!].text = suggestion.name;

        // Update location in provider based on index
        if (selectedStopIndex == 0) {
          ref.read(selectedLocationsProvider.notifier).setPickup(suggestion);
        } else if (selectedStopIndex == stopControllers.length - 1) {
          ref
              .read(selectedLocationsProvider.notifier)
              .setDestination(suggestion);
        } else {
          final stopsCount = ref.read(selectedLocationsProvider).stops.length;
          if ((selectedStopIndex! - 1) < stopsCount) {
            ref
                .read(selectedLocationsProvider.notifier)
                .updateStop(selectedStopIndex! - 1, suggestion);
          } else {
            ref.read(selectedLocationsProvider.notifier).addStop(suggestion);
          }
        }

        // Remove any coordinates with lat/lng == 0 before adding/updating
        coordinates.removeWhere((c) => c.lat == 0 && c.lng == 0);

        // Ensure coordinates list matches stopControllers length
        while (coordinates.length < stopControllers.length) {
          coordinates.add(
            Coordinate(
              lat: suggestion.latitude!,
              lng: suggestion.longitude ?? 0,
              label: suggestion.name,
              address: suggestion.address,
              distanceKm: suggestion.distance!,
            ),
          );
        }
        coordinates[selectedStopIndex!] = Coordinate(
          lat: suggestion.latitude ?? 0,
          lng: suggestion.longitude ?? 0,
          label: suggestion.name,
          address: suggestion.address,
          distanceKm: suggestion.distance!,
        );

        _showSuggestions = false;
        selectedStopIndex = null;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final locationsState = ref.read(selectedLocationsProvider);

    // Initialize with pickup and destination
    stopControllers = [
      TextEditingController(text: locationsState.pickup?.name ?? ""),
      TextEditingController(text: locationsState.destination?.name ?? ""),
    ];

    // Add additional stops from provider (insert before destination)
    for (final stop in locationsState.stops) {
      stopControllers.insert(
        stopControllers.length - 1,
        TextEditingController(text: stop.name),
      );
    }

    // Initialize coordinates in correct order: pickup, stops..., destination
    coordinates.clear();
    if (locationsState.pickup != null) {
      coordinates.add(
        Coordinate(
          lat: locationsState.pickup!.latitude ?? 0,
          lng: locationsState.pickup!.longitude ?? 0,
          label: locationsState.pickup!.name,
          address: locationsState.pickup!.address,
          distanceKm: locationsState.pickup!.distance!
        ),
      );
    }
    for (final stop in locationsState.stops) {
      coordinates.add(
        Coordinate(
          lat: stop.latitude ?? 0,
          lng: stop.longitude ?? 0,
          label: stop.name,
          address: stop.address,
          distanceKm: stop.distance!
        ),
      );
    }
    if (locationsState.destination != null) {
      coordinates.add(
        Coordinate(
          lat: locationsState.destination!.latitude ?? 0,
          lng: locationsState.destination!.longitude ?? 0,
          label: locationsState.destination!.name,
          address: locationsState.destination!.address,
          distanceKm: locationsState.destination!.distance!,
        ),
      );
    }
    // Ensure coordinates matches stopControllers length
    while (coordinates.length < stopControllers.length) {
      coordinates.add(Coordinate(lat: 0, lng: 0, label: "", address: "",distanceKm: ""));
    }
  }

  void _addStop() {
    if (stopControllers.length >= 7) {
      // 1 pickup + 1 destination + 5 stops max
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You can add max 5 stops only")),
      );
      return;
    }
    
    // Navigate to add address screen
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddAddressScreen()),
    ).then((result) {
      if (result != null && result is PlaceSuggestion) {
        setState(() {
          // Insert new controller with text from selected location
          stopControllers.insert(
            stopControllers.length - 1, // Insert before destination
            TextEditingController(text: result.name),
          );
          
          // Add the stop to the provider
          ref.read(selectedLocationsProvider.notifier).addStop(result);
        });
      }
    });
  }

  void _removeStop(int index) {
    // Prevent removing pickup (first) and destination (last)
    if (index == 0 || index == stopControllers.length - 1) return;

    setState(() {
      // Remove controller
      stopControllers.removeAt(index);
      
      // Remove from provider (adjust index for stops array which doesn't include pickup)
      ref.read(selectedLocationsProvider.notifier).removeStop(index - 1);
    });
  }

  void _continueToChooseRide() {
    // Get coordinates directly from provider state
    final validCoordinates = ref.read(selectedLocationsProvider).allCoordinates;

    if (validCoordinates.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select pickup and destination locations"),
        ),
      );
      return;
    }
    context.push(
      AppRoutes.chooseRideScreen.withLeadingSlash(),
      extra: validCoordinates,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            // Map full screen
            Positioned.fill(
              child: Image.asset(
                "assets/bookRide/Basemap.png",
                fit: BoxFit.cover,
              ),
            ),

            // Top-attached Bottom Sheet (white container)
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(30),
                    top: Radius.circular(0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header
                          Row(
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
                                  "Add Stops",
                                  textAlign: TextAlign.center,
                                  style: AppStyles.titleLarge,
                                ),
                              ),
                              const SizedBox(width: 48),
                            ],
                          ),

                          const SizedBox(height: 8),

                          const RideOptionsSelector(),

                          const SizedBox(height: 16),

                          for (int i = 0; i < stopControllers.length; i++)
                            StopTile(
                              stopControllers: [...stopControllers],
                              index: i, // <-- pass index here
                              number:
                                  "${(i == 0 || i == stopControllers.length - 1) ? "" : i}",
                              controller: stopControllers[i],
                              hintText: i == 0
                                  ? "Pickup Location"
                                  : (i == stopControllers.length - 1
                                        ? "Destination"
                                        : "Stop $i"),
                              color: i == 0
                                  ? Colors.green
                                  : (i == stopControllers.length - 1
                                        ? Colors.red
                                        : Colors.orange),
                              showLine:
                                  (i < 1 && i < stopControllers.length - 1),
                              showClose:
                                  (i != 0 &&
                                  i <
                                      stopControllers.length -
                                          1), // only for stops
                              onRemove:
                                  (i != 0 && i < stopControllers.length - 1)
                                  ? () => _removeStop(i)
                                  : null, // only for stops
                            ),

                          if (stopControllers.length < 7)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: GestureDetector(
                                onTap: _addStop,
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

                          // Notice Card
                          Container(
                            margin: EdgeInsets.only(top: 20),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  "Please keep stops to 3 minutes or less",
                                  style: TextStyle(
                                    fontFamily: "SF UI Display",
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  "As a courtesy to your driver and their time, please limit each stop to 3 minutes or less. Otherwise, your fare may change.",
                                  style: TextStyle(
                                    fontFamily: "SF UI Display",
                                    fontWeight: FontWeight.w400,
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Suggestions overlay
            if (_showSuggestions)
              Positioned(
                top: 200,
                left: 16,
                right: 16,
                child: Container(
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
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 16,
                          top: 16,
                          bottom: 8,
                        ),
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
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: _filteredSuggestions.length,
                          itemBuilder: (context, index) {
                            final suggestion = _filteredSuggestions[index];
                            return Column(
                              children: [
                                ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  leading: const Icon(
                                    Icons.location_on,
                                    color: Colors.green,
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
                                    "${(int.tryParse(suggestion.distance ?? '0') ?? 0) / 1000} m",
                                    style: const TextStyle(
                                      fontFamily: "SF UI Display",
                                      fontWeight: FontWeight.w500,
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  onTap: () => _selectLocation(suggestion),
                                ),
                                const Divider(
                                  height: 0.2,
                                  thickness: 0.8,
                                  color: Color(0xFFE0E0E0),
                                  indent: 50,
                                  endIndent: 12,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),

        // Bottom Continue Button
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _continueToChooseRide,

              // onPressed: () {
              //   // Pass the SelectedLocationsState to LocationStepper via extra
              //   context.push(
              //     AppRoutes.manageRideScreen.withLeadingSlash(),
              //     extra: ref.read(selectedLocationsProvider),
              //   );
              // },
              style: AppStyles.primaryButton,

              child: const Text("Continue"),
            ),
          ),
        ),
      ),
    );
  }
}

class StopTile extends StatelessWidget {
  final List<TextEditingController> stopControllers;
  final TextEditingController controller;
  final String hintText;
  final String number;
  final Color color;
  final bool showLine;
  final bool showClose;
  final VoidCallback? onRemove;
  final int index;

  const StopTile({
    super.key,
    required this.controller,
    required this.hintText,
    required this.color,
    this.showLine = false,
    this.showClose = false,
    this.onRemove,
    required this.number,
    required this.index,
    required this.stopControllers,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: SizedBox(
            height: 7.5.h,
            child: Stack(
              children: [
                TextFormField(
                  controller: controller,
                  readOnly: true,
                  onTap: () async {
                    if (number == "") return;
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddAddressScreen(),
                      ),
                    );
                    if (result != null && result is PlaceSuggestion) {
                      final suggestion = result;
                      final notifier = ProviderScope.containerOf(
                        context,
                      ).read(selectedLocationsProvider.notifier);
                      final state = ProviderScope.containerOf(
                        context,
                      ).read(selectedLocationsProvider);
                      // Only update if stop exists, otherwise add
                      if ((index - 1) >= 0 &&
                          (index - 1) < state.stops.length) {
                        notifier.updateStop(index - 1, suggestion);
                      } else {
                        notifier.addStop(suggestion);
                      }
                      controller.text = suggestion.name;
                    }
                  },
                  decoration: InputDecoration(
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 24, right: 8), //
                      child: Container(
                        height: 10,
                        width: 10,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: number.isNotEmpty
                              ? Text(
                                  number,
                                  style: const TextStyle(color: Colors.white),
                                )
                              : null,
                        ),
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 30,
                      minHeight: 30,
                    ),
                    hintText: hintText,
                    hintStyle: AppStyles.hintStyle,
                    isDense: true,
                    suffixIcon: showClose && onRemove != null
                        ? GestureDetector(
                            onTap: onRemove,
                            child: Padding(
                              padding: EdgeInsets.all(3.w),
                              child: SvgPicture.asset(
                                AppSvgs.dragHandle,
                                width: 4.w,
                                height: 4.w,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
                // if (showLine)
                //   Positioned(
                //     left: 27,
                //     top: 30,
                //     child: Container(
                //       width: 2,
                //       height: 8.h - 30,
                //       color: Colors.grey.shade400,
                //     ),
                //   ),
              ],
            ),
          ),
        ),
        showClose && onRemove != null
            ? SizedBox(width: 10)
            : SizedBox(width: 0),
        showClose && onRemove != null
            ? GestureDetector(
                onTap: onRemove,
                child: SvgPicture.asset(
                  AppSvgs.circleClose,
                  width: 6.w,
                  height: 6.w,
                ),
              )
            : SizedBox(width: 8.5.w),
      ],
    );
  }
}
