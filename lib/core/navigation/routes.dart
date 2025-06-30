import 'package:flutter/material.dart';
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
import 'package:quicoo_driver_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:quicoo_driver_app/features/onboarding/presentation/screens/welcome_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: "/${AppRoutes.onboarding}",
    routes: [
      GoRoute(
        name: AppRoutes.home,
        path: '/',
        builder: (context, state) => Placeholder(),
      ),
      GoRoute(
        name: AppRoutes.onboarding,
        path: '/onboarding',
        builder: (context, state) => OnboardingScreen(),
      ),
      GoRoute(
        name: AppRoutes.welcome,
        path: '/welcome',
        builder: (context, state) => WelcomeScreen(),
      ),
      GoRoute(
        name: AppRoutes.signup,
        path: '/signup',
        builder: (context, state) => SignupScreen(),
      ),
      GoRoute(
        name: AppRoutes.otpVerification,
        path: '/otpVerification',
        builder: (context, state) => OtpVerificationScreen(),
      ),
      GoRoute(
        name: AppRoutes.setPassword,
        path: '/setPassword',
        builder: (context, state) => SetPasswordScreen(),
      ),
      GoRoute(
        name: AppRoutes.setProfile,
        path: '/setProfile',
        builder: (context, state) => SetProfileScreen(),
      ),
      GoRoute(
        name: AppRoutes.chooseYourCity,
        path: '/chooseYourCity',
        builder: (context, state) => ChooseYourCityScreen(),
      ),
      GoRoute(
        name: AppRoutes.termsandConditions,
        path: '/termsandConditions',

        builder: (context, state) {
          final onBack = (state.uri.queryParameters["onBack"]);
          return TermsAndConditionScreen(onBackPath: onBack ?? "");
        },
      ),
      GoRoute(
        name: AppRoutes.onGoingContribution,
        path: '/onGoingContribution',
        builder: (context, state) => OngoingContributionScreen(),
      ),
      GoRoute(
        name: AppRoutes.chooseYourEarningStyle,
        path: '/chooseYourEarningStyle',
        builder: (context, state) => ChooseEarningStyleScreen(),
      ),
      GoRoute(
        name: AppRoutes.completeYourProfile,
        path: '/completeYourProfile',
        builder: (context, state) => CompleteYourProfileScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadProfilePicture,
        path: '/uploadProfilePicture',
        builder: (context, state) => UploadProfilePhotoScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadDriverLicense,
        path: '/uploadDriverLicense',
        builder: (context, state) => UploadDriverLicenseScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadProofOfIdentity,
        path: '/uploadProofOfIdentity',
        builder: (context, state) => UploadProofIdentityScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadVevoCheck,
        path: '/uploadVevoCheck',
        builder: (context, state) => UploadVevoCheckScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadDriverAccreditation,
        path: '/uploadDriverAccreditation',
        builder: (context, state) => UploadDriverAccScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadCPVR,
        path: '/uploadCPVR',
        builder: (context, state) => UploadCpvrScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadVehicleInspectionReport,
        path: '/uploadVehicleInspectionReport',
        builder: (context, state) => UploadVehicleInspectionReportScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadVehicleInsurance,
        path: '/uploadVehicleInsurance',
        builder: (context, state) => UploadVehicleInsuranceScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadPoliceCheck,
        path: '/uploadPoliceCheck',
        builder: (context, state) => UploadPoliceCheckScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadABN,
        path: '/uploadABN',
        builder: (context, state) => UploadAbnScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadBankingDetails,
        path: '/uploadBankingDetails',
        builder: (context, state) => UploadBankingDetailsScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadVehicleDetails,
        path: '/uploadVehicleDetails',
        builder: (context, state) => UploadVehicleDetailScreen(),
      ),
      GoRoute(
        name: AppRoutes.uploadDriverSafetyEducation,
        path: '/uploadDriverSafetyEducation',
        builder: (context, state) => UploadDriverSafetyEducationScreen(),
      ),
    ],
  );
}

class AppRoutes {
  static const String home = 'home';
  static const String onboarding = 'onboarding';
  static const String welcome = 'welcome';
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
}
