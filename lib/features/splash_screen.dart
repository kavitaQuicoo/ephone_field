import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:core/core.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_navigation_handler.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_provider.dart';
import 'package:quicoo_driver_app/main.dart';
import 'package:quicoo_driver_app/state/country_app_state/country_app_state.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/state/user_app_state/user_app_state.dart';
import 'package:sizer/sizer.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _processingRide = false;
  bool _navigationHandled = false;

  @override
  void initState() {
    super.initState();
    // _initializeApp();
  }
  
  // Initial setup for the app
  Future<void> _initializeApp() async {
    final authStorage = GetIt.I<IAuthLocalStorageService>();
    final token = authStorage.getAccessToken();
    
    // // Set a static ride GUID for testing (remove in production)
    // final rideGuid = "da48719f6532f0734d019d9cc6b57618";
    // await saveCurrentRideGuid(rideGuid);
    
    // Only check for rides if the user is logged in
    if (token != null && token.isNotEmpty) {
      setState(() {
        _processingRide = true;
      });
      
      // First, check for active rides
      final hasActiveRide = await ref.read(rideStartupCheckProvider.future);
      
      if (hasActiveRide && mounted && !_navigationHandled) {
        setState(() {
          _navigationHandled = true;
        });
        
        // Get the ride status and navigate accordingly
        final rideStatus = ref.read(rideStatusProvider)?.data?.status;
        if (rideStatus != null) {
          debugPrint("Active ride found with status: $rideStatus");
          handleRideStatusNavigation(context, rideStatus,ref);
        }
      }
      
      setState(() {
        _processingRide = false;
      });
    }
  }

  Future<ApiResponse<void>> loadData() async {
    // If navigation has already been handled by the ride check, skip the rest
    if (_navigationHandled) {
      return ApiResponse(responseCode: 0, message: "Success");
    }
    
    var userAppState = context.read<UserAppState>();
    final authStorage = GetIt.I<IAuthLocalStorageService>();
    var lastOnboardingScreen = authStorage.lastOnboardingScreen();
    var token = authStorage.getAccessToken();
    
    debugPrint('================== Splash Screen Token: $token');
    
    // Check token validity
    try {
      if (token != null) {
        final isValid = await APIService.instance.validateToken(token);

        if (!isValid && mounted) {
          await authStorage.clearToken();
          if (mounted) {
            GetIt.I<IAuthLocalStorageService>().clearToken();
            GetIt.I<IAuthLocalStorageService>().clearLastOnboardingScreen();
            APIService.instance.setAccessToken(null);
            MyApp.restartApp(context);
          }
          return ApiResponse(responseCode: 401, message: "Token expired");
        }
      }
    } catch (e) {
      if (mounted) {
        await authStorage.clearToken();
        if (mounted) {
          GetIt.I<IAuthLocalStorageService>().clearToken();
          GetIt.I<IAuthLocalStorageService>().clearLastOnboardingScreen();
          APIService.instance.setAccessToken(null);
          MyApp.restartApp(context);
        }
        return ApiResponse(responseCode: 401, message: "Invalid token");
      }
    }

    var result = await context.read<CountryAppState>().fetchCountries();

    if (token != null && mounted && !_navigationHandled) {
      APIService.instance.setAccessToken(token);
      
      await userAppState.fetchUser();
      if (mounted) {
        if (lastOnboardingScreen != null) {
          context.go(lastOnboardingScreen.withLeadingSlash());
        } else {
          if (mounted) {
            context.go(AppRoutes.rideLocationScreen.withLeadingSlash());
          }
        }
      }
    } else if (!_navigationHandled && mounted) {
      context.go(AppRoutes.onboarding.withLeadingSlash());
    }
    
    return result;
  }

  @override
  Widget build(BuildContext context) {
    // If we're still processing ride data, show loading
    if (_processingRide) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Checking active rides...',
                style: TextStyle(
                  fontSize: 18.px,
                  fontWeight: FontWeight.w500,
                  color: AppColors.grey_500,
                ),
              ),
              SizedBox(height: 2.h),
              CircularProgressIndicator(color: AppColors.black),
            ],
          ),
        ),
      );
    }
    
    // Regular splash screen flow
    return Scaffold(
      backgroundColor: AppColors.white,
      body: FutureBuilder<ApiResponse<void>>(
        future: loadData(),
        builder: (context, snapshot) {
          if (snapshot.hasError ||
              (snapshot.data != null && !snapshot.data!.isSuccess)) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(snapshot.data?.message ?? "Unable to fetch the data"),
                SizedBox(height: 2.h),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.grey_500,
                    foregroundColor: AppColors.green_500,
                  ),
                  onPressed: () {
                    setState(() {});
                  },
                  child: Text("Retry"),
                ),
              ],
            );
          }
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Quicoo User',
                  style: TextStyle(
                    fontSize: 28.px,
                    fontWeight: FontWeight.bold,
                    color: AppColors.grey_500,
                  ),
                ),
                SizedBox(height: 2.h),
                CircularProgressIndicator(color: AppColors.black),
              ],
            ),
          );
        },
      ),
    );
  }
}
    