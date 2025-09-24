import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/widgets/selection_bottom_sheet.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_addrees_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_stop_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_options_selector.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';

class ManageRideScreen extends ConsumerStatefulWidget {
  const ManageRideScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ManageRideScreen> createState() => _ManageRideScreenState();
}

class _ManageRideScreenState extends ConsumerState<ManageRideScreen> {
  late List<TextEditingController> stopControllers;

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
      stopControllers.insert(stopControllers.length - 1, TextEditingController(text: stop.name));
    }
  }

  void _addStop() {
    if (stopControllers.length >= 7) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You can add max 5 stops only")),
      );
      return;
    }
    setState(() {
      stopControllers.insert(stopControllers.length - 1, TextEditingController(text: ""));
    });
  }

  void _removeStop(int index) {
    if (index == 0 || index == stopControllers.length - 1) return;
    setState(() {
      stopControllers.removeAt(index);
      ref.read(selectedLocationsProvider.notifier).removeStop(index - 1);
    });
  }

  void _editStop(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddAddressScreen(),
      ),
    );
    if (result != null && result is String) {
      setState(() {
        stopControllers[index].text = result;
        // You can update provider here if needed
      });
    }
  }

  // void _showPaymentTypeSheet() async {
  //   final result = await SelectionBottomSheet.show(
  //     context: context,
  //     title: 'Select Payment Type',
  //     selectedValue: selectedPaymentType,
  //     options: const [
  //       SelectionOption(id: 'Personal', title: 'Personal', icon: Icons.person),
  //       SelectionOption(
  //         id: 'Business',
  //         title: 'Business',
  //         icon: Icons.business,
  //       ),
  //     ],
  //   );
  //   if (result != null) {
  //     setState(() => selectedPaymentType = result);
  //   }
  // }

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
                                  "Manage Ride",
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
                              index: i,
                              number: (i == 0 || i == stopControllers.length - 1) ? "" : "$i",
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
                              showLine: (i < 1 && i < stopControllers.length - 1),
                              showClose: (i != 0 && i < stopControllers.length - 1),
                              onRemove: (i != 0 && i < stopControllers.length - 1) ? () => _removeStop(i) : null,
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
                                      width: 24,
                                      height: 24,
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
            // Bottom Continue Button
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.push(AppRoutes.rideStatusScreen.withLeadingSlash());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Done",
                      style: TextStyle(
                        fontFamily: "SF UI Display",
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Colors.limeAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

