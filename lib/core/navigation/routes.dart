import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/set_password_screen.dart';
import 'package:quicoo_driver_app/features/auth/presentation/screens/sign_up_screen.dart';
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
}
