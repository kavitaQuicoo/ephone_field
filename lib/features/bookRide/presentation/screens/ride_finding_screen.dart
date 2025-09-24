// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/widgets/selection_bottom_sheet.dart';
import 'package:quicoo_driver_app/features/bookRide/models/booking_respones_modal.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_location_list.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_vehicle_details.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_vehicle_provider.dart';
import 'package:sizer/sizer.dart';
import '../../provider/ride_status_polling_provider.dart';

import '../../provider/ride_status_provider.dart';

void handleRideStatusNavigation(BuildContext context, String? status) {
  final router = GoRouter.of(context);
  switch (status) {
    case 'Assigned':
    case 'Arrived':
      router.go(AppRoutes.rideDriverAssignedScreen.withLeadingSlash());
      break;
    case 'Ongoing':
      router.go(AppRoutes.rideStatusScreen.withLeadingSlash());
      break;
    case 'Completed':
    case 'EndedEarly':
      router.go(AppRoutes.rideCompletedScreen.withLeadingSlash());
      break;
    case 'Cancelled':
   
      router.go(AppRoutes.rideLocationScreen.withLeadingSlash());
      break;
    // Requested or any other status: stay on current screen
    default:
      break;
  }
}

class RideFindingScreen extends ConsumerStatefulWidget {
  BookingResponseModel? rideData;
  RideFindingScreen({required this.rideData});

  @override
  ConsumerState<RideFindingScreen> createState() => _RideFindingScreenState();
}

class _RideFindingScreenState extends ConsumerState<RideFindingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  bool _isSearching = true;
  String selectedProfileType = "For Me";
  String selectedPaymentType = "Personal";
  String selectedPaymentMethod = "Google Pay";

  String selectedRideTime = "Ride Now";

  String? rideGuid; // Set this from previous screen's extra if needed

  @override
  void initState() {
    super.initState();
    _progressController =
        AnimationController(vsync: this, duration: const Duration(minutes: 1))
          ..forward().then((_) {
            setState(() => _isSearching = false);
          });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    rideGuid = widget.rideData?.data?.rideGuid;
    // Start universal polling using the provider
    ref.read(rideStatusPollingProvider)(rideGuid: rideGuid!, start: true);
   
  }

  @override
  void dispose() {
    // Stop polling when leaving the screen
    ref.read(rideStatusPollingProvider)(rideGuid: rideGuid ?? "", start: false);
    _progressController.dispose();
    super.dispose();
  }

  void _showPaymentTypeSheet() async {
    final result = await SelectionBottomSheet.show(
      context: context,
      title: 'Select Payment Type',
      selectedValue: selectedPaymentType,
      options: const [
        SelectionOption(id: 'Personal', title: 'Personal', icon: Icons.person),
        SelectionOption(
          id: 'Business',
          title: 'Business',
          icon: Icons.business,
        ),
      ],
    );
    if (result != null) {
      setState(() => selectedPaymentType = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rideStatusModel = ref.watch(rideStatusProvider);
    final status = rideStatusModel?.data?.status;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      handleRideStatusNavigation(context, status);
    });

    return Scaffold(
      body: Stack(
        children: [
          // Map Background
          Positioned.fill(
            child: Image.asset(
              "assets/bookRide/Basemap.png",
              fit: BoxFit.cover,
            ),
          ),

          // Back Button
          Positioned(
            top: 48,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // Bottom Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.35,
            maxChildSize: 0.85,
            builder: (context, scrollController) {
              return _buildContent();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),

      child: ListView(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 10.w, // Sizer for width
              height: 0.7.h, // Sizer for height
              margin: EdgeInsets.only(bottom: 3.h),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
          ),

          Center(child: Text('Booking your ride', style: AppStyles.titleLarge)),
          const SizedBox(height: 24),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(
                    minHeight: 6,
                    backgroundColor: Color(0xFFEEEEEE),
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                  ),
                ),

                SizedBox(height: 24),
                _buildLocationsList(),
                SizedBox(height: 12),
                                const Divider(height: 10,thickness: 6,),


                // Vehicle Details
                _buildVehicleDetails(),
                                const Divider(height: 10,thickness: 6,),

                SizedBox(height: 24), 

                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => context.pop(),
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            tileColor: Colors.grey[50],
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),

                            title: Text(
                              'Manage Ride',
                              style: TextStyle(
                                color: Colors.grey[800],
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right,
                              color: Colors.grey[600],
                              size: 20,
                            ),
                          ),
                        ),
                      ),


              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelConfirmation() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Are you sure you want to\ncancel the ride?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Know more on our ',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: () {
                      // Handle policy tap
                    },
                    child: const Text(
                      'Cancellation policy',
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.limeAccent,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'No, Keep this ride',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Go back to previous screen
                },
                child: const Text(
                  'Cancel this ride',
                  style: TextStyle(
                    fontFamily: "Font/Family/Title",
                    fontWeight: FontWeight.w600,
                    fontSize: 19,
                    height: 1.4, // 140% line height
                    letterSpacing: 0,
                    color: Colors.red,
                    decoration: TextDecoration.underline,
                    decorationStyle: TextDecorationStyle.solid,
                    decorationThickness: 1,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationsList() {
    final locationsState = ref.watch(selectedLocationsProvider);
    final locations = <RideLocation>[];
    if (locationsState.pickup != null) {
      locations.add(
        RideLocation(
          icon: Icons.circle_outlined,
          title: locationsState.pickup!.name,
          subtitle: locationsState.pickup!.address ?? '',
          distance: locationsState.pickup!.distance ?? '',
        ),
      );
    }
    for (final stop in locationsState.stops) {
      locations.add(
        RideLocation(
          icon: Icons.circle,
          title: stop.name,
          subtitle: stop.address ?? '',
          distance: stop.distance ?? '',
        ),
      );
    }
    if (locationsState.destination != null) {
      locations.add(
        RideLocation(
          icon: Icons.location_on,
          title: locationsState.destination!.name,
          subtitle: locationsState.destination!.address ?? '',
          distance: locationsState.destination!.distance ?? '',
        ),
      );
    }
    return RideLocationList(locations: locations);
  }

  String _getVehicleAsset(String type) {
    switch (type.toLowerCase()) {
      case 'q-comfort':
        return 'assets/images/q_comfort.png';
      case 'q-xl':
        return 'assets/images/q_xl.png';
      case 'q-lux':
        return 'assets/images/q_lux.png';
      default:
        return 'assets/images/q_comfort.png';
    }
  }

  Widget _buildVehicleDetails() {
    final vehicle = ref.watch(selectedVehicleProvider);
    if (vehicle == null) {
      return const SizedBox();
    }
    return RideVehicleDetails(
      vehicleType: vehicle.vehicleType,
      distance: "3.3Km",
      price: vehicle.estimatedFare != null
          ? "\$${vehicle.estimatedFare.toStringAsFixed(2)}"
          : '',
      imageAsset: _getVehicleAsset(
        vehicle.vehicleType,
      ), // You can use vehicle type to select image
    );
  }
}
