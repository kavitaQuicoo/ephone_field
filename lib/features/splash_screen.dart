import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:core/core.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/state/country_app_state/country_app_state.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/state/user_app_state/user_app_state.dart';
import 'package:sizer/sizer.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Future<ApiResponse<void>> loadData() async {
    var userAppState = context.read<UserAppState>();
    final authStorage = GetIt.I<IAuthLocalStorageService>();
    var lastOnboardingScreen = authStorage.lastOnboardingScreen();
    var token = authStorage.getAccessToken();
  

    // Check token validity
    try {
      if (token != null) {
        final isValid = await APIService.instance.validateToken(token);

      
        if (!isValid && mounted) {
          await authStorage.clearToken();
          if (mounted) {
            context.go(AppRoutes.onboarding.withLeadingSlash());
          }
          return ApiResponse(responseCode: 401, message: "Token expired");
        }
      }
    } catch (e) {
   
      if (mounted) {
        await authStorage.clearToken();
        if (mounted) {
          context.go(AppRoutes.onboarding.withLeadingSlash());
        }
        return ApiResponse(responseCode: 401, message: "Invalid token");
      }
    }

    var result = await context.read<CountryAppState>().fetchCountries();

    if (token != null && mounted) {
      APIService.instance.setAccessToken(token);

      await userAppState.fetchUser();
      if (mounted) {
        if (lastOnboardingScreen != null) {
          context.go(lastOnboardingScreen.withLeadingSlash());
        } else {
          if (mounted) {
            context.go(AppRoutes.home.withLeadingSlash());
          }
        }
      }
    } else {
      if (mounted) {
        context.go(AppRoutes.onboarding.withLeadingSlash());
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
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
                Text(snapshot.data!.message ?? "Unable to fetch the data"),
                SizedBox(height: 2.h),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.grey_500, // background color
                    foregroundColor:
                        AppColors.green_500, // text (and ripple) color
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

      // Center(
      //   child: BlocConsumer<GetCountriesCubit, GetCountriesState>(
      //     listener: (context, state) {
      //       state.maybeWhen(
      //         countriesLoaded: (countries) async {
      //           if (GetIt.I<IAuthLocalStorageService>().getAccessToken() !=
      //               null) {
      //             await context.read<AppUserCubit>().getProfile();
      //             context.go(AppRoutes.onboarding.withLeadingSlash());
      //           } else {
      //             context.go(AppRoutes.onboarding.withLeadingSlash());
      //           }
      //         },
      //         orElse: () {},
      //       );
      //     },
      //     builder: (context, state) {
      //       return state.maybeWhen(
      //         loading: () {
      //           return Column(
      //             mainAxisAlignment: MainAxisAlignment.center,
      //             children: [
      //               Text(
      //                 'Quicoo User',
      //                 style: TextStyle(
      //                   fontSize: 28.px,
      //                   fontWeight: FontWeight.bold,
      //                   color: AppColors.grey_500,
      //                 ),
      //               ),
      //               SizedBox(height: 2.h),
      //               CircularProgressIndicator(color: AppColors.black),
      //             ],
      //           );
      //         },
      //         orElse: () {
      //           return Column(
      //             mainAxisAlignment: MainAxisAlignment.center,
      //             children: [
      //               Text(
      //                 'Quicoo User',
      //                 style: TextStyle(
      //                   fontSize: 28.px,
      //                   fontWeight: FontWeight.bold,
      //                   color: AppColors.grey_500,
      //                 ),
      //               ),
      //               SizedBox(height: 2.h),
      //               CircularProgressIndicator(color: AppColors.black),
      //             ],
      //           );
      //         },
      //       );
      //     },
      //   ),
      // ),
    );
  }
}
