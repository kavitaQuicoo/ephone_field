import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/utils/custum_divider.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/choose_ride_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/services/ride_options_service.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_options_row.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_location_list.dart';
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
         NbMapWidget(  apiKey: AppConstants.nextBillionKey,
            onLocationPicked: (latlng) {
            
            },),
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
            initialChildSize: 0.60,
            minChildSize: 0.4,
            maxChildSize: 0.75,
            builder: (context, scrollController) =>
                _buildBottomSheet(scrollController),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSheet(ScrollController scrollController) {
    return Container(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      decoration: AppStyles.bottomSheetDecoration,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: EdgeInsets.zero,
              children: [
                SizedBox(height: 24),
                Text(
                  'Confirm Ride Details',
                  textAlign: TextAlign.center,
                  style: AppStyles.titleLarge,
                ),

                const SizedBox(height: 16),
                // Full width divider
                Container(width: double.infinity, child: CustomDivider()),
                const SizedBox(height: 16),
                RideOptionsRow(
                  showFirst: false,
                  showSecond: true,
                  onRideTimePressed: () =>
                      RideOptionsService.showTimeOptions(context, ref),
                  onRiderTypePressed: () =>
                      RideOptionsService.showRiderOptions(context, ref),
                ),
                SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: buildLocationsList(),
                ),
                const SizedBox(height: 16),
                // Full width divider
                Container(width: double.infinity, child: CustomDivider()),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: buildVehicleDetails(),
                ),
              ],
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget buildLocationsList() {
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

  String getVehicleAsset(String type) {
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
      imageAsset: getVehicleAsset(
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
                showDividerRight: true,
              ),
              OptionButton2(
                showDividerRight: true,
                icon: selectedPayMethod.icon,
                label: selectedPayMethod.label,
                arrowDirection: OptionArrowDirection.down,
                width: 140,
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
            padding: const EdgeInsets.all(20),
            child: Consumer(
              builder: (context, ref, _) {
                final bookRideState = ref.watch(bookRideProvider);
                final selectedPayMethod = ref.watch(selectPaymentMethodProvider);

                final isPaymentSelected = selectedPayMethod.label != "select payment";

                return ElevatedButton(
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
                  style: AppStyles.primaryButton,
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
                      : const Text(
                          "Confirm & Book",
                          style: AppStyles.buttonText,
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
