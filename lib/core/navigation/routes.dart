import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/features/auth/models/tern_and_condition_documents.dart';
import 'package:quicoo_driver_app/features/bookRide/models/booking_respones_modal.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle_request.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/location_stepper.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:quicoo_driver_app/features/map/RideToDestinationScreen.dart';
import 'package:quicoo_driver_app/features/map/ride_received_screen.dart';
import 'package:quicoo_driver_app/features/map/ride_to_pickup.dart';
import 'package:sizer/sizer.dart';

import 'package:quicoo_driver_app/features/auth/screens/otp_verification_screen.dart';
import 'package:quicoo_driver_app/features/auth/screens/set_password_screen.dart';
import 'package:quicoo_driver_app/features/auth/screens/set_profile_screen.dart';
import 'package:quicoo_driver_app/features/auth/screens/sign_up_screen.dart';
import 'package:quicoo_driver_app/features/auth/screens/term_and_condition_view_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_stop_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/choose_ride_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/fare_breakup_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/manage_ride_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/more_fare_information_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/payment_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_assigned_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_booking_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_confimation.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_finding_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_location_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_reserved_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_ongoing_screen.dart';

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
        name: AppRoutes.signup,
        path: AppRoutes.signup.withLeadingSlash(),
        builder: (context, state) => SignupScreen(),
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
        name: AppRoutes.termsandConditionView,
        path: AppRoutes.termsandConditionView.withLeadingSlash(),

        builder: (context, state) {
          // final onBack = (state.extra as Map<String, String>)["onBack"];
          return TermAndConditionViewScreen(doc: state.extra as DriverDocument);
        },
      ),

      GoRoute(
        name: AppRoutes.setUpdateProfileScreen,
        path: AppRoutes.setUpdateProfileScreen.withLeadingSlash(),
        builder: (context, state) =>
            SetUpdateProfileScreen(countreCode: state.extra as String?),
      ),

      GoRoute(
        name: AppRoutes.chooseRideScreen,
        path: AppRoutes.chooseRideScreen.withLeadingSlash(),
        builder: (context, state) {
          final coordinates = state.extra as List<Coordinate>;
          return ChooseRideScreen(coordinates: coordinates);
        },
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
        builder: (context, state){
          return RideLocationScreen(showRatingFlow: state.extra as bool? ?? false);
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
          return AddStopsScreen(
            // pickupLocation: params['pickupLocation'] as String,
            // destinationLocation: params['destinationLocation'] as String,
            // pickupCoordinates: params['pickupCoordinates'] as Coordinate,
            // destinationCoordinates: params['destinationCoordinates'] as Coordinate,
          );
        },
      ),

      GoRoute(
        name: AppRoutes.rideConfirmScreen,
        path: AppRoutes.rideConfirmScreen.withLeadingSlash(),
        builder: (context, state) => RideConfirmationScreen(),
      ),
      GoRoute(
        name: AppRoutes.rideDriverAssignedScreen,
        path: AppRoutes.rideDriverAssignedScreen.withLeadingSlash(),
        builder: (context, state) => RideDriverAssignedScreen(),
      ),
      GoRoute(
        name: AppRoutes.rideFindingScreen,
        path: AppRoutes.rideFindingScreen.withLeadingSlash(),
        builder: (context, state) => Sizer(
          builder: (context, orientation, deviceType) {
            final params = state.extra == null
                ? BookingResponseModel()
                : state.extra as BookingResponseModel;
            return RideFindingScreen(rideData: params);
          },
        ),
      ),
      GoRoute(
        name: AppRoutes.rideStatusScreen,
        path: AppRoutes.rideStatusScreen.withLeadingSlash(),
        builder: (context, state) => Sizer(
          builder: (context, orientation, deviceType) {
            return RideStatusScreen();
          },
        ),
      ),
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
        builder: (context, state) =>
            RideCompletedScreen(rideData: state.extra as Map<String, dynamic>?),
      ),
      GoRoute(
        name: AppRoutes.locationStepper,
        path: AppRoutes.locationStepper.withLeadingSlash(),
        builder: (context, state) => LocationStepper(
          locationsState: state.extra as SelectedLocationsState,
        ),
      ),
      GoRoute(
        name: AppRoutes.rideReceivedScreen,
        path: AppRoutes.rideReceivedScreen.withLeadingSlash(),
        builder: (context, state) => const RideReceivedScreen(),
      ),
      GoRoute(
        path: AppRoutes.rideToPickupScreen.withLeadingSlash(),
        name: AppRoutes.rideToPickupScreen,
        builder: (context, state) => RideToPickupScreen(),
      ),
      GoRoute(
        path: AppRoutes.rideToDestinationScreen.withLeadingSlash(),
        name: AppRoutes.rideToDestinationScreen,
        builder: (context, state) => RideToDestinationScreen(),
      ),
    ],
  );
}

class AppRoutes {
  static const String splash = 'splash';
  static const String welcome = 'welcome';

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
  static const String rideFindingScreen = 'rideFindingScreen';
  static const String manageRideScreen = 'manageRideScreen';
  static const String rideReservedScreen = 'rideReservedScreen';
  static const String rideDriverAssignedScreen = 'rideDriverAssignedScreen';
  static const String rideCompletedScreen = 'rideCompletedScreen';
  static const String locationStepper = 'locationStepper';
  static const String rideReceivedScreen = 'rideReceivedScreen';
  static const String rideToPickupScreen = 'rideToPickupScreen';
  static const String rideToDestinationScreen = 'rideToDestinationScreen';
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
