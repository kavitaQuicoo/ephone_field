import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/utils/custum_divider.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/choose_ride_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/location_stepper.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/services/ride_options_service.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_vehicle_details.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_payment_method_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_profile_type_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_vehicle_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/book_ride_provider.dart';
import 'package:quicoo_driver_app/features/map/nb_mp_widget.dart';

class RideConfirmationScreen extends ConsumerStatefulWidget {
  const RideConfirmationScreen({super.key});

  @override
  ConsumerState<RideConfirmationScreen> createState() =>
      _RideConfirmationScreenState();
}

class _RideConfirmationScreenState
    extends ConsumerState<RideConfirmationScreen> {
  String selectedProfileType = "For Me";
  String selectedPaymentType = "Personal";
  String selectedRideTime = "Ride Now";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: NbMapWidget(
              key: const ValueKey('map_3'),
              apiKey: AppConstants.nextBillionKey,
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
          Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height * 0.45,
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              child: Container(
                decoration: AppStyles.bottomSheetDecoration,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 24),
                      Text(
                        'Confirm Ride Details',
                        textAlign: TextAlign.center,
                        style: AppStyles.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      Container(width: double.infinity, child: CustomDivider()),
                      // const SizedBox(height: 16),
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(horizontal: 16),
                      //   child: Row(
                      //     children: [
                      //       OptionButton(
                      //         icon: AppSvgs.forMe,
                      //         label: ref
                      //             .watch(rideOptionsProvider)
                      //             .selectedRiderType,
                      //         arrowDirection: OptionArrowDirection.down,
                      //         onPressed: () =>
                      //             RideOptionsService.showRiderOptions(
                      //               context,
                      //               ref,
                      //             ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: LocationStepper(
                          locationsState: ref.read(selectedLocationsProvider),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(width: double.infinity, child: CustomDivider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: buildVehicleDetails(),
                      ),
                      const SizedBox(height: 20),
                      _buildBottomBar(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getvehicleAsset(String type) {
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

  Widget buildVehicleDetails() {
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
      imageAsset: _getvehicleAsset(
        vehicle.vehicleType,
      ), // You can use vehicle type to select image
    );
  }

  Widget _buildBottomBar() {
    final selectedPayMethod = ref.watch(selectPaymentMethodProvider);
    final selectedProfileTypeState = ref.watch(selectProfileTypeProvider);
    final rideOptions = ref.watch(rideOptionsProvider);
    selectedRideTime = rideOptions.selectedRideTime;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [AppStyles.defaultShadow],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 1, color: Colors.grey.shade300),
          const SizedBox(height: 20),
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
                                selectedProfileTypeState.label == "Personal",
                            onTap: () => Navigator.pop(context, "Personal"),
                          ),
                          ListTile(
                            leading: const Icon(Icons.business),
                            title: const Text("Business"),
                            selected:
                                selectedProfileTypeState.label == "Business",
                            onTap: () => Navigator.pop(context, "Business"),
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
                height: 40, // same as button height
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
                      extra: {'currentPaymentMethod': selectedPayMethod.label},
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
                  // onPressed: () =>
                  //     RideOptionsService.showRiderOptions(context, ref),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Consumer(
              builder: (context, ref, _) {
                final bookRideState = ref.watch(bookRideProvider);
                final selectedPayMethod = ref.watch(
                  selectPaymentMethodProvider,
                );

                final isPaymentSelected =
                    selectedPayMethod.label != "select payment";

                return ElevatedButton(
                  style: AppStyles.primaryButton,
                  onPressed: bookRideState.isLoading || !isPaymentSelected
                      ? null
                      : () async {
                          final rideOptions = ref.read(rideOptionsProvider);
                          final estimate = ref.read(
                            selectedEstimateGuidProvider,
                          );
                          final estimateGuid = estimate ?? "";
                          final scheduledAt =
                              rideOptions.selectedRideTime == "For Later"
                              ? "2025-04-30 12:10:00"
                              : "";
                          final scheduledTimezone = "Australia/Sydney";
                          final notes = "Please come to gate number 2";
                          await ref
                              .read(bookRideProvider.notifier)
                              .bookRide(
                                estimateGuid: estimateGuid,
                                scheduledAt: scheduledAt,
                                scheduledTimezone: scheduledTimezone,
                                notes: notes,
                                context: context,
                              );
                          final state = ref.read(bookRideProvider);
                          // Only navigate if code == 200 and data is not null
                          if (state.error != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(state.error!)),
                            );
                          }
                        },
                  child: bookRideState.isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          ),
                        )
                      : const Text("Confirm & Book"),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
