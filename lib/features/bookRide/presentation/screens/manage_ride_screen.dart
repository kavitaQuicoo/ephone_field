import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart'
    show AppConstants;
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/widgets/beautiful_alert.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_addrees_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/choose_ride_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/services/ride_options_service.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/stop_tile.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_navigation_handler.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_payment_method_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_profile_type_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_vehicle_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/providers/cancel_ride_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/providers/update_estimate_provider.dart';
import 'package:quicoo_driver_app/features/map/nb_mp_widget.dart';

import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';

class ManageRideScreen extends ConsumerStatefulWidget {
  const ManageRideScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ManageRideScreen> createState() => _ManageRideScreenState();
}

class _ManageRideScreenState extends ConsumerState<ManageRideScreen> {
  bool _showMainSheet = true;
  String? _selectedReason;
  late List<TextEditingController> stopControllers;
  String selectedProfileType = "For Me";
  String selectedPaymentType = "Personal";
  String selectedRideTime = "Ride Now";
  final reasons = [
    'Booked it by mistake',
    'It is taking too long',
    'Booked another ride',
    'Other reason',
  ];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    // Check if we have ride status data (for history rides)
    final rideStatusState = ref.read(rideStatusProvider);

    if (rideStatusState?.data?.coordinates != null &&
        rideStatusState!.data!.coordinates!.isNotEmpty) {
      // Use ride status coordinates for history rides
      _initializeFromRideStatus(rideStatusState.data!.coordinates!);
    } else {
      // Use location provider for current booking
      _initializeFromLocationProvider();
    }
  }

  void _initializeFromRideStatus(List<CoordinateInfo> coordinates) {
    stopControllers = [];

    // Find pickup (first coordinate with pickup/origin label)
    final pickupCoord = coordinates.firstWhere(
      (coord) =>
          coord.label?.toLowerCase() == 'pickup' ||
          coord.label?.toLowerCase() == 'origin',
      orElse: () => coordinates.first,
    );

    // Find destination (last coordinate with destination/drop label)
    final destinationCoord = coordinates.lastWhere(
      (coord) =>
          coord.label?.toLowerCase() == 'destination' ||
          coord.label?.toLowerCase() == 'drop',
      orElse: () => coordinates.last,
    );

    // Add pickup
    stopControllers.add(
      TextEditingController(
        text: pickupCoord.address ?? pickupCoord.label ?? "Pickup Location",
      ),
    );

    // Add intermediate stops (exclude pickup and destination)
    for (final coord in coordinates) {
      if (coord != pickupCoord && coord != destinationCoord) {
        stopControllers.add(
          TextEditingController(text: coord.address ?? coord.label ?? "Stop"),
        );
      }
    }

    // Add destination
    stopControllers.add(
      TextEditingController(
        text:
            destinationCoord.address ?? destinationCoord.label ?? "Destination",
      ),
    );
  }

  void _initializeFromLocationProvider() {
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
  }

  void _addStop() {
    if (stopControllers.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You can add max 5 stops only")),
      );
      return;
    }
    setState(() {
      stopControllers.insert(
        stopControllers.length - 1,
        TextEditingController(text: ""),
      );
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
      MaterialPageRoute(builder: (_) => const AddAddressScreen()),
    );
    if (result != null && result is String) {
      setState(() {
        stopControllers[index].text = result;
        // You can update provider here if needed
      });
    }
  }

  void _showCancelConfirmation() {
    setState(() => _showMainSheet = false);
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'We are looking for your ride, do you still want to cancel it?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily:
                    'SF UI Display', // Make sure this font is added in pubspec.yaml
                fontWeight: FontWeight.w600, // Semibold
                fontStyle: FontStyle.normal,
                fontSize: 19,
                height: 1.4, // line-height 140%
                letterSpacing: 0,
                color: Colors.black, // Text color black
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => _showMainSheet = true);
                },
                style: AppStyles.primaryButton,
                child: const Text('No, Keep this ride'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _showCancelReasons();
              },
              child: const Text(
                'Yes, Cancel this ride',
                style: TextStyle(
                  fontFamily:
                      'Font/Family/Title', // Make sure this font is added in pubspec.yaml
                  fontWeight: FontWeight.w600, // Semibold
                  fontStyle: FontStyle.normal,
                  fontSize: 19,
                  height: 1.4, // line-height 140%
                  letterSpacing: 0,
                  color: Colors.red, // Text color red
                  decoration: TextDecoration.underline,
                  decorationStyle: TextDecorationStyle.solid,
                  decorationThickness: 1.0, // Adjust thickness if needed
                  decorationColor: Colors.red, // Ensures underline is also red
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleCancelRide(String reason) async {
    // Close cancel reason bottom sheet
    Navigator.pop(context);
    setState(() => _showMainSheet = true);

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return const AlertDialog(
          backgroundColor: Colors.white,
          content: SizedBox(
            height: 120,
            width: 120,
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      },
    );

    try {
      final cancelState = ref.read(cancelRideProvider.notifier);

      // 1️⃣ Get ride GUID
      String? rideGuid;
      final hasActiveRide = await ref.read(rideStartupCheckProvider.future);

      if (hasActiveRide && mounted) {
        rideGuid = ref.read(rideStatusProvider)?.data?.rideGuid;
      }

      if (rideGuid == null) {
        Navigator.pop(context);
        await BeautifulAlert.show(
          context: context,
          title: 'Error',
          message: 'Unable to find ride information',
          isError: true,
        );
        return;
      }

      // 2️⃣ Get current location safely
      Position? position;
      String address = "Unknown location";

      final locationAsync = ref.read(locationProvider);

      // Wait if location not ready
      if (locationAsync is AsyncData<LocationState>) {
        position = locationAsync.value.position;
        address = locationAsync.value.locationName ?? "Unknown location";
      }

      // Request location if null
      if (position == null) {
        await ref.read(locationProvider.notifier).updateCurrentLocation();
        final updatedLocation = ref.read(locationProvider);
        if (updatedLocation is AsyncData<LocationState>) {
          position = updatedLocation.value.position;
          address = updatedLocation.value.locationName ?? "Unknown location";
        }
      }

      // Fallback to Geolocator
      position ??= await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (position == null) {
        Navigator.pop(context);
        Fluttertoast.showToast(
          msg: "Unable to get current location",
          backgroundColor: Colors.red,
        );
        return;
      }

      // 3️⃣ Cancel ride API call
      await cancelState.cancelRide(
        rideGuid: rideGuid,
        endWaypointIndex: 3,
        endCoordinate: {
          "lat": position.latitude,
          "lng": position.longitude,
          "address": address,
        },
        endReason: reason,
      );

      Navigator.pop(context); // Close loading dialog

      // 4️⃣ Show result
      final cancelResponse = ref.read(cancelRideProvider);

      if (cancelResponse.isSuccess) {
        await BeautifulAlert.show(
          context: context,
          title: 'Success',
          message: 'Ride cancelled successfully',
          onConfirm: () {
            context.replaceNamed(AppRoutes.rideLocationScreen);
          },
        );
      } else if (cancelResponse.error != null) {
        await BeautifulAlert.show(
          context: context,
          title: 'Error',
          message: cancelResponse.error!,
          isError: true,
        );
      }
    } catch (e, st) {
      Navigator.pop(context); // Close loading dialog
      debugPrint("Cancel Ride Error: $e\n$st");
      await BeautifulAlert.show(
        context: context,
        title: 'Error',
        message: 'Failed to cancel ride',
        isError: true,
      );
    }
  }

  void _showCancelReasons() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.only(bottom: 16), // Optional bottom padding
          child: Column(
            mainAxisSize: MainAxisSize.min, // Fit content height
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Why are you cancelling the ride?',
                        style: TextStyle(
                          fontFamily: 'SF UI Display',
                          fontWeight: FontWeight.w600,
                          fontSize: 19,
                          height: 1.4,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        Navigator.pop(context);
                        this.setState(() => _showMainSheet = true);
                      },
                    ),
                  ],
                ),
              ),
              ListView.separated(
                shrinkWrap: true, // Only as tall as its children
                physics:
                    const NeverScrollableScrollPhysics(), // Prevent scrolling
                itemCount: reasons.length, // List of reason strings
                itemBuilder: (context, index) =>
                    _buildReasonTile(reasons[index], setState),
                separatorBuilder: (context, index) => const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE0E0E0), // Light gray divider
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedReason != null
                        ? () {
                            _handleCancelRide(_selectedReason!);
                          }
                        : null,
                    style: AppStyles.primaryButton,
                    child: const Text('Submit'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReasonTile(String reason, StateSetter setState) {
    final isSelected = _selectedReason == reason;
    return ListTile(
      visualDensity: VisualDensity.compact,
      contentPadding: EdgeInsets.symmetric(horizontal: 16), // Adjust as needed
      title: Text(
        reason,
        style: TextStyle(
          fontFamily: 'Font/Family/Body', // Ensure font added in pubspec.yaml
          fontWeight: FontWeight.w500, // Medium
          fontStyle: FontStyle.normal,
          fontSize: 14,
          height: 1.25, // line-height 125%
          letterSpacing: 0,
          color: Color(0xFF6A6A6A), // Text color #6a6a6a
        ),
      ),
      onTap: () => setState(() => _selectedReason = reason),
      tileColor: isSelected ? Color(0xFFEEFFC8) : null, // Selected background
      hoverColor: Color(0xFFEEFFC8), // Hover color for web/desktop
      trailing: isSelected
          ? const Icon(Icons.check, color: Colors.green)
          : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Future<void> _updateEstimate(BuildContext context, WidgetRef ref) async {
    // Check if we're working with ride status or location provider
    final rideStatusState = ref.read(rideStatusProvider);
    final locationsState = ref.read(selectedLocationsProvider);
    final selectedVehicle = ref.read(selectedVehicleProvider);
    final estimateGuid = ref.read(selectedEstimateGuidProvider);

    if (estimateGuid == null) {
      await BeautifulAlert.show(
        context: context,
        title: 'Error',
        message: 'No estimate found',
        isError: true,
      );
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        backgroundColor: Colors.white,
        content: SizedBox(
          height: 120,
          width: 120,
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    );

    try {
      // Use coordinates from ride status if available, otherwise from location provider
      List<CoordinateInfo> coordinates;
      if (rideStatusState?.data?.coordinates != null &&
          rideStatusState!.data!.coordinates!.isNotEmpty) {
        // Convert from ride status coordinates
        coordinates = rideStatusState.data!.coordinates!
            .map(
              (coord) => CoordinateInfo(
                lat: coord.lat,
                lng: coord.lng,
                label: coord.label,
                address: coord.address,
                distance: coord.distance,
              ),
            )
            .toList();
      } else {
        // Use location provider coordinates
        coordinates = locationsState.allCoordinates;
      }

      final response = await ref
          .read(updateEstimateProvider.notifier)
          .updateEstimate(
            estimateGuid: estimateGuid,
            countryCode: 'AU',
            stateCode: 'VIC',
            coordinates: coordinates,
            vehicleGuid: selectedVehicle?.vehicleGuid ?? '',
          );

      Navigator.pop(context); // Close loading dialog

      if (response.error != null) {
        await BeautifulAlert.show(
          context: context,
          title: 'Error',
          message: response.error!,
          isError: true,
        );
        return;
      }

      if (response.vehicleType == null || response.distance == null) {
        await BeautifulAlert.show(
          context: context,
          title: 'Error',
          message: 'Invalid estimate data received',
          isError: true,
        );
        return;
      }

      // Build Vehicle object from response
      final updatedVehicle = Vehicle(
        vehicleGuid: selectedVehicle!.vehicleGuid ?? '',
        vehicleType: response.vehicleType!,
        vehicleDesc:
            '${response.distance} • ${response.estimatedDuration ?? ""}',
        maxPassengers: selectedVehicle.maxPassengers,
        baseFare: response.baseCharges?.baseFare ?? 0.0,
        driversCount: 1,
        estimatedFare: response.summary?.totalFare ?? 0.0,
        fareBreakdown: {},
      );

      ref.read(selectedVehicleProvider.notifier).setVehicle(updatedVehicle);

      await BeautifulAlert.show(
        context: context,
        title: 'Success',
        message: 'Estimate updated successfully',
        onConfirm: () => Navigator.pop(context),
      );
    } catch (e) {
      debugPrint('💥 Update estimate error: $e');
      Navigator.pop(context);
      await BeautifulAlert.show(
        context: context,
        title: 'Error',
        message: 'Failed to update estimate. Please try again.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rideOptions = ref.watch(rideOptionsProvider);
    final selectedPayMethod = ref.watch(selectPaymentMethodProvider);
    final selectedProfileTypeState = ref.watch(selectProfileTypeProvider);
    selectedRideTime = rideOptions.selectedRideTime;
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: NbMapWidget(
                apiKey: AppConstants.nextBillionKey,
                // onLocationPicked: (latlng) {},
              ),
            ),

            if (_showMainSheet)
              // Top-attached Bottom Sheet (white container)
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(0),
                      top: Radius.circular(30),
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
                            Row(
                              children: [
                                OptionButton(
                                  icon: AppSvgs.forMe,
                                  label: rideOptions.selectedRiderType,
                                  arrowDirection: OptionArrowDirection.down,
                                  onPressed: () =>
                                      RideOptionsService.showRiderOptions(
                                        context,
                                        ref,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            for (int i = 0; i < stopControllers.length; i++)
                              StopTile(
                                stopControllers: [...stopControllers],
                                index: i,
                                number:
                                    (i == 0 || i == stopControllers.length - 1)
                                    ? ""
                                    : "$i",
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
                                    (i != 0 && i < stopControllers.length - 1),
                                onRemove:
                                    (i != 0 && i < stopControllers.length - 1)
                                    ? () => _removeStop(i)
                                    : null,
                              ),
                            const SizedBox(height: 10),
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

                            Divider(height: 24, color: Colors.grey.shade300),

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
                                      final result =
                                          await showModalBottomSheet<String>(
                                            context: context,
                                            shape: const RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.vertical(
                                                    top: Radius.circular(20),
                                                  ),
                                            ),
                                            builder: (context) => Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                ListTile(
                                                  leading: const Icon(
                                                    Icons.person,
                                                  ),
                                                  title: const Text("Personal"),
                                                  selected:
                                                      selectedProfileTypeState
                                                          .label ==
                                                      "Personal",
                                                  onTap: () => Navigator.pop(
                                                    context,
                                                    "Personal",
                                                  ),
                                                ),
                                                ListTile(
                                                  leading: const Icon(
                                                    Icons.business,
                                                  ),
                                                  title: const Text("Business"),
                                                  selected:
                                                      selectedProfileTypeState
                                                          .label ==
                                                      "Business",
                                                  onTap: () => Navigator.pop(
                                                    context,
                                                    "Business",
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                      if (result != null) {
                                        ref
                                            .read(
                                              selectProfileTypeProvider
                                                  .notifier,
                                            )
                                            .setProfileType(result);
                                      }
                                    },
                                    showDividerRight: false,
                                  ),
                                ),

                                // Centered divider
                                Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  height: 40,
                                  width: 2,
                                  color: Colors.grey.shade300,
                                ),

                                // Second button with flexible width
                                Expanded(
                                  child: OptionButton2(
                                    showDividerRight: false,
                                    icon:
                                        selectedPayMethod.label ==
                                            "select payment"
                                        ? null
                                        : selectedPayMethod.icon,
                                    label: selectedPayMethod.label,
                                    arrowDirection: OptionArrowDirection.none,
                                    onPressed: () async {
                                      final result = await context.push(
                                        AppRoutes.paymentOptionsScreen
                                            .withLeadingSlash(),
                                        extra: {
                                          'currentPaymentMethod':
                                              selectedPayMethod.label,
                                        },
                                      );
                                      if (result != null && result is Map) {
                                        ref
                                            .read(
                                              selectPaymentMethodProvider
                                                  .notifier,
                                            )
                                            .setPaymentMethod(
                                              icon: getPaymentIconAsset(
                                                result['method'],
                                              ),
                                              label: result['title'],
                                              method: result['method'],
                                            );
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            Divider(height: 24, color: Colors.grey.shade300),
                            SizedBox(height: 16),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: AppStyles.primaryButton,

                                onPressed: () {
                                  _updateEstimate(context, ref);
                                },
                                child: const Text("Done"),
                              ),
                            ),
                            SizedBox(height: 16),

                            TextButton(
                              onPressed: () {
                                _showCancelConfirmation();
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets
                                    .zero, // Optional: Remove default padding
                                minimumSize: Size(
                                  0,
                                  0,
                                ), // Optional: Remove min button size
                              ),
                              child: Text(
                                "Cancel this ride",
                                style: TextStyle(
                                  fontFamily:
                                      'Font/Family/Title', // Make sure this font is added in pubspec.yaml
                                  fontWeight: FontWeight.w600, // Semibold
                                  fontStyle: FontStyle.normal,
                                  fontSize: 19,
                                  height: 1.4, // line-height 140%
                                  letterSpacing: 0,
                                  color: Colors.red,
                                  decoration: TextDecoration.underline,
                                  decorationStyle: TextDecorationStyle.solid,
                                  decorationThickness:
                                      1.0, // Can adjust thickness if needed
                                ),
                              ),
                            ),
                            SizedBox(height: 16),
                          ],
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
