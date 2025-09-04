import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/choose_earning_style.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/choose_your_city.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/complete_your_profile_screen.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_abn.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_banking_details.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_cpvr.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_driver_acc_screen.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_driver_license.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_driver_safety_education.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_police_check.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_profile_photo_screen.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_proof_identity.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_vehicle_detail.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_vehicle_inspection_report.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_vehicle_insurance.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/document_flow/upload_vevo_check.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/ongoing_contribution.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/set_password_screen.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/set_profile_screen.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/terms_and_condition_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/screens/add_stop_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/screens/choose_ride_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/screens/fare_breakup_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/screens/more_fare_information_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/screens/payment_opsions_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/screens/ride_booking_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/screens/ride_location_screen.dart';
import 'package:quicoo_driver_app/features/home/presentation/screens/home_screen.dart';
import 'package:quicoo_driver_app/features/home/presentation/screens/servicepointers/emergency_screen.dart';
import 'package:quicoo_driver_app/features/home/presentation/screens/servicepointers/go_to_area_screen.dart';
import 'package:quicoo_driver_app/features/home/presentation/screens/servicepointers/proof_of_trip_screen.dart';
import 'package:quicoo_driver_app/features/home/presentation/screens/servicepointers/take_a_break_screen.dart';
import 'package:quicoo_driver_app/features/home/presentation/screens/servicepointers/waybill_screen.dart';
import 'package:quicoo_driver_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:quicoo_driver_app/features/onboarding/presentation/screens/welcome_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: AppRoutes.rideLocationScreen.withLeadingSlash(),
    routes: [
      GoRoute(
        name: AppRoutes.home,
        path: AppRoutes.home.withLeadingSlash(),
        builder: (context, state) => HomeScreen(),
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
        name: AppRoutes.chooseYourCity,
        path: AppRoutes.chooseYourCity.withLeadingSlash(),
        builder: (context, state) => ChooseYourCityScreen(),
      ),
      GoRoute(
        name: AppRoutes.termsandConditions,
        path: AppRoutes.termsandConditions.withLeadingSlash(),

        builder: (context, state) {
          final onBack = (state.extra as Map<String, String>)["onBack"];
          return TermsAndConditionScreen(onBackPath: onBack ?? "");
        },
      ),
      GoRoute(
        name: AppRoutes.onGoingContribution,
        path: AppRoutes.onGoingContribution.withLeadingSlash(),
        builder: (context, state) => OngoingContributionScreen(),
      ),
      GoRoute(
        name: AppRoutes.chooseYourEarningStyle,
        path: AppRoutes.chooseYourEarningStyle.withLeadingSlash(),
        builder: (context, state) => ChooseEarningStyleScreen(),
      ),
      GoRoute(
        name: AppRoutes.completeYourProfile,
        path: AppRoutes.completeYourProfile.withLeadingSlash(),
        builder: (context, state) => CompleteYourProfileScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadProfilePicture,
        path: AppRoutes.uploadProfilePicture.withLeadingSlash(),
        builder: (context, state) => UploadProfilePhotoScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadDriverLicense,
        path: AppRoutes.uploadDriverLicense.withLeadingSlash(),
        builder: (context, state) => UploadDriverLicenseScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadProofOfIdentity,
        path: AppRoutes.uploadProofOfIdentity.withLeadingSlash(),
        builder: (context, state) => UploadProofIdentityScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadVevoCheck,
        path: AppRoutes.uploadVevoCheck.withLeadingSlash(),
        builder: (context, state) => UploadVevoCheckScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadDriverAccreditation,
        path: AppRoutes.uploadDriverAccreditation.withLeadingSlash(),
        builder: (context, state) => UploadDriverAccScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadCPVR,
        path: AppRoutes.uploadCPVR.withLeadingSlash(),
        builder: (context, state) => UploadCpvrScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadVehicleInspectionReport,
        path: AppRoutes.uploadVehicleInspectionReport.withLeadingSlash(),
        builder: (context, state) => UploadVehicleInspectionReportScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadVehicleInsurance,
        path: AppRoutes.uploadVehicleInsurance.withLeadingSlash(),
        builder: (context, state) => UploadVehicleInsuranceScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadPoliceCheck,
        path: AppRoutes.uploadPoliceCheck.withLeadingSlash(),
        builder: (context, state) => UploadPoliceCheckScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadABN,
        path: AppRoutes.uploadABN.withLeadingSlash(),
        builder: (context, state) => UploadAbnScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadBankingDetails,
        path: AppRoutes.uploadBankingDetails.withLeadingSlash(),
        builder: (context, state) => UploadBankingDetailsScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadVehicleDetails,
        path: AppRoutes.uploadVehicleDetails.withLeadingSlash(),
        builder: (context, state) => UploadVehicleDetailScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadDriverSafetyEducation,
        path: AppRoutes.uploadDriverSafetyEducation.withLeadingSlash(),
        builder: (context, state) => UploadDriverSafetyEducationScreen(),
      ),
      GoRoute(
        name: AppRoutes.goToArea,
        path: AppRoutes.goToArea.withLeadingSlash(),
        builder: (context, state) => GoToAreaScreen(),
      ),
      GoRoute(
        name: AppRoutes.emergencyScreen,
        path: AppRoutes.emergencyScreen.withLeadingSlash(),
        builder: (context, state) => EmergencyScreen(),
      ),
      GoRoute(
        name: AppRoutes.proofOfTripScreen,
        path: AppRoutes.proofOfTripScreen.withLeadingSlash(),
        builder: (context, state) => ProofOfTripScreen(),
      ),
      GoRoute(
        name: AppRoutes.waybillScreen,
        path: AppRoutes.waybillScreen.withLeadingSlash(),
        builder: (context, state) => WaybillScreen(),
      ),
      GoRoute(
        name: AppRoutes.takeABreakScreen,
        path: AppRoutes.takeABreakScreen.withLeadingSlash(),
        builder: (context, state) => TakeABreakScreen(),
      ),
      GoRoute(
        name: AppRoutes.rideLocationScreen,
        path: AppRoutes.rideLocationScreen.withLeadingSlash(),
        builder: (context, state) => RideLocationScreen(),
      ),
      GoRoute(
        name: AppRoutes.rideBookScreen,
        path: AppRoutes.rideBookScreen.withLeadingSlash(),
        builder: (context, state) => RideBookingScreen(),
      ),
      GoRoute(
        name: AppRoutes.addStopScreen,
        path: AppRoutes.addStopScreen.withLeadingSlash(),
        builder: (context, state) => AddStopsScreen(),
      ),
      GoRoute(
        name: AppRoutes.chooseRideScreen,
        path: AppRoutes.chooseRideScreen.withLeadingSlash(),
        builder: (context, state) => ChooseRideScreen(),
      ),
      GoRoute(
        name: AppRoutes.fareInfoScreen,
        path: AppRoutes.fareInfoScreen.withLeadingSlash(),
        builder: (context, state) => FareInfoScreen(),
      ),
       GoRoute(
        name: AppRoutes.fareBreakUpScreen,
        path: AppRoutes.fareBreakUpScreen.withLeadingSlash(),
        builder: (context, state) => FareBreakupScreen(),
      ),
       GoRoute(
        name: AppRoutes.paymentOptionsScreen,
        path: AppRoutes.paymentOptionsScreen.withLeadingSlash(),
        builder: (context, state) => PaymentOptionsScreen(),
      ),
    ],
  );
}

class AppRoutes {
  static const String home = 'home';
  static const String onboarding = 'onboarding';
  static const String welcome = 'welcome';
  static const String goToArea = 'goToArea';
  static const String signup = 'signup';
  static const String otpVerification = 'otpVerification';
  static const String setPassword = 'setPassword';
  static const String setProfile = 'setProfile';
  static const String chooseYourCity = 'chooseYourCity';
  static const String termsandConditions = 'termsandConditions';
  static const String onGoingContribution = 'onGoingContribution';
  static const String chooseYourEarningStyle = 'chooseYourEarningStyle';
  static const String completeYourProfile = 'completeYourProfile';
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
