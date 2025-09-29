// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/location_stepper.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/driver_position_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_navigation_handler.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_progessbar.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_manager_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_payment_method_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_profile_type_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_vehicle_provider.dart';
import 'package:quicoo_driver_app/features/map/ride_to_pickup.dart';
import 'package:sizer/sizer.dart';

import '../../provider/ride_status_provider.dart';
import '../../provider/book_ride_provider.dart';
import '../../provider/vehicle_assets_provider.dart';

class RideDriverAssignedScreen extends ConsumerStatefulWidget {
  const RideDriverAssignedScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<RideDriverAssignedScreen> createState() =>
      _RideDriverAssignedScreenState();
}

class _RideDriverAssignedScreenState
    extends ConsumerState<RideDriverAssignedScreen> {
  Map<String, dynamic>? _lastRideData;
  late RideProgressController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = RideProgressController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startRideStatusPolling();

      final rideInfo = ref.watch(rideInfoProvider);

      int arrivingMinutes = 5; // ✅ var ya int use kare
      if (rideInfo != null && rideInfo.etaMinutes != null) {
        arrivingMinutes = rideInfo.etaMinutes!;
      }

      // API se aayega, progress start karo
      _progressController.startProgress(ref, arrivingMinutes);
    });
  }

  @override
  void dispose() {
    _progressController.stop();
    super.dispose();
  }

  void _startRideStatusPolling() {
    final rideStatusModel = ref.read(rideStatusProvider);
    final rideGuid = ref.watch(bookRideProvider).data!.data!.rideGuid;
    if (rideGuid != null) {
      // Use the centralized manager
      ref
          .read(rideStatusManagerProvider.notifier)
          .startRideStatusPolling(rideGuid);
      setState(() {
        _lastRideData = rideStatusModel?.data?.toJson();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch providers
    final selectedPayMethod = ref.watch(selectPaymentMethodProvider);
    final rideOptions = ref.watch(rideOptionsProvider);
    final selectedProfileTypeState = ref.watch(selectProfileTypeProvider);
    final vehicle2 = ref.watch(selectedVehicleProvider);
    final rideStatusModel = ref.watch(rideStatusProvider);
    final rideInfo = ref.watch(rideInfoProvider);
    //
    // Get data from providers
    final status = rideStatusModel?.data?.status;
    final otp = ref.watch(bookRideProvider).otp ?? '----';
    final fare = "\$${vehicle2!.estimatedFare}";

    // Handle navigation based on status
    WidgetsBinding.instance.addPostFrameCallback((_) {
      handleRideStatusNavigation(context, status, ref);
    });

    // Only update UI if ride data has changed
    final rideData = rideStatusModel?.data;
    if (rideData != null &&
        rideData.toJson().toString() != (_lastRideData?.toString() ?? "")) {
      setState(() {
        _lastRideData = rideData.toJson();
      });
    }

    // Extract ride data
    final driver = rideData?.driver;
    final vehicle = rideData?.vehicle;

    // Calculate arriving time in minutes - using safe default value
    int arrivingMinutes = 2; // Default value

    // Safely access ETA from rideInfo with null check
    if (rideInfo != null && rideInfo.etaMinutes != null) {
      arrivingMinutes = rideInfo.etaMinutes!;
    }

    return _buildScreenUI(
      context: context,
      status: status,
      arrivingMinutes: arrivingMinutes,
      driver: driver,
      vehicle: vehicle,
      vehicle2: vehicle2,
      fare: fare,
      otp: otp,
      selectedPayMethod: selectedPayMethod,
      selectedProfileTypeState: selectedProfileTypeState,
      rideOptions: rideOptions,
    );
  }

  Widget _buildScreenUI({
    required BuildContext context,
    required String? status,
    required int arrivingMinutes,
    required dynamic driver,
    required dynamic vehicle,
    required dynamic vehicle2,
    required String fare,
    required String otp,
    required dynamic selectedPayMethod,
    required dynamic selectedProfileTypeState,
    required dynamic rideOptions,
  }) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: const RideToPickupScreen()),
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
          _buildBottomSheet(
            context: context,
            status: status,
            arrivingMinutes: arrivingMinutes,
            driver: driver,
            vehicle: vehicle,
            vehicle2: vehicle2,
            fare: fare,
            otp: otp,
            selectedPayMethod: selectedPayMethod,
            selectedProfileTypeState: selectedProfileTypeState,
            rideOptions: rideOptions,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSheet({
    required BuildContext context,
    required String? status,
    required int arrivingMinutes,
    required dynamic driver,
    required dynamic vehicle,
    required dynamic vehicle2,
    required String fare,
    required String otp,
    required dynamic selectedPayMethod,
    required dynamic selectedProfileTypeState,
    required dynamic rideOptions,
  }) {
    final progress = ref.watch(rideProgressProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.35,
      maxChildSize: 0.85,
      builder: (context, scrollController) {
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
          child: SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  SizedBox(height: 2.h),
                  Center(
                    child: Container(
                      width: 10.w,
                      height: 0.7.h,
                      margin: EdgeInsets.only(bottom: 2.h),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                  ),

                  // ETA Header
                  _buildETAHeader(status, arrivingMinutes),

                  SizedBox(height: 2.h),

                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Color(0xFFE0E0E0),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFFCCFF00),
                      ),
                      minHeight: 0.7.h,
                    ),
                  ),

                  SizedBox(height: 2.h),

                  // OTP Section
                  _buildOTPSection(otp),

                  SizedBox(height: 20),

                  // Car Details Card
                  _buildCarDetailsCard(driver, vehicle, vehicle2),

                  const SizedBox(height: 20),

                  // Ride details card
                  _buildRideDetailsCard(
                    fare,
                    selectedProfileTypeState,
                    selectedPayMethod,
                    rideOptions,
                  ),

                  const SizedBox(height: 10),

                  // Manage ride button
                  _buildManageRideButton(),
                  Container(
                    width: double.infinity,
                    height: 2,
                    color: const Color(0xFFE9E9E9),
                  ),

                  // Share ride details
                  _buildShareRideDetails(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildETAHeader(String? status, int arrivingMinutes) {
    // Get current location and driver location for ETA calculation
    final rideStatusModel = ref.watch(rideStatusProvider);

    // Get the driver GUID from ride status
    final driverGuid =
        rideStatusModel?.data?.driver?.userGuid ??
        "aced0d3fc26a44052404c2836ba9c046"; // Fallback GUID

    // Use the driver position provider to get real-time driver location with ETA
    final driverLocationAsync = ref.watch(
      driverLatestLocationProvider(driverGuid),
    );

    return driverLocationAsync.when(
      data: (driverLocation) {
        // Use ETA from the driver location provider (which gets it from the routing API)
        final eta = driverLocation.eta ?? arrivingMinutes;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              status == 'Arrived'
                  ? 'Your Ride has arrived'
                  : 'Your Ride is arriving in next',
              style: TextStyle(
                fontFamily: "SF UI Display",
                fontWeight: FontWeight.w500,
                fontStyle: FontStyle.normal,
                fontSize: 19,
                height: 1.25,
                letterSpacing: 0.0,
                color: const Color(0xFF212121),
              ),
            ),
            Container(
              width: 40,
              height: 40,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: const Color(0xFFE3FFA8),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFF66B447)),
              ),
              child: Center(
                child: Text(
                  '$eta\nmin',
                  textAlign: TextAlign.center,
                  softWrap: true,
                  maxLines: 2,
                  style: const TextStyle(
                    fontFamily: "SF UI Display",
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    height: 1.0,
                    color: Color(0xFF212121),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            status == 'Arrived'
                ? 'Your Ride has arrived'
                : 'Your Ride is arriving',
            style: TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500,
              fontSize: 19,
            ),
          ),
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: const Color(0xFFE3FFA8),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFF66B447)),
            ),
            child: Center(
              child: SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF66B447),
                ),
              ),
            ),
          ),
        ],
      ),
      error: (_, __) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            status == 'Arrived'
                ? 'Your Ride has arrived'
                : 'Your Ride is arriving',
            style: TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500,
              fontSize: 19,
            ),
          ),
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: const Color(0xFFE3FFA8),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFF66B447)),
            ),
            child: Center(
              child: Text(
                '${arrivingMinutes}\nmin',
                textAlign: TextAlign.center,
                softWrap: true,
                maxLines: 2,
                style: const TextStyle(
                  fontFamily: "SF UI Display",
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  height: 1.0,
                  color: Color(0xFF212121),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOTPSection(String otp) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Start your ride with OTP',
          style: TextStyle(
            fontFamily: "SF UI Display",
            fontWeight: FontWeight.w500,
            fontStyle: FontStyle.normal,
            fontSize: 14,
            color: const Color(0xFF212121),
            height: 1.1,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [for (var digit in otp.split('')) _buildOtpDigit(digit)],
        ),
      ],
    );
  }

  Widget _buildOtpDigit(String digit) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 35,
      height: 35,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color.fromARGB(84, 144, 217, 248),
        border: Border.all(color: Color(0xff6A6A6A), width: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        digit,
        style: TextStyle(
          fontFamily: "SF UI Display",
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: const Color(0xFF000000),
        ),
      ),
    );
  }

  Widget _buildCarDetailsCard(
    dynamic driver,
    dynamic vehicle,
    dynamic vehicle2,
  ) {
    final vehicleAssets = ref.watch(vehicleAssetsProvider);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF999999), width: 1),
        borderRadius: BorderRadius.circular(2.h),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vehicle type and image
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(width: 1, color: const Color(0XFF000000)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 3,
                  ),
                  child: Text(
                    vehicle2.vehicleType ?? 'Q-Flexi',
                    style: const TextStyle(
                      fontFamily: 'SF UI Display',
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              Spacer(),
              Image.asset(
                vehicleAssets.getAssetForType(
                  vehicle2.vehicleType ?? 'Q-Comfort',
                ),
                height: 89,
                width: 133,
                fit: BoxFit.contain,
              ),
            ],
          ),

          SizedBox(height: 3),

          // Vehicle Number
          Text(
            vehicle?.vehicleRegNumber ?? '',
            style: const TextStyle(
              fontFamily: 'SF UI Display',
              fontSize: 22,
              fontWeight: FontWeight.w500,
              height: 14 / 22,
              letterSpacing: 0,
              color: Colors.black,
            ),
          ),

          SizedBox(height: 1.h),

          // Make + Model + Color
          Text(
            '${vehicle?.makeName ?? ''} ${vehicle?.vehicleModel ?? ''} • ${vehicle?.vehicleColor ?? ''}',
            style: const TextStyle(
              fontFamily: 'SF UI Display',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 14 / 12,
              letterSpacing: 0,
              color: Colors.black,
            ),
          ),

          SizedBox(height: 3),
          Container(
            width: double.infinity,
            height: 2,
            color: const Color(0xFFE9E9E9),
          ),
          SizedBox(height: 12),

          // Driver info
          Row(
            children: [
              // Driver Profile
              ClipOval(
                child:
                    driver?.profilePic != null && driver!.profilePic!.isNotEmpty
                    ? Image.network(
                        driver.profilePic!,
                        height: 40,
                        width: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.grey[400],
                          );
                        },
                      )
                    : Image.asset(
                        'assets/images/user_profile.png',
                        height: 40,
                        width: 40,
                        fit: BoxFit.cover,
                      ),
              ),

              const SizedBox(width: 12),

              // Driver Name + Rating
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${driver?.firstName ?? ''} ${driver?.lastName ?? ''}',
                    style: const TextStyle(
                      fontFamily: 'Font/Family/Title',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                      letterSpacing: 0,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Row(
                    children: [
                      SvgPicture.asset(AppSvgs.star),
                      const SizedBox(width: 4),
                      Text(
                        driver?.rating?.toString() ?? '',
                        style: const TextStyle(
                          fontFamily: 'Font/Family/Body',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                        textHeightBehavior: TextHeightBehavior(
                          applyHeightToFirstAscent: false,
                          applyHeightToLastDescent: false,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const Spacer(),

              // Action Buttons
              Row(
                children: [
                  Container(
                    height: 36,
                    width: 36,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xffE9E9E9),
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(AppSvgs.chat),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    height: 36,
                    width: 36,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xffE9E9E9),
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(AppSvgs.phoneCall),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRideDetailsCard(
    String fare,
    dynamic selectedProfileTypeState,
    dynamic selectedPayMethod,
    dynamic rideOptions,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xff9999999)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fare
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Fare',
                style: TextStyle(
                  fontFamily:
                      'Font/Family/Title', // ensure added in pubspec.yaml
                  fontWeight: FontWeight.w600, // 600 = SemiBold
                  fontStyle: FontStyle.normal, // Semibold is weight, not style
                  fontSize: 14,
                  height: 1.4, // line-height: 140% → height = 1.4
                  letterSpacing: 0.0,
                  color: Colors.black, // text color black
                ),
              ),
              Text(
                fare,
                style: TextStyle(
                  fontFamily:
                      'Font/Family/Title', // ensure added in pubspec.yaml
                  fontWeight: FontWeight.w600, // 600 = SemiBold
                  fontStyle: FontStyle.normal, // Semibold is weight, not style
                  fontSize: 14,
                  height: 1.4, // line-height: 140% → height = 1.4
                  letterSpacing: 0.0,
                  color: Colors.black, // text color black
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            height: 2,
            color: const Color(0xFFE9E9E9),
          ),
          // Location stepper
          LocationStepper(locationsState: ref.read(selectedLocationsProvider)),
          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            height: 2,
            color: const Color(0xFFE9E9E9),
          ),
          const SizedBox(height: 12),

          // Payment method
          Row(
            children: [
              Expanded(
                child: OptionButton2(
                  icon: AppSvgs.forMe,
                  label: selectedProfileTypeState.label,
                  onPressed: () async {},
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

              Expanded(
                child: OptionButton2(
                  icon: selectedPayMethod.icon,
                  label: selectedPayMethod.label,
                  onPressed: () {},
                  showDividerRight: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Manage ride button component
  Widget _buildManageRideButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 0, bottom: 8),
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

  Widget _buildShareRideDetails() {
    return InkWell(
      onTap: () {
        // Implement share functionality
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          children: [
            Text(
              'Share Ride Details',
              style: TextStyle(
                fontFamily: 'SF UI Display', // make sure added in pubspec.yaml
                fontWeight: FontWeight.w500, // 500 = Medium
                fontStyle: FontStyle.normal, // Medium is weight
                fontSize: 16,
                height:
                    14 /
                    16, // line-height: 14px (Flutter height = lineHeight/fontSize)
                letterSpacing: 0.0,
                color: const Color(
                  0xFF369FD9,
                ), // text color, assuming white for contrast
              ),
            ),
            SizedBox(width: 8),
            SvgPicture.asset(AppSvgs.share, width: 16, height: 16),
          ],
        ),
      ),
    );
  }
}
