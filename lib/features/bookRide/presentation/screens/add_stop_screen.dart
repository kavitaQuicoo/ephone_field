import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/stop_tile.dart';
import 'package:quicoo_driver_app/features/map/widgets/fullscreenmap.dart';
import 'package:sizer/sizer.dart';

import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_addrees_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_options_selector.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/map/widgets/add_stop_map.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_addrees_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:sizer/sizer.dart';

// Import your RouteMapView and _AddStopsSheet

class AddStopsScreen extends ConsumerStatefulWidget {
  const AddStopsScreen({super.key});

  @override
  ConsumerState<AddStopsScreen> createState() => _AddStopsScreenState();
}

class _AddStopsScreenState extends ConsumerState<AddStopsScreen> {
  late final List<TextEditingController> stopControllers;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedLocationsProvider.notifier).clearStops();
    });

    final locationsState = ref.read(selectedLocationsProvider);

    stopControllers = [
      TextEditingController(text: locationsState.pickup?.name ?? ""),
      for (final stop in locationsState.stops)
        TextEditingController(text: stop.name),
      TextEditingController(text: locationsState.destination?.name ?? ""),
    ];
  }

  void _addStop() {
    if (stopControllers.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You can add max 2 stops only")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddAddressScreen()),
    ).then((result) {
      if (result != null && result is PlaceSuggestion) {
        setState(() {
          stopControllers.insert(
            stopControllers.length - 1,
            TextEditingController(text: result.name),
          );
          ref.read(selectedLocationsProvider.notifier).addStop(result);
        });
      }
    });
  }

  void _removeStop(int index) {
    if (index == 0 || index == stopControllers.length - 1) return;

    setState(() {
      stopControllers.removeAt(index);
      ref.read(selectedLocationsProvider.notifier).removeStop(index - 1);
    });
  }

  void _continueToChooseRide() {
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

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;

      final controller = stopControllers.removeAt(oldIndex);
      final safeNewIndex = newIndex.clamp(0, stopControllers.length);
      stopControllers.insert(safeNewIndex, controller);

      final notifier = ref.read(selectedLocationsProvider.notifier);
      final state = ref.read(selectedLocationsProvider);

      List<PlaceSuggestion> newStops = [];
      PlaceSuggestion? newPickup;
      PlaceSuggestion? newDestination;

      for (int i = 0; i < stopControllers.length; i++) {
        String name = stopControllers[i].text;
        PlaceSuggestion? match;

        if (state.pickup?.name == name)
          match = state.pickup;
        else if (state.destination?.name == name)
          match = state.destination;
        else {
          for (var s in state.stops) {
            if (s.name == name) {
              match = s;
              break;
            }
          }
        }
        if (match == null) continue;

        if (i == 0)
          newPickup = match;
        else if (i == stopControllers.length - 1)
          newDestination = match;
        else
          newStops.add(match);
      }

      if (newPickup != null) notifier.setPickup(newPickup);
      if (newDestination != null) notifier.setDestination(newDestination);
      notifier.reorderStops(newStops);
    });
  }

  String _getStopNumber(int index) {
    if (index == 0 || index == stopControllers.length - 1) return "";
    return "$index";
  }

  String _getHintText(int index) {
    if (index == 0) return "Pickup Location";
    if (index == stopControllers.length - 1) return "Destination";
    return "Stop $index";
  }

  Color _getStopColor(int index) {
    if (index == 0) return Colors.green;
    if (index == stopControllers.length - 1) return Colors.red;
    return Colors.orange;
  }

  Future<bool> _onWillPop() async {
    ref.read(selectedLocationsProvider.notifier).clearStops();
    setState(() {
      if (stopControllers.length > 2) {
        final pickup = stopControllers.first;
        final destination = stopControllers.last;
        stopControllers.clear();
        stopControllers.add(pickup);
        stopControllers.add(destination);
      }
    });
    return true;
  }

  @override
  void dispose() {
    ref.read(selectedLocationsProvider.notifier).clearStops();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: SafeArea(
        child: Scaffold(
          body: LayoutBuilder(
            builder: (context, constraints) {
              final totalHeight = constraints.maxHeight;

              // Top sheet takes variable height depending on content
              final topSheetHeight = totalHeight * 0.7; // adjust as needed
              final mapHeight = totalHeight - topSheetHeight;

              return Stack(
                children: [
                  Positioned(
                    top: topSheetHeight,
                    left: 0,
                    right: 0,
                    height: mapHeight > 0 ? mapHeight : totalHeight * 0.3,
                    child: Consumer(
                      builder: (context, ref, child) {
                        final coordinates = ref
                            .watch(selectedLocationsProvider)
                            .allCoordinates;
                        final latLngList = coordinates
                            .map((c) => LatLng(c.lat, c.lng))
                            .toList();
                        final currentLocation = coordinates.isNotEmpty
                            ? LatLng(
                                coordinates.first.lat,
                                coordinates.first.lng,
                              )
                            : LatLng(37.80, -122.35);

                        return RouteMapView(
                          coordinates: latLngList,
                          currentLocation: currentLocation,
                          height: mapHeight,
                          polylineColor: Colors.black,
                          polylineWidth: 5.5,
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 16, // distance from bottom of map
                    right: 16, // distance from right edge
                    child: FloatingActionButton(
                      shape: const CircleBorder(),
                      mini: true, // makes it small
                      onPressed: () {
                        final state = ref.read(selectedLocationsProvider);
                        final latLngList = state.allCoordinates
                            .map((c) => LatLng(c.lat, c.lng))
                            .toList();
                        final currentLocation = state.allCoordinates.isNotEmpty
                            ? LatLng(
                                state.allCoordinates.first.lat,
                                state.allCoordinates.first.lng,
                              )
                            : LatLng(37.80, -122.35);

                        context.push(
                          '/fullscreen-map',
                          extra: {
                            'coordinates': latLngList,
                            'currentLocation': currentLocation,
                          },
                        );
                      },
                      backgroundColor: Colors.black,
                      child: const Icon(
                        Icons.center_focus_strong,
                        color: Colors.lightGreenAccent,
                        size: 24, // slightly smaller icon
                      ),
                    ),
                  ),

                  // Top Sheet (scrollable if needed)
                  Align(
                    alignment: Alignment.topCenter,
                    child: _AddStopsSheet(
                      stopControllers: stopControllers,
                      getStopNumber: _getStopNumber,
                      getHintText: _getHintText,
                      getStopColor: _getStopColor,
                      addStop: _addStop,
                      removeStop: _removeStop,
                      onReorder: _onReorder,
                      continueAction: _continueToChooseRide,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Extracted Bottom Sheet Widget
class _AddStopsSheet extends StatelessWidget {
  final List<TextEditingController> stopControllers;
  final String Function(int) getStopNumber;
  final String Function(int) getHintText;
  final Color Function(int) getStopColor;
  final VoidCallback addStop;
  final Function(int) removeStop;
  final Function(int, int) onReorder;
  final VoidCallback continueAction;

  const _AddStopsSheet({
    required this.stopControllers,
    required this.getStopNumber,
    required this.getHintText,
    required this.getStopColor,
    required this.addStop,
    required this.removeStop,
    required this.onReorder,
    required this.continueAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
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
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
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
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                onReorder: onReorder,
                itemCount: stopControllers.length,
                itemBuilder: (context, i) {
                  return StopTile(
                    key: ValueKey('${stopControllers[i].text}_$i'),
                    controller: stopControllers[i],
                    hintText: getHintText(i),
                    number: getStopNumber(i),
                    color: getStopColor(i),
                    index: i,
                    stopControllers: stopControllers,
                    canDrag: true,
                    showClose: i != 0 && i != stopControllers.length - 1,
                    onRemove: i != 0 && i != stopControllers.length - 1
                        ? () => removeStop(i)
                        : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              if (stopControllers.length < 4)
                GestureDetector(
                  onTap: addStop,
                  child: Row(
                    children: [
                      SizedBox(width: 10),
                      SvgPicture.asset(
                        AppSvgs.addStop,
                        width: 5.w,
                        height: 5.w,
                      ),
                      SizedBox(width: 10),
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
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.only(top: 20),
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
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
              ElevatedButton(
                onPressed: continueAction,
                style: AppStyles.primaryButton,
                child: const Text("Continue"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
