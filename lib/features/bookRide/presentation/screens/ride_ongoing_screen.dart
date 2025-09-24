import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/widgets/selection_bottom_sheet.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/choose_ride_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_finding_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_location_list.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_vehicle_details.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/book_ride_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/payment_selected_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_polling_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_payment_method_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/select_profile_type_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_vehicle_provider.dart';
import 'package:sizer/sizer.dart';
import '../../provider/ride_status_provider.dart';

class RideStatusScreen extends ConsumerStatefulWidget {
  const RideStatusScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<RideStatusScreen> createState() => _RideStatusScreenState();
}

class _RideStatusScreenState extends ConsumerState<RideStatusScreen> {
  Map<String, dynamic>? _lastRideData;

  @override
  void initState() {
    super.initState();
    // Start polling only once
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rideStatusModel = ref.read(rideStatusProvider);
      final rideGuid = rideStatusModel?.data?.rideGuid;
      if (rideGuid != null) {
        ref.read(rideStatusPollingProvider)(rideGuid: rideGuid, start: true);
      }
      // Store initial data
      setState(() {
        _lastRideData = rideStatusModel?.data?.toJson();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final rideStatusModel = ref.watch(rideStatusProvider);
    final rideGuid = rideStatusModel?.data?.rideGuid;
    final status = rideStatusModel?.data?.status;

    // Only navigate once per status change
    WidgetsBinding.instance.addPostFrameCallback((_) {
      handleRideStatusNavigation(context, status);
    });

    // Only update UI if ride data has changed (not every poll)
    final rideData = rideStatusModel?.data;
    if (rideData != null &&
        rideData.toJson().toString() != (_lastRideData?.toString() ?? "")) {
      setState(() {
        _lastRideData = rideData.toJson();
      });
    }

    // Use _lastRideData for UI
    final driver = rideData?.driver;
    final vehicle = rideData?.vehicle;
    final fare = '\$32.44'; // Use dynamic fare if available

    // Calculate arriving time in minutes (if arrivedAt is available)
    int arrivingMinutes = 2;
    try {
      final bookedAtStr = _lastRideData?['bookedAt'];
      final arrivedAtStr = _lastRideData?['arrivedAt'];

      if (bookedAtStr != null &&
          bookedAtStr.isNotEmpty &&
          arrivedAtStr != null &&
          arrivedAtStr.isNotEmpty) {
        final booked = DateTime.parse(bookedAtStr);
        final arrived = DateTime.parse(arrivedAtStr);

        arrivingMinutes = arrived.difference(booked).inMinutes;

        if (arrivingMinutes < 1) arrivingMinutes = 1;
      }
    } catch (e) {
    }

    // Get OTP from bookRideProvider universally
    final otp = ref.watch(bookRideProvider).otp ?? '----';
    final selectedPayMethod = ref.watch(selectPaymentMethodProvider);
    final rideOptions = ref.watch(rideOptionsProvider);
    final selectedProfileTypeState = ref.watch(selectProfileTypeProvider);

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
            initialChildSize: 0.75,
            minChildSize: 0.5,
            maxChildSize: 0.98,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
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
                        SizedBox(height: 2.h),
                        Center(
                          child: Container(
                            width: 10.w, // Sizer for width
                            height: 0.7.h, // Sizer for height
                            margin: EdgeInsets.only(bottom: 2.h),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2.5),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'You are on your way',
                              style: TextStyle(
                                fontFamily: "SF UI Display",
                                fontWeight: FontWeight.w500,
                                fontStyle: FontStyle
                                    .normal, // "Medium" style usually means weight, not italic
                                fontSize: 19,
                                height: 1.25, // line-height 125% -> 1.25
                                letterSpacing: 0.0,
                                color: const Color(
                                  0xFF212121,
                                ), // background var(--Grey---500, #212121)
                              ),
                            ),
                            Container(
                              width: 40,
                              height: 40,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3FFA8),
                                borderRadius: BorderRadius.circular(
                                  4,
                                ), // fixed radius
                                border: Border.all(
                                  color: const Color(0xFF66B447),
                                ),
                              ),
                              child: Center(
                                // ✅ ensures proper vertical centering
                                child: Text(
                                  '${arrivingMinutes}\nmin',
                                  textAlign: TextAlign.center,
                                  softWrap: true,
                                  maxLines: 2,
                                  style: const TextStyle(
                                    fontFamily: "SF UI Display",
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                    height:
                                        1.0, // ✅ reduces line gap (default ~1.2)
                                    color: Color(0xFF212121),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 2.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: 0.6,
                            backgroundColor: Color(0xFFE0E0E0),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFFCCFF00),
                            ),
                            minHeight: 0.7.h, // Sizer for height
                          ),
                        ),
                        SizedBox(height: 2.h),
                        // OTP Section
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Start your ride with OTP',
                              style: TextStyle(
                                fontFamily: "SF UI Display",
                                fontWeight: FontWeight.w500,
                                fontStyle: FontStyle.normal,
                                fontSize: 14, // responsive font size (use sp)
                                color: const Color(0xFF212121),
                                height: 1.1, // line spacing
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                for (var digit in otp.split(''))
                                  _buildOtpDigit(digit),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        // Car Details Card
                        Container(
                          // height: 179, // ya responsive: 25.h
                          padding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ), // Sizer for responsive padding
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFF999999),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(2.h),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                        width: 1,
                                        color: const Color(0XFF000000),
                                      ),
                                      borderRadius: BorderRadius.circular(20),

                                      // ✅ Gradient Border
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 3,
                                      ),
                                      child: Text(
                                        vehicle?.vehicleModel ?? 'Q-Comfort',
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
                                    "assets/images/q_comfort_left.png",
                                    height: 89,
                                    width: 133,
                                    fit: BoxFit.contain,
                                  ),
                                ],
                              ),
                              SizedBox(height: 3),

                              /// Vehicle Number
                              Text(
                                vehicle?.vehicleRegNumber ?? 'S558DCH',
                                style: const TextStyle(
                                  fontFamily: 'SF UI Display',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w500, // Medium = w500
                                  height: 14 / 22, // line-height ÷ font-size
                                  letterSpacing: 0,
                                  color: Colors.black, // 👈 Black color
                                ),
                              ),
                              SizedBox(height: 1.h),

                              /// Make + Model + Color
                              Text(
                                '${vehicle?.makeName ?? ''} ${vehicle?.vehicleModel ?? ''} • ${vehicle?.vehicleColor ?? ''}',
                                style: const TextStyle(
                                  fontFamily: 'SF UI Display',
                                  fontSize: 12, // Figma font-size
                                  fontWeight: FontWeight.w500, // Medium = w500
                                  height: 14 / 12, // line-height ÷ font-size
                                  letterSpacing: 0, // no extra spacing
                                  color: Colors.black, // default Figma black
                                ),
                              ),
                              SizedBox(height: 3),

                              Divider(
                                color: const Color(0xFFE9E9E9),
                                thickness: 2,
                              ),

                              Row(
                                children: [
                                  /// Driver Profile
                                  ClipOval(
                                    child:
                                        driver?.profilePic != null &&
                                            driver!.profilePic!.isNotEmpty
                                        ? Image.network(
                                            driver.profilePic!,
                                            height: 40,
                                            width: 40,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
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

                                  /// Driver Name + Rating
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${driver?.firstName ?? ''} ${driver?.lastName ?? ''}',
                                        style: const TextStyle(
                                          fontFamily:
                                              'Font/Family/Title', // replace with your custom font name
                                          fontSize: 14, // Figma font-size
                                          fontWeight: FontWeight
                                              .w600, // Semibold = w600
                                          height:
                                              1.4, // 140% = line-height / font-size
                                          letterSpacing: 0, // 0%
                                          color: Colors
                                              .black, // default black (change if needed)
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      Row(
                                        children: [
                                          SvgPicture.asset(AppSvgs.star),
                                          const SizedBox(width: 4),
                                          Text(
                                            driver?.rating?.toString() ?? '4.7',
                                            style: const TextStyle(
                                              fontFamily:
                                                  'Font/Family/Body', // replace with your custom font name
                                              fontSize: 12, // Figma font-size
                                              fontWeight: FontWeight
                                                  .w500, // Medium (500)

                                              letterSpacing: 0, // 0%
                                              color: Colors.grey, // grey color
                                            ),
                                            textAlign: TextAlign
                                                .center, // ✅ text-align: center
                                            textHeightBehavior:
                                                TextHeightBehavior(
                                                  applyHeightToFirstAscent:
                                                      false,
                                                  applyHeightToLastDescent:
                                                      false,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const Spacer(),

                                  /// Action Buttons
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
                                        child: SvgPicture.asset(
                                          AppSvgs.phoneCall,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),
                        // Ride details card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Color(0xff9999999)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Total Fare',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'SF UI Display',
                                    ),
                                  ),
                                  Text(
                                    fare,
                                    style: const TextStyle(
                                      fontFamily: 'SF UI Display',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Divider(color: Color(0xFF9999999)),
                              const SizedBox(height: 12),
                              buildLocationsList(ref),
                              const Divider(color: Color(0xFF9999999)),
                              const SizedBox(height: 12),
                              // Payment method
                              Wrap(
                                children: [
                                  OptionButton2(
                                    icon: AppSvgs.forMe,
                                    label: selectedProfileTypeState.label,
                                    arrowDirection: OptionArrowDirection.down,
                                    onPressed: () async {},
                                    showDividerRight: true,
                                  ),
                                  OptionButton2(
                                    icon: selectedPayMethod.icon,
                                    label: selectedPayMethod.label,
                                    arrowDirection: OptionArrowDirection.down,
                                    onPressed: () {},
                                    showDividerRight: true,
                                  ),
                                  const SizedBox(width: 8),

                                  OptionButton2(
                                    icon: AppSvgs.rideNow,
                                    label: rideOptions.selectedRideTime,
                                    arrowDirection: OptionArrowDirection.down,
                                    onPressed: () async {},
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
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
                        InkWell(
                          onTap: () {
                            // Implement share functionality
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Row(
                              children: const [
                                Text(
                                  'Share Ride Details',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.blue,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.share, size: 16, color: Colors.blue),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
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
          fontSize: 16, // responsive font size (use sp)
          color: const Color(0xFF000000),
        ),
      ),
    );
  }

  Widget _buildLocationWithProgress({
    required String title,
    required String subtitle,
    required Color color,
    required bool showLine,
  }) {
    return Stack(
      children: [
        if (showLine)
          Positioned(
            left: 5,
            top: 15,
            bottom: 0,
            child: Container(
              width: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [color, Colors.grey.shade400],
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 2,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.4),
                      blurRadius: 3,
                      spreadRadius: 0.5,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'SF UI Display',
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                        fontFamily: 'SF UI Display',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildLocationsList(WidgetRef ref) {
    final locationsState = ref.watch(selectedLocationsProvider);
    final locations = <RideLocation>[];
    if (locationsState.pickup != null &&
        (locationsState.pickup!.distance != '0.0' &&
            locationsState.pickup!.distance != '0')) {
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
      if (stop.distance != '0.0' && stop.distance != '0') {
        locations.add(
          RideLocation(
            icon: Icons.circle,
            title: stop.name,
            subtitle: stop.address ?? '',
            distance: stop.distance ?? '',
          ),
        );
      }
    }
    if (locationsState.destination != null &&
        (locationsState.destination!.distance != '0.0' &&
            locationsState.destination!.distance != '0')) {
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

  Widget buildVehicleDetails(WidgetRef ref) {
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
}
