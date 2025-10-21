// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:go_router/go_router.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:quicoo_driver_app/core/constants/static_svg.dart';
// import 'package:quicoo_driver_app/core/navigation/routes.dart';
// import 'package:quicoo_driver_app/features/bookRide/presentation/screens/location_stepper.dart';
// import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';
// import 'package:quicoo_driver_app/features/bookRide/provider/book_ride_provider.dart';
// import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
// import 'package:quicoo_driver_app/features/bookRide/provider/ride_navigation_handler.dart';
// import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
// import 'package:quicoo_driver_app/features/bookRide/provider/ride_progessbar.dart'
//     show RideProgressController, rideProgressProvider;
// import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_manager_provider.dart';
// import 'package:quicoo_driver_app/features/bookRide/provider/select_payment_method_provider.dart';
// import 'package:quicoo_driver_app/features/bookRide/provider/select_profile_type_provider.dart';
// import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
// import 'package:quicoo_driver_app/features/bookRide/provider/selected_vehicle_provider.dart';
// import 'package:quicoo_driver_app/features/map/RideToDestinationScreen.dart';
// import 'package:quicoo_driver_app/features/map/ride_received_screen.dart';
// import 'package:quicoo_driver_app/features/map/ride_to_pickup.dart';
// import 'package:quicoo_driver_app/features/map/shared_ride_map.dart';
// import 'package:latlong2/latlong.dart';
// import '../../provider/ride_status_provider.dart';
// import '../../provider/vehicle_assets_provider.dart';
// import '../../provider/eta_provider.dart';
// import 'package:sizer/sizer.dart';

// class RideStatusScreen extends ConsumerStatefulWidget {
//   const RideStatusScreen({Key? key}) : super(key: key);

//   @override
//   ConsumerState<RideStatusScreen> createState() => _RideStatusScreenState();
// }

// class _RideStatusScreenState extends ConsumerState<RideStatusScreen> {
//   Map<String, dynamic>? _lastRideData;

//   late RideProgressController _progressController;

//   @override
//   void initState() {
//     super.initState();
//     _progressController = RideProgressController();

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _setupRideStatusPolling();

//       // final rideInfo = ref.watch(rideInfoProvider);

//       int arrivingMinutes = 5; // ✅ var ya int use kare
//       // if (rideInfo != null && rideInfo.etaMinutes != null) {
//       //   arrivingMinutes = rideInfo.etaMinutes!;
//       // }

//       // API se aayega, progress start karo
//       _progressController.startProgress(ref, arrivingMinutes);
//     });
//   }

//   @override
//   void dispose() {
//     _progressController.stop();
//     super.dispose();
//   }

//   // Sets up initial ride status polling
//   void _setupRideStatusPolling() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final rideStatusModel = ref.read(rideStatusProvider);
//       final rideGuid = ref.watch(bookRideProvider).data!.data!.rideGuid;
//       if (rideGuid != null) {
//         // Use the centralized manager
//         ref
//             .read(rideStatusManagerProvider.notifier)
//             .startRideStatusPolling(rideGuid);
//       }
//       setState(() {
//         _lastRideData = rideStatusModel?.data?.toJson();
//       });
//     });
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     // No need to start polling here - the manager handles it
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Read data from providers
//     final rideStatusModel = ref.watch(rideStatusProvider);
//     final selectedPayMethod = ref.watch(selectPaymentMethodProvider);
//     final rideOptions = ref.watch(rideOptionsProvider);
//     final selectedProfileTypeState = ref.watch(selectProfileTypeProvider);
//     final vehicle2 = ref.watch(selectedVehicleProvider);
//     // final rideInfo = ref.watch(rideInfoProvider);

//     // Extract data from ride status model
//     final driver = rideStatusModel?.data?.driver;
//     final vehicle = rideStatusModel?.data?.vehicle;
//     final status = rideStatusModel?.data?.status;
//     final fare = "\$${vehicle2!.estimatedFare}";

//     // Calculate ETA - use default value to handle null case
//     int arrivingMinutes = 2; // Default value
//     // if (rideInfo != null && rideInfo.etaMinutes != null) {
//     //   arrivingMinutes = rideInfo.etaMinutes!;
//     // }

//     // Handle navigation based on status
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       handleRideStatusNavigation(context, status, ref);
//     });

//     // Get OTP from bookRideProvider
//     final otp = ref.watch(bookRideProvider).otp ?? '----';

//     return Scaffold(
//       body: Stack(
//         children: [
//           Positioned.fill(child: RideToDestinationScreen()),

//           // Bottom sheet with ride details
//           _buildDraggableBottomSheet(
//             driver: driver,
//             vehicle: vehicle,
//             vehicle2: vehicle2,
//             fare: fare,
//             status: status,
//             arrivingMinutes: arrivingMinutes,
//             otp: otp,
//             selectedPayMethod: selectedPayMethod,
//             rideOptions: rideOptions,
//             selectedProfileTypeState: selectedProfileTypeState,
//           ),
//         ],
//       ),
//     );
//   }

//   // Calculate the time remaining to destination
//   int _calculateArrivingMinutes() {
//     int arrivingMinutes = 2; // Default value
//     try {
//       final bookedAtStr = _lastRideData?['bookedAt'];
//       final arrivedAtStr = _lastRideData?['arrivedAt'];

//       if (bookedAtStr != null &&
//           bookedAtStr.isNotEmpty &&
//           arrivedAtStr != null &&
//           arrivedAtStr.isNotEmpty) {
//         final booked = DateTime.parse(bookedAtStr);
//         final arrived = DateTime.parse(arrivedAtStr);
//         arrivingMinutes = arrived.difference(booked).inMinutes;
//         if (arrivingMinutes < 1) arrivingMinutes = 1;
//       }
//     } catch (e) {
//       // Use default value if calculation fails
//     }
//     return arrivingMinutes;
//   }

//   // Build the draggable bottom sheet
//   Widget _buildDraggableBottomSheet({
//     required dynamic driver,
//     required dynamic vehicle,
//     required dynamic vehicle2,
//     required String fare,
//     required String? status,
//     required int arrivingMinutes,
//     required String otp,
//     required dynamic selectedPayMethod,
//     required dynamic rideOptions,
//     required dynamic selectedProfileTypeState,
//   }) {
//     return DraggableScrollableSheet(
//       initialChildSize: 0.65,
//       minChildSize: 0.35,
//       maxChildSize: 0.85,
//       builder: (context, scrollController) {
//         return Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.1),
//                 blurRadius: 10,
//                 offset: const Offset(0, -2),
//               ),
//             ],
//           ),
//           child: SingleChildScrollView(
//             controller: scrollController,
//             child: Padding(
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 16.0,
//                 vertical: 8,
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Handle bar
//                   _buildHandleBar(),

//                   // ETA header
//                   _buildETAHeader(arrivingMinutes),

//                   // Progress indicator
//                   _buildProgressIndicator(),

//                   // Vehicle and driver card
//                   _buildVehicleAndDriverCard(vehicle, vehicle2, driver),

//                   SizedBox(height: 12),

//                   // Fare and ride details
//                   _buildRideDetailsCard(
//                     fare,
//                     selectedProfileTypeState,
//                     selectedPayMethod,
//                   ),

//                   SizedBox(height: 12),

//                   // Manage ride button
//                   _buildManageRideButton(),

//                   // Share ride details
//                   _buildShareRideDetails(),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   // Build the handle bar at the top of the bottom sheet
//   Widget _buildHandleBar() {
//     return Center(
//       child: Container(
//         width: 40,
//         height: 4,
//         margin: const EdgeInsets.only(bottom: 12),
//         decoration: BoxDecoration(
//           color: Colors.grey[300],
//           borderRadius: BorderRadius.circular(2.5),
//         ),
//       ),
//     );
//   }

//   // Build the ETA header section
//   Widget _buildETAHeader(int arrivingMinutes) {
//     // Get locations from provider
//     final locations = ref.watch(selectedLocationsProvider);
//     final currentLocation = ref.watch(locationProvider);

//     // Check if we have both current location and destination
//     if (currentLocation.position != null &&
//         locations.destination != null &&
//         locations.destination!.latitude != null &&
//         locations.destination!.longitude != null) {
//       // Current position and destination as LatLng
//       final currentPos = LatLng(
//         currentLocation.position!.latitude,
//         currentLocation.position!.longitude,
//       );
//       final destPos = LatLng(
//         locations.destination!.latitude!,
//         locations.destination!.longitude!,
//       );

//       // Calculate ETA using the provider
//       final etaAsync = ref.watch(
//         etaProvider((origin: currentPos, destination: destPos)),
//       );

//       return etaAsync.when(
//         data: (minutes) => _buildETADisplay(minutes),
//         loading: () => _buildLoadingETADisplay(),
//         error: (_, __) => _buildETADisplay(arrivingMinutes),
//       );
//     }

//     // Fallback to original implementation
//     return _buildETADisplay(arrivingMinutes);
//   }

//   // Helper method to build ETA display
//   Widget _buildETADisplay(int minutes) {
//     return Row(
//       children: [
//         Expanded(
//           child: Text(
//             'Reaching destination in next',
//             style: const TextStyle(
//               fontFamily: "SF UI Display",
//               fontWeight: FontWeight.w500,
//               fontSize: 19,
//               height: 1.25,
//               color: Color(0xFF212121),
//             ),
//           ),
//         ),
//         Container(
//           width: 40,
//           height: 40,
//           padding: const EdgeInsets.all(2),
//           decoration: BoxDecoration(
//             color: const Color(0xFFE3FFA8),
//             borderRadius: BorderRadius.circular(4),
//             border: Border.all(color: const Color(0xFF66B447)),
//           ),
//           child: Center(
//             child: Text(
//               '$minutes\nmin',
//               textAlign: TextAlign.center,
//               softWrap: true,
//               maxLines: 2,
//               style: const TextStyle(
//                 fontFamily: "SF UI Display",
//                 fontWeight: FontWeight.w500,
//                 fontSize: 14,
//                 height: 1.0,
//                 color: Color(0xFF212121),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // Helper method to build loading ETA display
//   Widget _buildLoadingETADisplay() {
//     return Row(
//       children: [
//         Expanded(
//           child: Text(
//             'Reaching destination',
//             style: const TextStyle(
//               fontFamily: "SF UI Display",
//               fontWeight: FontWeight.w500,
//               fontSize: 19,
//             ),
//           ),
//         ),
//         Container(
//           width: 48,
//           height: 32,
//           decoration: BoxDecoration(
//             color: Color(0xff66B447),
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(color: Color(0xFF66B447)),
//           ),
//           child: Center(
//             child: SizedBox(
//               width: 15,
//               height: 15,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // Build the progress indicator
//   Widget _buildProgressIndicator() {
//     final progress = ref.watch(rideProgressProvider);
//     return Padding(
//       padding: const EdgeInsets.only(top: 8, bottom: 16),
//       child: LinearProgressIndicator(
//         value: progress,
//         backgroundColor: Color(0xFFE0E0E0),
//         valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFCCFF00)),
//         minHeight: 4,
//       ),
//     );
//   }

//   // Build the vehicle and driver card
//   Widget _buildVehicleAndDriverCard(
//     dynamic vehicle,
//     dynamic vehicle2,
//     dynamic driver,
//   ) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//       decoration: BoxDecoration(
//         border: Border.all(color: const Color(0xFF999999), width: 1),
//         borderRadius: BorderRadius.circular(2.h),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildVehicleTypeAndImage(vehicle, vehicle2),
//           SizedBox(height: 3),
//           _buildVehicleDetails(vehicle),
//           SizedBox(height: 3),
//           Divider(color: const Color(0xFFE9E9E9), thickness: 2),
//           _buildDriverInfo(driver),
//         ],
//       ),
//     );
//   }

//   // Build the vehicle type and image section
//   Widget _buildVehicleTypeAndImage(dynamic vehicle, dynamic vehicle2) {
//     final vehicleAssets = ref.watch(vehicleAssetsProvider);
//     return Row(
//       children: [
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             border: Border.all(width: 1, color: const Color(0XFF000000)),
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
//             child: Text(
//               vehicle?.vehicleModel ?? 'Q-Flexi',
//               style: const TextStyle(
//                 fontFamily: 'SF UI Display',
//                 fontSize: 10,
//                 fontWeight: FontWeight.w500,
//                 color: Colors.black,
//               ),
//             ),
//           ),
//         ),
//         Spacer(),
//         Image.asset(
//           VehicleAssets.getAssetForType(vehicle2.vehicleType ?? 'Q-Comfort'),
//           height: 89,
//           width: 133,
//           fit: BoxFit.contain,
//         ),
//       ],
//     );
//   }

//   // Build the vehicle details section
//   Widget _buildVehicleDetails(dynamic vehicle) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           vehicle?.vehicleRegNumber ?? '',
//           style: const TextStyle(
//             fontFamily: 'SF UI Display',
//             fontSize: 22,
//             fontWeight: FontWeight.w500,
//             height: 14 / 22,
//             letterSpacing: 0,
//             color: Colors.black,
//           ),
//         ),
//         SizedBox(height: 1.h),
//         Text(
//           '${vehicle?.makeName ?? ''} ${vehicle?.vehicleModel ?? ''} • ${vehicle?.vehicleColor ?? ''}',
//           style: const TextStyle(
//             fontFamily: 'SF UI Display',
//             fontSize: 12,
//             fontWeight: FontWeight.w500,
//             height: 14 / 12,
//             letterSpacing: 0,
//             color: Colors.black,
//           ),
//         ),
//       ],
//     );
//   }

//   // Build the driver info section
//   Widget _buildDriverInfo(dynamic driver) {
//     return Row(
//       children: [
//         // Driver Profile
//         ClipOval(
//           child: driver?.profilePic != null && driver!.profilePic!.isNotEmpty
//               ? Image.network(
//                   driver.profilePic!,
//                   height: 40,
//                   width: 40,
//                   fit: BoxFit.cover,
//                   errorBuilder: (_, __, ___) =>
//                       Icon(Icons.person, size: 40, color: Colors.grey[400]),
//                 )
//               : Image.asset(
//                   'assets/images/user_profile.png',
//                   height: 40,
//                   width: 40,
//                   fit: BoxFit.cover,
//                 ),
//         ),

//         const SizedBox(width: 12),

//         // Driver Name + Rating
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               '${driver?.firstName ?? ''} ${driver?.lastName ?? ''}',
//               style: const TextStyle(
//                 fontFamily: 'Font/Family/Title',
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//                 height: 1.4,
//                 letterSpacing: 0,
//                 color: Colors.black,
//               ),
//             ),
//             Row(
//               children: [
//                 SvgPicture.asset(AppSvgs.star),
//                 const SizedBox(width: 4),
//                 Text(
//                   driver?.rating?.toString() ?? '',
//                   style: const TextStyle(
//                     fontFamily: 'Font/Family/Body',
//                     fontSize: 12,
//                     fontWeight: FontWeight.w500,
//                     letterSpacing: 0,
//                     color: Colors.grey,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),

//         const Spacer(),

//         // Action Buttons
//         Row(
//           children: [
//             Container(
//               height: 36,
//               width: 36,
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: Color(0xffE9E9E9),
//                 shape: BoxShape.circle,
//               ),
//               child: SvgPicture.asset(AppSvgs.chat),
//             ),
//             const SizedBox(width: 12),
//             Container(
//               height: 36,
//               width: 36,
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: Color(0xffE9E9E9),
//                 shape: BoxShape.circle,
//               ),
//               child: SvgPicture.asset(AppSvgs.phoneCall),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   // Build ride details card
//   Widget _buildRideDetailsCard(
//     String fare,
//     dynamic selectedProfileTypeState,
//     dynamic selectedPayMethod,
//   ) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         border: Border.all(color: Color(0xff9999999)),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Fare
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 'Total Fare',
//                 style: TextStyle(
//                   fontFamily: 'Font/Family/Title',
//                   fontWeight: FontWeight.w600,
//                   fontSize: 14,
//                   height: 1.4,
//                   letterSpacing: 0.0,
//                   color: Colors.black,
//                 ),
//               ),
//               Text(
//                 fare,
//                 style: TextStyle(
//                   fontFamily: 'Font/Family/Title',
//                   fontWeight: FontWeight.w600,
//                   fontSize: 14,
//                   height: 1.4,
//                   letterSpacing: 0.0,
//                   color: Colors.black,
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 16),
//           Container(
//             width: double.infinity,
//             height: 2,
//             color: const Color(0xFFE9E9E9),
//           ),

//           // Location stepper
//           LocationStepper(locationsState: ref.read(selectedLocationsProvider)),

//           const SizedBox(height: 16),
//           Container(
//             width: double.infinity,
//             height: 2,
//             color: const Color(0xFFE9E9E9),
//           ),
//           const SizedBox(height: 12),

//           // Payment and profile options
//           Row(
//             children: [
//               Expanded(
//                 child: OptionButton2(
//                   icon: AppSvgs.forMe,
//                   label: selectedProfileTypeState.label,
//                   onPressed: () async {},
//                   showDividerRight: false,
//                 ),
//               ),
//               // Centered divider
//               Container(
//                 margin: const EdgeInsets.symmetric(horizontal: 8),
//                 height: 40,
//                 width: 2,
//                 color: Colors.grey.shade300,
//               ),
//               Expanded(
//                 child: OptionButton2(
//                   icon: selectedPayMethod.icon,
//                   label: selectedPayMethod.label,
//                   onPressed: () {},
//                   showDividerRight: false,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   // Manage ride button component
//   Widget _buildManageRideButton() {
//     return Padding(
//       padding: const EdgeInsets.only(top: 12, bottom: 8),
//       child: Material(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         elevation: 0,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(12),
//           hoverColor: Colors.grey[100],
//           splashColor: Colors.grey[200],
//           highlightColor: Colors.grey[50],
//           onTap: () {
//             context.push(
//               AppRoutes.manageRideScreen,
//               extra: ref.read(selectedLocationsProvider),
//             );
//           },
//           child: Container(
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.white),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: ListTile(
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               tileColor: Colors.transparent,
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 16,
//                 vertical: 4,
//               ),
//               title: Text(
//                 'Manage Ride',
//                 style: TextStyle(
//                   color: Colors.grey[800],
//                   fontWeight: FontWeight.w600,
//                   fontSize: 15,
//                 ),
//               ),
//               trailing: Icon(
//                 Icons.chevron_right,
//                 color: Colors.grey[600],
//                 size: 20,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // Build the share ride details button
//   Widget _buildShareRideDetails() {
//     return InkWell(
//       onTap: () {
//         // Implement share functionality
//       },
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 16.0),
//         child: Row(
//           children: const [
//             Text(
//               'Share Ride Details',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w500,
//                 color: Colors.blue,
//               ),
//             ),
//             SizedBox(width: 8),
//             Icon(Icons.share, size: 16, color: Colors.blue),
//           ],
//         ),
//       ),
//     );
//   }
// }
