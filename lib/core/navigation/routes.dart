import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_addrees_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/screens/comming_soon_screen.dart';
import 'package:quicoo_driver_app/features/map/widgets/fullscreenmap.dart' show FullScreenMapScreen;
import 'package:quicoo_driver_app/features/profile/screen/upload_profile_photo_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/models/ride_status_modal.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/location_stepper.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/dashboard/screens/dashboard_screen.dart';

import 'package:quicoo_driver_app/features/map/ride_to_pickup.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/my_activity_screen.dart';
import 'package:sizer/sizer.dart';

import 'package:quicoo_driver_app/features/auth/screens/otp_verification_screen.dart';
import 'package:quicoo_driver_app/features/auth/screens/set_password_screen.dart';
import 'package:quicoo_driver_app/features/auth/screens/set_profile_screen.dart';

import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_stop_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/choose_ride_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/fare_breakup_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/manage_ride_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/more_fare_information_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/payment_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_booking_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_confimation.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_location_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_reserved_screen.dart';

import 'package:quicoo_driver_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:quicoo_driver_app/features/onboarding/presentation/screens/welcome_screen.dart';

import 'package:quicoo_driver_app/features/profile/screen/set_update_profile_screen.dart';
import 'package:quicoo_driver_app/features/splash_screen.dart';

import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_completed_screen.dart';

class AppRouter {
  static router(String initialLocation) => GoRouter(
    initialLocation: initialLocation.withLeadingSlash(),
    routes: [
      GoRoute(
        name: AppRoutes.splash,
        path: AppRoutes.splash.withLeadingSlash(),
        builder: (context, state) => SplashScreen(),
      ),

      GoRoute(
        name: AppRoutes.onboarding,
        path: AppRoutes.onboarding.withLeadingSlash(),
        builder: (context, state) => OnboardingScreen(),
      ),
      GoRoute(
        name: AppRoutes.welcome,
        path: AppRoutes.welcome.withLeadingSlash(),
        builder: (context, state) => WelcomeScreen(),
      ),

      GoRoute(
        name: AppRoutes.otpVerification,
        path: AppRoutes.otpVerification.withLeadingSlash(),
        builder: (context, state) {
          final otpVerificationScreenParam =
              state.extra as OtpVerificationScreenParams;
          return OtpVerificationScreen(
            otpVerificationScreenParams: otpVerificationScreenParam,
          );
        },
      ),
      GoRoute(
        name: AppRoutes.setPassword,
        path: AppRoutes.setPassword.withLeadingSlash(),
        builder: (context, state) => SetPasswordScreen(),
      ),
      GoRoute(
        name: AppRoutes.setProfile,
        path: AppRoutes.setProfile.withLeadingSlash(),
        builder: (context, state) => SetProfileScreen(),
      ),

      GoRoute(
        name: AppRoutes.setUpdateProfileScreen,
        path: AppRoutes.setUpdateProfileScreen.withLeadingSlash(),
        builder: (context, state) {
          final showSkip = state.extra as bool? ?? true;
          return  SetUpdateProfileScreen(showSkip: showSkip);
        },
      ),

      GoRoute(
        name: AppRoutes.chooseRideScreen,
        path: AppRoutes.chooseRideScreen.withLeadingSlash(),
        builder: (context, state) {
          final coordinates = state.extra as List<CoordinateInfo>;
          return ChooseRideScreen(coordinates: coordinates);
        },
      ),
      GoRoute(
        name: MyActivityScreen.routeName,
        path: MyActivityScreen.routeName.withLeadingSlash(),
        builder: (context, state) => MyActivityScreen(),
      ),
      GoRoute(
        name: AppRoutes.fareInfoScreen,
        path: AppRoutes.fareInfoScreen.withLeadingSlash(),
        builder: (context, state) =>
            FareInfoScreen(extraData: state.extra as Map<String, dynamic>?),
      ),
      GoRoute(
        name: AppRoutes.fareBreakUpScreen,
        path: AppRoutes.fareBreakUpScreen.withLeadingSlash(),
        builder: (context, state) =>
            FareBreakupScreen(extraData: state.extra as Map<String, dynamic>?),
      ),
      GoRoute(
        name: AppRoutes.paymentOptionsScreen,
        path: AppRoutes.paymentOptionsScreen.withLeadingSlash(),
        builder: (context, state) {
          // Fix: Defensive check for extra type
          String currentPaymentMethod = 'Google Pay';
          String? selectedMethodId;
          final extra = state.extra;
          if (extra is Map<String, dynamic>) {
            currentPaymentMethod =
                extra['currentPaymentMethod'] ?? 'Google Pay';
            selectedMethodId = extra['selectedMethodId'];
          } else if (extra is Map<String, String>) {
            currentPaymentMethod =
                extra['currentPaymentMethod'] ?? 'Google Pay';
            selectedMethodId = extra['selectedMethodId'];
          } else if (extra is String) {
            currentPaymentMethod = extra;
          }
          return PaymentOptionsScreen(
            currentPaymentMethod: currentPaymentMethod,
            // selectedMethodId: selectedMethodId,
          );
        },
      ),
      GoRoute(
        name: AppRoutes.rideLocationScreen,
        path: AppRoutes.rideLocationScreen.withLeadingSlash(),
        builder: (context, state) {
          final extras = state.extra;
          bool showRatingFlow = false;
          String? rideGuid;
          String? driverName;

          if (extras is Map<String, dynamic>) {
            showRatingFlow = extras["showRatingFlow"] as bool? ?? false;
            rideGuid = extras["rideGuid"] as String?;
            driverName = extras["driverName"] as String?;
          }

          return RideLocationScreen(
            showRatingFlow: showRatingFlow,
            rideGuid: rideGuid,
            driverName: driverName,
          );
        },
      ),

      GoRoute(
        name: AppRoutes.rideBookScreen,
        path: AppRoutes.rideBookScreen.withLeadingSlash(),
        builder: (context, state) =>
            RideBookingScreen(pickupLocation: state.extra as String?),
      ),
      GoRoute(
        name: AppRoutes.addStopScreen,
        path: AppRoutes.addStopScreen.withLeadingSlash(),
        builder: (context, state) {
          final params = state.extra as Map<String, dynamic>;
          return AddStopsScreen();
        },
      ),

      GoRoute(
        name: AppRoutes.rideConfirmScreen,
        path: AppRoutes.rideConfirmScreen.withLeadingSlash(),
        builder: (context, state) => RideConfirmationScreen(),
      ),

      GoRoute(
        name: AppRoutes.rideFindingScreen,
        path: AppRoutes.rideFindingScreen.withLeadingSlash(),
        builder: (context, state) => Sizer(
          builder: (context, orientation, deviceType) {
            // final BookingResponseModel extraData = BookingResponseModel();
            // return RideFindingScreen(rideData: extraData);
            return DriverTrackingScreen(
              // rideId:"a9e585096f9346eafcca9fbccb44ee0a"
              rideId: state.extra as String,
            );
          },
        ),
      ),
      // GoRoute(
      //   name: AppRoutes.rideStatusScreen,
      //   path: AppRoutes.rideStatusScreen.withLeadingSlash(),
      //   builder: (context, state) => Sizer(
      //     builder: (context, orientation, deviceType) {
      //       final isHistory = state.extra as bool? ?? true;
      //       return UserRideMap(isHistory: isHistory);
      //     },
      //   ),
      // ),
      GoRoute(
        name: AppRoutes.manageRideScreen,
        path: AppRoutes.manageRideScreen.withLeadingSlash(),
        builder: (context, state) => const ManageRideScreen(),
      ),
      GoRoute(
        name: AppRoutes.rideReservedScreen,
        path: AppRoutes.rideReservedScreen.withLeadingSlash(),
        builder: (context, state) => const RideReservedScreen(),
      ),
      GoRoute(
        name: AppRoutes.rideCompletedScreen,
        path: AppRoutes.rideCompletedScreen.withLeadingSlash(),
        builder: (context, state) {
          // Handle null or invalid extra gracefully
          final rideData = state.extra is RideStatusModel
              ? state.extra as RideStatusModel
              : RideStatusModel();
          return RideCompletedScreen(rideData: rideData);
        },
      ),

      GoRoute(
        name: AppRoutes.locationStepper,
        path: AppRoutes.locationStepper.withLeadingSlash(),
        builder: (context, state) => LocationStepper(
          locationsState: state.extra as SelectedLocationsState,
        ),
      ),

      GoRoute(
        name: AppRoutes.uploadProfilePicture,
        path: AppRoutes.uploadProfilePicture.withLeadingSlash(),
        builder: (context, state) => UploadProfilePhotoScreen(),
      ),

      // GoRoute(
      //   path: AppRoutes.rideToPickupScreen.withLeadingSlash(),
      //   name: AppRoutes.rideToPickupScreen,
      //   builder: (context, state) {
      //     String? rideGuid;

      //     // check type safety
      //     if (state.extra is Map<String, dynamic>) {
      //       rideGuid =
      //           (state.extra as Map<String, dynamic>)['rideGuid'] as String?;
      //     } else if (state.extra is String) {
      //       rideGuid = state.extra as String?;
      //     }

      //     return UserRideMap(isHistory: false, rideGuid: rideGuid);
      //   },
      // ),
      GoRoute(
        name: AppRoutes.dashboard,
        path: AppRoutes.dashboard.withLeadingSlash(),
        builder: (context, state) => DashboardScreen(),
      ),
      GoRoute(
        name: MyActivityScreen.routeName.withLeadingSlash(),
        path: MyActivityScreen.routeName,
        builder: (context, state) => MyActivityScreen(),
      ),
      GoRoute(
        path: AppRoutes.comingSoon,
        builder: (context, state) {
          final serviceName = state.extra as String? ?? "Coming Soon";
          return ComingSoonScreen(serviceName: serviceName);
        },
      ),
      GoRoute(
        path: '/add-address',
        builder: (context, state) => const AddAddressScreen(),
      ),
      GoRoute(
        path: '/fullscreen-map',
        builder: (context, state) {
          final Map<String, dynamic> extra = state.extra as Map<String, dynamic>;
          return FullScreenMapScreen(
            coordinates: extra['coordinates'] as List<LatLng>,
            currentLocation: extra['currentLocation'] as LatLng,
          );
        },
      ),
    ],
  );
}

class AppRoutes {
  static const String splash = 'splash';
  static const String welcome = 'welcome';
  static const String comingSoon = '/coming-soon';

  static const String setPassword = 'setPassword';
  static const String setProfile = 'setProfile';
  static const String chooseYourCity = 'chooseYourCity';
  static const String onGoingContribution = 'onGoingContribution';
  static const String chooseYourEarningStyle = 'chooseYourEarningStyle';
  static const String completeYourProfile = 'completeYourProfile';

  static const String signup = 'signup';
  static const String otpVerification = 'otpVerification';
  static const String home = 'home';

  static const String onboarding = 'onboarding';
  static const String setUpdateProfileScreen = 'SetUpdateProfileScreen';

  static const String termsandConditions = 'termsandConditions';
  static const String termsandConditionView = 'termsandConditionView';

  static const String goToArea = 'goToArea';
  static const String uploadProfilePicture = 'uploadProfilePicture';
  static const String uploadDriverLicense = 'uploadDriverLicense';
  static const String uploadProofOfIdentity = 'uploadProofOfIdentity';
  static const String uploadVevoCheck = 'uploadVevoCheck';
  static const String uploadDriverAccreditation = 'uploadDriverAccreditation';
  static const String uploadCPVR = 'uploadCPVR';
  static const String uploadVehicleInspectionReport =
      'uploadVehicleInspectionReport';
  static const String uploadVehicleInsurance = 'uploadVehicleInsurance';
  static const String uploadPoliceCheck = 'uploadPoliceCheck';
  static const String uploadABN = 'uploadABN';
  static const String uploadBankingDetails = 'uploadBankingDetails';
  static const String uploadVehicleDetails = 'uploadVehicleDetails';
  static const String uploadDriverSafetyEducation =
      'uploadDriverSafetyEducation';

  static const String emergencyScreen = 'emergencyScreen';
  static const String proofOfTripScreen = 'proofOfTripScreen';
  static const String waybillScreen = 'waybillScreen';

  static const String takeABreakScreen = 'takeABreakScreen';

  static const String rideLocationScreen = 'rideLocationScreen';
  static const String rideBookScreen = 'rideBookScreen';
  static const String addStopScreen = 'addStopScreen';
  static const String chooseRideScreen = 'chooseRideScreen';
  static const String fareInfoScreen = 'fareInfoScreen';
  static const String fareBreakUpScreen = 'fareBreakUpScreen';
  static const String paymentOptionsScreen = 'paymentOptionsScreen';
  static const String rideConfirmScreen = 'rideConfirmScreen';
  static const String rideStatusScreen = 'rideStatusScreen';
  static const String rideFindingHistoryScreen = 'rideFindingHistoryScreen';
  static const String rideFindingScreen = 'rideFindingScreen';
  static const String activeRideScreen = 'activeRideScreen';
  static const String historyRideScreen = 'historyRideScreen';

  static const String manageRideScreen = 'manageRideScreen';
  static const String rideReservedScreen = 'rideReservedScreen';
  static const String rideDriverAssignedScreen = 'rideDriverAssignedScreen';
  static const String rideCompletedScreen = 'rideCompletedScreen';
  static const String locationStepper = 'locationStepper';
  static const String rideReceivedScreen = 'rideReceivedScreen';
  static const String rideToPickupScreen = 'rideToPickupScreen';
  static const String rideToDestinationScreen = 'rideToDestinationScreen';
  static const String userRideMapHistory = 'userRideMapHistory';

  static const String dashboard = 'dashboard';
}

extension AddLeadingSlash on String {
  String withLeadingSlash() {
    return startsWith('/') ? this : '/$this';
  }
}

extension GoRouterExtension on GoRouter {
  String? get currentRouteName =>
      routerDelegate.currentConfiguration.last.route.name;
}
