// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/widgets/selection_bottom_sheet.dart';
import 'package:quicoo_driver_app/features/bookRide/models/booking_respones_modal.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/choose_ride_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/location_stepper.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_vehicle_details.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/book_ride_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_navigation_handler.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_manager_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_payment_method_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_profile_type_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_vehicle_provider.dart';
import 'package:quicoo_driver_app/features/map/nb_mp_widget.dart'
    show NbMapWidget;
import 'package:sizer/sizer.dart';
import '../../provider/ride_status_polling_provider.dart';
import '../../provider/ride_status_provider.dart';
import '../../provider/vehicle_assets_provider.dart';

class RideFindingScreen extends ConsumerStatefulWidget {
  final BookingResponseModel? rideData;

  const RideFindingScreen({required this.rideData, Key? key}) : super(key: key);

  @override
  ConsumerState<RideFindingScreen> createState() => _RideFindingScreenState();
}

class _RideFindingScreenState extends ConsumerState<RideFindingScreen>
    with SingleTickerProviderStateMixin {
  // Controllers and state variables
  late AnimationController _progressController;

  // Default selection states
  String selectedProfileType = "For Me";
  String selectedPaymentType = "Personal";
  String selectedPaymentMethod = "Google Pay";
  String selectedRideTime = "Ride Now";

  @override
  void initState() {
    super.initState();
    _initializeController();
    _setupRideStatusPolling();
  }

  void _initializeController() {
    _progressController =
        AnimationController(vsync: this, duration: const Duration(minutes: 1))
          ..forward().then((_) {
            setState(() {});
          });
  }

  void _setupRideStatusPolling() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rideGuid = ref.watch(bookRideProvider).data!.data!.rideGuid;
      print("Setting up polling for ride GUID: $rideGuid");
      if (rideGuid != null) {
        // Use the centralized manager instead of direct polling
        ref.read(rideStatusManagerProvider.notifier).startRideStatusPolling(rideGuid);
      }
    });
  }

  @override
  void dispose() {
    // No need to manually stop polling in each screen
    // The centralized manager will handle this
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch ride status for navigation
    final rideStatusModel = ref.watch(rideStatusProvider);
    final status = rideStatusModel?.data?.status;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      handleRideStatusNavigation(context, status, ref);
    });

    return Scaffold(body: _buildScreenContent());
  }

  // Main screen content
  Widget _buildScreenContent() {
    return Stack(
      children: [
        // // Map background
        _buildMapBackground(),

        // Back button
        _buildBackButton(),

        // Bottom sheet
        _buildBottomSheet(),
      ],
    );
  }

  // Map widget
  Widget _buildMapBackground() {
    return Positioned.fill(
      child: NbMapWidget(apiKey: AppConstants.nextBillionKey),
    );
  }

  // Back button
  Widget _buildBackButton() {
    return Positioned(
      top: 48,
      left: 16,
      child: CircleAvatar(
        backgroundColor: Colors.white,
        child: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  // Bottom sheet
  Widget _buildBottomSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.38,
      minChildSize: 0.38,
      maxChildSize: 0.75,
      snap: true,
      snapSizes: const [0.38, 0.55, 0.75], // Add middle position at 0.55
      snapAnimationDuration: const Duration(
        milliseconds: 300,
      ), // Smoother animation
      controller:
          DraggableScrollableController(), // Add controller for better handling
      builder: (context, scrollController) {
        return _buildBottomSheetContent(scrollController);
      },
    );
  }

  // Bottom sheet content container
  Widget _buildBottomSheetContent(ScrollController scrollController) {
    final rideOptions = ref.watch(rideOptionsProvider);
    final selectedPayMethod = ref.watch(selectPaymentMethodProvider);
    final selectedProfileTypeState = ref.watch(selectProfileTypeProvider);
    selectedRideTime = rideOptions.selectedRideTime;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          // Enhanced shadow for better depth
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 15,
            offset: const Offset(0, -3),
          ),
          // Secondary inner shadow for better definition
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 0,
            blurRadius: 5,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: ListView(
        controller:
            scrollController, // Pass the controller to enable smooth scrolling
        physics: const ClampingScrollPhysics(), // Smoother scrolling physics
        children: [
          // Handle bar at top
          _buildHandleBar(),

          // Title
          Center(child: Text('Booking your ride', style: AppStyles.titleLarge)),
          const SizedBox(height: 24),

          // Content with padding
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Progress bar
                _buildProgressBar(),

                const SizedBox(height: 24),

                // Location stepper
                LocationStepper(
                  locationsState: ref.read(selectedLocationsProvider),
                ),

                const SizedBox(height: 12),
                Divider(
                  color: Color(0xFFEAEAEA), // #EAEAEA
                  thickness: 2,
                  height: 2, // optional, height of the space it takes
                ),
                const SizedBox(height: 8),

                // Vehicle details
                _buildVehicleDetails(),
                const SizedBox(height: 8),

                Divider(
                  color: Color(0xFFEAEAEA), // #EAEAEA
                  thickness: 2,
                  height: 2, // optional, height of the space it takes
                ),
                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // First button with flexible width
                    Expanded(
                      child: OptionButton2(
                        icon: AppSvgs.forMe,
                        label: selectedProfileTypeState.label,
                        arrowDirection: OptionArrowDirection.none,
                        onPressed: () async {
                          final result = await showModalBottomSheet<String>(
                            context: context,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                            ),
                            builder: (context) => Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.person),
                                  title: const Text("Personal"),
                                  selected:
                                      selectedProfileTypeState.label ==
                                      "Personal",
                                  onTap: () =>
                                      Navigator.pop(context, "Personal"),
                                ),
                                ListTile(
                                  leading: const Icon(Icons.business),
                                  title: const Text("Business"),
                                  selected:
                                      selectedProfileTypeState.label ==
                                      "Business",
                                  onTap: () =>
                                      Navigator.pop(context, "Business"),
                                ),
                              ],
                            ),
                          );
                          if (result != null) {
                            ref
                                .read(selectProfileTypeProvider.notifier)
                                .setProfileType(result);
                          }
                        },
                        showDividerRight: false,
                      ),
                    ),

                    // Centered divider
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      height: 40,
                      width: 2,
                      color: Colors.grey.shade300,
                    ),

                    // Second button with flexible width
                    Expanded(
                      child: OptionButton2(
                        showDividerRight: false,
                        icon: selectedPayMethod.label == "select payment"
                            ? null
                            : selectedPayMethod.icon,
                        label: selectedPayMethod.label,
                        arrowDirection: OptionArrowDirection.none,
                        onPressed: () async {
                          final result = await context.push(
                            AppRoutes.paymentOptionsScreen.withLeadingSlash(),
                            extra: {
                              'currentPaymentMethod': selectedPayMethod.label,
                            },
                          );
                          if (result != null && result is Map) {
                            ref
                                .read(selectPaymentMethodProvider.notifier)
                                .setPaymentMethod(
                                  icon: getPaymentIconAsset(result['method']),
                                  label: result['title'],
                                  method: result['method'],
                                );
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Divider(
                  color: Color(0xFFEAEAEA), // #EAEAEA
                  thickness: 2,
                  height: 2, // optional, height of the space it takes
                ),

                // Manage ride button
                _buildManageRideButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Handle bar component
  Widget _buildHandleBar() {
    return Center(
      child: Column(
        children: [
          // Drag indicator
          Container(
            width: 10.w,
            height: 0.7.h,
            margin: EdgeInsets.only(top: 0.5.h, bottom: 0.5.h),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),

          SizedBox(height: 0.5.h),
        ],
      ),
    );
  }

  // Progress bar component
  Widget _buildProgressBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: const LinearProgressIndicator(
        minHeight: 6,
        backgroundColor: Color(0xFFEEEEEE),
        valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
      ),
    );
  }

  // Vehicle details component
  Widget _buildVehicleDetails() {
    final vehicle = ref.watch(selectedVehicleProvider);
    final vehicleAssets = ref.watch(vehicleAssetsProvider);

    if (vehicle == null) {
      return const SizedBox();
    }

    return RideVehicleDetails(
      vehicleType: vehicle.vehicleType,
      distance: "3.3Km",
      price: vehicle.estimatedFare != null
          ? "\$${vehicle.estimatedFare.toStringAsFixed(2)}"
          : '',
      imageAsset: vehicleAssets.getAssetForType(vehicle.vehicleType),
    );
  }

  // Manage ride button component
  Widget _buildManageRideButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        elevation: 0, // No elevation by default
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          hoverColor: Colors.grey[100], // Very subtle hover color
          splashColor: Colors.grey[200], // Light splash effect
          highlightColor: Colors.grey[50], // Almost invisible highlight
          onTap: () {
            context.push(
              AppRoutes.manageRideScreen.withLeadingSlash(),
              extra: ref.read(selectedLocationsProvider),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: Colors.transparent, // Make it transparent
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
      ),
    );
  }

  // Payment type selection sheet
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

  // Cancel confirmation bottom sheet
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

              // Cancellation policy text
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

              // Keep ride button
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: AppStyles.primaryButton,
                child: const Text('No, Keep this ride'),
              ),
              const SizedBox(height: 16),

              // Cancel ride text button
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
                    height: 1.4,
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
}
        