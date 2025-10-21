import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/figma_sizer.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/utils/vehicle_assets.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle_request.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/vehicles_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_payment_method_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_profile_type_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_estimate_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_vehicle_provider.dart';
import 'package:quicoo_driver_app/features/map/nb_mp_widget.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';

class ChooseRideScreen extends ConsumerStatefulWidget {
  final List<CoordinateInfo>? coordinates;

  const ChooseRideScreen({super.key, required this.coordinates});

  @override
  ConsumerState<ChooseRideScreen> createState() =>
      _ChooseRideScreenConsumerState();
}

class _ChooseRideScreenConsumerState extends ConsumerState<ChooseRideScreen> {
  int selectedIndex = -1;
  int selectedTab = 0;
  int hoveredIndex = -1;

  String selectedProfileType = "Personal";
  String selectedRideTime = "Ride Now";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadVehicles();
    });
  }

  Future<void> _loadVehicles() async {
    if (!mounted) return;

    try {
      final coordinates = widget.coordinates;
      if (coordinates == null || coordinates.isEmpty) {
        return;
      }

      final request = VehicleRequest(
        countryCode: "AU",
        stateCode: "VIC",
        coordinates: coordinates,
        dayType: "weekday",
        timeSlot: "16:20",
      );
      debugPrint('Sending request: ${request.toJson()}');

      if (!mounted) return;
      await ref.read(vehiclesProvider.notifier).fetchVehicles(request);
    } catch (e, stackTrace) {
      debugPrint('Error loading vehicles: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  Widget _buildVehicleItem(Vehicle vehicle, int index, List<Vehicle> vehicles) {
    final isSelected = selectedIndex == index;
    return Row(
      children: [
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: EdgeInsets.only(
              bottom: FigmaSizer.h(12),
              left: FigmaSizer.h(12),
              right: FigmaSizer.h(18),
            ),
            child: GestureDetector(
              onTap: () {
                setState(() => selectedIndex = index);
                ref.read(selectedVehicleProvider.notifier).setVehicle(vehicle);
              },

              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                transform: Matrix4.identity()..scale(isSelected ? 1.02 : 1.0),
                decoration: BoxDecoration(
                  border: isSelected
                      ? Border.all(color: Colors.black, width: 2)
                      : null, // Only show black border when selected
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Color(0xFFE2FDA4),
                            blurRadius: 12,
                            offset: const Offset(0, 2),
                            spreadRadius: 2,
                          ),
                        ]
                      : [], // Only show green shadow when selected
                ),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    // No shadow or border for unselected card
                  ),
                  child: Row(
                    children: [
                      Hero(
                        tag: 'vehicle_${vehicle.vehicleGuid}',
                        child: Image.asset(
                          VehicleAssets.getAsset(vehicle.vehicleType),
                          height: 50,
                          width: 81,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.directions_car, size: 60),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  vehicle.vehicleType,
                                  style: TextStyle(
                                    fontFamily: "SF UI Display",
                                    fontWeight: FontWeight.w600,
                                    fontSize: FigmaSizer.w(16),
                                    color: Color(0xff212121),
                                  ),
                                ),
                                SizedBox(width: FigmaSizer.w(8)),
                                SvgPicture.asset(
                                  AppSvgs.forMe,
                                  height: 10,
                                  width: 10,
                                ),
                                Text(
                                  ' ${vehicle.maxPassengers}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    fontFamily: "SF UI Display",
                                    fontSize: FigmaSizer.w(12),
                                    color: Color(0xFF6A6A6A),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              vehicle.vehicleDesc.isEmpty
                                  ? 'Everyday simple rides.'
                                  : vehicle.vehicleDesc,
                              style: TextStyle(
                                fontWeight: FontWeight.w300,
                                fontFamily: "SF UI Display",
                                fontSize: FigmaSizer.w(12),
                                color: Color(0xFF6A6A6A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${vehicle.estimatedFare.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontFamily: "SF UI Display",
                              fontSize: FigmaSizer.w(16),
                              color: Color(0xFF212121),
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () {
              context.push(
                AppRoutes.fareInfoScreen.withLeadingSlash(),
                extra: {
                  'vehicle': vehicles,
                  'selectedVehicleIndex': index,
                  'request': VehicleEstimateRequest(
                    promoCode: "WELCOME10",
                    countryCode: "AU",
                    stateCode: "VIC",
                    coordinates: widget.coordinates ?? [],
                    dayType: "weekday",
                    timeSlot: "16:20",
                    vehicleGuid: '${vehicle.vehicleGuid}',
                  ).toJson(),
                },
              );
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.info_outline,
                size: 18,
                color: Colors.grey[400],
              ),
            ),
          ),
        ),
        SizedBox(width: FigmaSizer.w(12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    var selectedPayMethod = ref.watch(selectPaymentMethodProvider);
    final selectedProfileTypeState = ref.watch(selectProfileTypeProvider);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: NbMapWidget(
              key: UniqueKey(),
              apiKey: AppConstants.nextBillionKey,
            ),
          ),
          Positioned(
            top: 36,
            left: 26,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.55,
            minChildSize: 0.55,
            maxChildSize: 0.85,
            snap: true,
            snapSizes: const [0.55, 0.65, 0.75, 0.85],
            builder: (BuildContext context, ScrollController scrollController) {
              return Container(
                decoration: AppStyles.bottomSheetDecoration,
                child: Column(
                  children: [
                    // Fixed header content
                    Container(
                      padding: EdgeInsets.only(
                        top: FigmaSizer.h(0),
                        left: FigmaSizer.w(0),
                        right: FigmaSizer.w(0),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 70,
                            height: 5,
                            margin: const EdgeInsets.symmetric(vertical: 20),
                            decoration: AppStyles.dragHandleDecoration,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: FigmaSizer.w(16),
                            ),
                            child: Text(
                              'Choose your Ride',
                              textAlign: TextAlign.center,
                              style: AppStyles.titleLarge,
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            height: 5,
                            margin: const EdgeInsets.symmetric(vertical: 20),
                            color: Color(0xffF3F3F3),
                          ),
                          Container(
                            height: FigmaSizer.h(34),
                            width: FigmaSizer.w(186),
                            margin: EdgeInsets.symmetric(
                              horizontal: FigmaSizer.w(16),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: FigmaSizer.w(4),
                              vertical: FigmaSizer.h(2),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(
                                FigmaSizer.w(8),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => selectedTab = 0),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                      padding: EdgeInsets.symmetric(
                                        vertical: FigmaSizer.h(2),
                                        horizontal: FigmaSizer.w(8),
                                      ),
                                      decoration: BoxDecoration(
                                        color: selectedTab == 0
                                            ? Colors.black
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(
                                          FigmaSizer.w(8),
                                        ),
                                      ),
                                      child: Center(
                                        child: AnimatedDefaultTextStyle(
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          style: TextStyle(
                                            fontFamily: "SF UI Display",
                                            fontSize: FigmaSizer.w(16),
                                            color: selectedTab == 0
                                                ? Colors.white
                                                : Colors.black,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          child: const Text('Q-Rides'),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                      padding: EdgeInsets.symmetric(
                                        vertical: FigmaSizer.h(2),
                                        horizontal: FigmaSizer.w(8),
                                      ),
                                      decoration: BoxDecoration(
                                        color: selectedTab == 1
                                            ? Colors.black
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(
                                          FigmaSizer.w(8),
                                        ),
                                      ),
                                      child: Center(
                                        child: AnimatedDefaultTextStyle(
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          style: TextStyle(
                                            fontFamily: "SF UI Display",
                                            fontSize: FigmaSizer.w(16),
                                            color: selectedTab == 1
                                                ? Colors.white
                                                : Colors.black,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          child: const Text('Q-Flexi'),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),

                    // Scrollable content area
                    Expanded(
                      child: SingleChildScrollView(
                        controller: scrollController,
                        padding: EdgeInsets.only(
                          bottom: 176, // Fixed bottom space for the button area
                        ),
                        child: Consumer(
                          builder:
                              (
                                BuildContext context,
                                WidgetRef ref,
                                Widget? child,
                              ) {
                                final vehicleState = ref.watch(
                                  vehiclesProvider,
                                );

                                if (vehicleState.isLoading) {
                                  return Container(
                                    height: 300,
                                    alignment: Alignment.center,
                                    child: const CircularProgressIndicator(),
                                  );
                                }

                                if (vehicleState.error != null) {
                                  return Container(
                                    height: 300,
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(32.0),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.error_outline,
                                              size: 48,
                                              color: Colors.red,
                                            ),
                                            const SizedBox(height: 16),
                                            Text(vehicleState.error!),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                if (vehicleState.vehicles.isEmpty) {
                                  return Container(
                                    height: 300,
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(32.0),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: const [
                                            Icon(
                                              Icons.info_outline,
                                              size: 48,
                                              color: Colors.orange,
                                            ),
                                            SizedBox(height: 16),
                                            Text(
                                              'No vehicles currently available in your area',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(fontSize: 16),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                return Column(
                                  children: [
                                    for (
                                      int i = 0;
                                      i < vehicleState.vehicles.length;
                                      i++
                                    )
                                      _buildVehicleItem(
                                        vehicleState.vehicles[i],
                                        i,
                                        vehicleState.vehicles,
                                      ),
                                  ],
                                );
                              },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // --- Add loader overlay here ---s
          Consumer(
            builder: (context, ref, _) {
              final vehicleState = ref.watch(vehiclesProvider);
              if (vehicleState.isLoading) {
                return Container(
                  color: Colors.white,
                  child: const Center(child: CircularProgressIndicator()),
                );
              }
              return const SizedBox.shrink();
            },
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 2,
            child: Container(
              width: double.infinity,
              height: 136,
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x44D4D4D4),
                    offset: Offset(0, -4),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Profile Type Button
                      Expanded(
                        child: OptionButton2(
                          icon: AppSvgs.forMe,
                          label: selectedProfileTypeState.label,
                          arrowDirection: OptionArrowDirection.down,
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
                        ),
                      ),

                      // Vertical Divider
                      Container(
                        height: 40,
                        width: 1,
                        color: Colors.grey[300],
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                      ),

                      // Payment Method Button
                      Expanded(
                        child: OptionButton2(
                          icon: selectedPayMethod.label == "Select Payment"
                              ? null
                              : selectedPayMethod.icon,
                          label: selectedPayMethod.label,
                          arrowDirection: OptionArrowDirection.down,
                          width: double.infinity,
                          height: 40,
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

                      // Vertical Divider
                      Container(
                        height: 40,
                        width: 1,
                        color: Colors.grey[300],
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                      ),

                      // Ride Time Button
                      Expanded(
                        child: OptionButton2(
                          icon: AppSvgs.rideNow,
                          label: selectedRideTime,
                          arrowDirection: OptionArrowDirection.down,
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),

                  // Continue Button
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: Consumer(
                        builder: (context, ref, child) {
                          final estimateState = ref.watch(rideEstimateProvider);

                          return ElevatedButton(
                            onPressed:
                                (ref.watch(selectPaymentMethodProvider).label ==
                                        "Select Payment" ||
                                    selectedIndex == -1)
                                ? null
                                : estimateState.isLoading
                                ? null
                                : () async {
                                    final vehicleState = ref.read(
                                      vehiclesProvider,
                                    );
                                    if (selectedIndex >= 0 &&
                                        selectedIndex <
                                            vehicleState.vehicles.length) {
                                      final selectedVehicle =
                                          vehicleState.vehicles[selectedIndex];

                                      // Call estimate API
                                      final estimateRequest =
                                          VehicleEstimateRequest(
                                            promoCode: "WELCOME10",
                                            countryCode: "AU",
                                            stateCode: "VIC",
                                            coordinates:
                                                widget.coordinates ?? [],
                                            dayType: "weekday",
                                            timeSlot: "16:20",
                                            vehicleGuid:
                                                '${selectedVehicle.vehicleGuid}',
                                          ).toJson();

                                      // Make a single API call and get the data
                                      final estimateData = await ref
                                          .read(rideEstimateProvider.notifier)
                                          .getFareEstimate(estimateRequest);

                                      // Update locations from the estimate data
                                      if (estimateData != null) {
                                        updateLocationsFromFareEstimate(
                                          ref,
                                          estimateData,
                                        );
                                      }

                                      // Read the updated state
                                      final estimateResult = ref.read(
                                        rideEstimateProvider,
                                      );

                                      if (estimateResult.error == null &&
                                          estimateResult.data != null) {
                                        // Save estimate GUID
                                        final estimateGuid =
                                            estimateResult.data?['estimateGuid']
                                                as String?;
                                        if (estimateGuid != null) {
                                          ref
                                              .read(
                                                selectedEstimateGuidProvider
                                                    .notifier,
                                              )
                                              .setEstimateGuid(estimateGuid);
                                        }

                                        // Navigate to fare info screen
                                        if (context.mounted) {
                                          context.push(
                                            AppRoutes.rideConfirmScreen
                                                .withLeadingSlash(),
                                            extra: {
                                              'vehicle': vehicleState.vehicles,
                                              'selectedVehicleIndex':
                                                  selectedIndex,
                                              'request': estimateRequest,
                                              'estimateData':
                                                  estimateResult.data,
                                            },
                                          );
                                        }
                                      } else {
                                        // Show error
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                estimateResult.error ??
                                                    'Failed to get estimate',
                                              ),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      }
                                    }
                                  },
                            style: AppStyles.primaryButton,
                            child: estimateState.isLoading
                                ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Text("Continue"),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ✅ Reusable helper
String getPaymentIconAsset(String method) {
  // Brand extract kare (first word le lo)
  final brand = method.toLowerCase();

  if (brand == "visa") {
    return "assets/svg/visa.svg";
  } else if (brand == "mastercard") {
    return "assets/svg/master.svg";
  } else if (brand == "wallet") {
    return "assets/svg/wallet.svg";
  } else if (brand == 'gpay') {
    return "assets/svg/gpay.svg";
  } else if (brand == 'apple') {
    return "assets/svg/applepay.svg";
  } else // Default icon
    return "assets/svg/visa.svg";
}
