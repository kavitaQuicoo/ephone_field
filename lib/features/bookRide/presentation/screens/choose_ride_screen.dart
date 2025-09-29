import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/figma_sizer.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle_request.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/services/ride_options_service.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/vehicles_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_payment_method_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_profile_type_provider.dart';
import 'package:quicoo_driver_app/features/map/nb_mp_widget.dart';

class ChooseRideScreen extends ConsumerStatefulWidget {
  final List<Coordinate>? coordinates;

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

  void _showProfileTypeSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: ListTile(
                leading: const Icon(Icons.person),
                title: const Text("Personal"),
                trailing: selectedProfileType == "Personal"
                    ? TweenAnimationBuilder(
                        duration: const Duration(milliseconds: 300),
                        tween: Tween<double>(begin: 0, end: 1),
                        builder: (context, double value, child) {
                          return Transform.scale(
                            scale: value,
                            child: const Icon(
                              Icons.check_circle,
                              color: Colors.black,
                            ),
                          );
                        },
                      )
                    : null,
                tileColor: selectedProfileType == "Personal"
                    ? Colors.grey[100]
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onTap: () {
                  setState(() => selectedProfileType = "Personal");
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: ListTile(
                leading: const Icon(Icons.business),
                title: const Text("Business"),
                trailing: selectedProfileType == "Business"
                    ? TweenAnimationBuilder(
                        duration: const Duration(milliseconds: 300),
                        tween: Tween<double>(begin: 0, end: 1),
                        builder: (context, double value, child) {
                          return Transform.scale(
                            scale: value,
                            child: const Icon(
                              Icons.check_circle,
                              color: Colors.black,
                            ),
                          );
                        },
                      )
                    : null,
                tileColor: selectedProfileType == "Business"
                    ? Colors.grey[100]
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onTap: () {
                  setState(() => selectedProfileType = "Business");
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRideTimeSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text("Ride Now"),
                trailing: selectedRideTime == "Ride Now"
                    ? TweenAnimationBuilder(
                        duration: const Duration(milliseconds: 300),
                        tween: Tween<double>(begin: 0, end: 1),
                        builder: (context, double value, child) {
                          return Transform.scale(
                            scale: value,
                            child: const Icon(
                              Icons.check_circle,
                              color: Colors.black,
                            ),
                          );
                        },
                      )
                    : null,
                tileColor: selectedRideTime == "Ride Now"
                    ? Colors.grey[100]
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onTap: () {
                  setState(() => selectedRideTime = "Ride Now");
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: ListTile(
                leading: const Icon(Icons.schedule),
                title: const Text("For Later"),
                trailing: selectedRideTime == "For Later"
                    ? TweenAnimationBuilder(
                        duration: const Duration(milliseconds: 300),
                        tween: Tween<double>(begin: 0, end: 1),
                        builder: (context, double value, child) {
                          return Transform.scale(
                            scale: value,
                            child: const Icon(
                              Icons.check_circle,
                              color: Colors.black,
                            ),
                          );
                        },
                      )
                    : null,
                tileColor: selectedRideTime == "For Later"
                    ? Colors.grey[100]
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onTap: () {
                  setState(() => selectedRideTime = "For Later");
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getVehicleAsset(String type) {
    switch (type.toLowerCase()) {
      case 'q-comfort':
        return 'assets/images/q_comfort.png';
      case 'q-xl':
        return 'assets/images/q_xl.png';
      case 'q-lux':
        return 'assets/images/q_lux.png';
      case 'q-premium':
        return 'assets/images/business.png';
      default:
        return 'assets/images/q_comfort.png';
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
              onTap: () => setState(() => selectedIndex = index),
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
                          _getVehicleAsset(vehicle.vehicleType),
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
        GestureDetector(
          onTap: () {
            context.push(
              AppRoutes.fareInfoScreen.withLeadingSlash(),
              extra: {
                'vehicle': vehicles,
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
          child: Icon(Icons.info_outline, size: 18, color: Colors.grey[400]),
        ),
        SizedBox(width: FigmaSizer.w(12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedPayMethod = ref.watch(selectPaymentMethodProvider);
    final selectedProfileTypeState = ref.watch(selectProfileTypeProvider);

    return Scaffold(
      body: Stack(
        children: [
             Positioned.fill(
            child: NbMapWidget(
              apiKey: AppConstants.nextBillionKey,
              // onLocationPicked: (latlng) {},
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
            initialChildSize: 0.65,
            minChildSize: 0.38,
            maxChildSize: 0.95,
            builder: (BuildContext context, ScrollController scrollController) {
              return SingleChildScrollView(
                controller: scrollController,
                child: Container(
                  padding: EdgeInsets.only(
                    top: FigmaSizer.h(0),
                    left: FigmaSizer.w(0),
                    right: FigmaSizer.w(0),
                    bottom:
                        MediaQuery.of(context).viewInsets.bottom +
                        FigmaSizer.h(20),
                  ),
                  decoration: AppStyles.bottomSheetDecoration,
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
                          borderRadius: BorderRadius.circular(FigmaSizer.w(8)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => selectedTab = 0),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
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
                                // onTap: () => setState(() => selectedTab = 1),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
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
                                      child: const Text('Q-Hire'),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Consumer(
                        builder: (BuildContext context, WidgetRef ref, Widget? child) {
                          final vehicleState = ref.watch(vehiclesProvider);

                          if (vehicleState.isLoading) {
                            // Fix: Use a fixed height for loading indicator to avoid infinite height error
                            return Container(
                              height: 400, // or any reasonable fixed height
                              alignment: Alignment.center,
                              child: const CircularProgressIndicator(),
                            );
                          }

                          if (vehicleState.error != null) {
                            return Center(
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
                            );
                          }

                          if (vehicleState.vehicles.isEmpty) {
                            return Center(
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
                    ],
                  ),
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
          // --- Existing bottom widget ---
          Positioned(
            left: 0,
            right: 0,
            bottom: 2,
            child: Container(
              width: double.infinity, // Figma width
              height: 136, // Figma height
              padding: EdgeInsets.only(top: 10, bottom: 0, left: 16, right: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(
                      0x44D4D4D4,
                    ), // #D4D4D440 → last 2 hex digits = alpha
                    offset: const Offset(0, -4), // x:0, y:-4
                    blurRadius: 4, // blur radius
                    spreadRadius: 0, // optional, default 0
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    children: [
                      OptionButton2(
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
                        showDividerRight: true,
                      ),
                      OptionButton2(
                        showDividerRight: true,
                        icon: selectedPayMethod.label == "select payment"
                            ? null
                            : selectedPayMethod.icon,
                        label: selectedPayMethod.label,
                        arrowDirection: OptionArrowDirection.down,
                        width: 140,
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
                      OptionButton2(
                        icon: AppSvgs.rideNow,
                        label: selectedRideTime,
                        arrowDirection: OptionArrowDirection.down,
                        onPressed: () =>
                            RideOptionsService.showRiderOptions(context, ref),
                      ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 8,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            (ref.watch(selectPaymentMethodProvider).label ==
                                    "select payment" ||
                                selectedIndex == -1)
                            ? null
                            : () {
                                final vehicleState = ref.read(vehiclesProvider);
                                if (selectedIndex >= 0 &&
                                    selectedIndex <
                                        vehicleState.vehicles.length) {
                                  final selectedVehicle =
                                      vehicleState.vehicles[selectedIndex];
                                  context.push(
                                    AppRoutes.fareInfoScreen.withLeadingSlash(),
                                    extra: {
                                      'vehicle': vehicleState.vehicles,
                                      'request': VehicleEstimateRequest(
                                        promoCode: "WELCOME10",
                                        countryCode: "AU",
                                        stateCode: "VIC",
                                        coordinates: widget.coordinates ?? [],
                                        dayType: "weekday",
                                        timeSlot: "16:20",
                                        vehicleGuid:
                                            '${selectedVehicle.vehicleGuid}',
                                      ).toJson(),
                                    },
                                  );
                                }
                              },
                        style: AppStyles.primaryButton,
                        child: Text("Continue"),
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
