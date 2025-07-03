import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        fit: StackFit.loose,
        alignment: Alignment.topCenter,
        children: [
          FractionalTranslation(
            translation: const Offset(0.0, -0.3),
            child: Transform.scale(
              scale: 1.5,
              child: Container(
                width: 500.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.grey_50,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 10.h,
            child: Column(
              children: [
                Text(
                  "Welcome to the",
                  style: TextStyle(
                    fontSize: 30.px,
                    color: AppColors.grey_400,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "Quicoo World!",
                  style: TextStyle(
                    fontSize: 30.px,
                    color: AppColors.grey_500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 1.h),
                Assets.svg.oneappdoesitall.svg(width: 50.w),
                SizedBox(height: 5.h),

                InkWell(
                  onTap: () =>
                      context.push(AppRoutes.signup.withLeadingSlash()),
                  borderRadius: BorderRadius.circular(44.px),
                  child: Container(
                    height: 6.h,
                    width: 90.w,
                    decoration: BoxDecoration(
                      color: AppColors.grey_500,
                      borderRadius: BorderRadius.circular(44.px),
                    ),
                    child: Center(
                      child: Text(
                        "Create an account",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22.px,
                          fontWeight: FontWeight.w500,
                          color: AppColors.green_500,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 3.h),
                InkWell(
                  borderRadius: BorderRadius.circular(44.px),
                  child: Container(
                    height: 6.h,
                    width: 90.w,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.grey_400),
                      borderRadius: BorderRadius.circular(44.px),
                    ),
                    child: Center(
                      child: Text(
                        "Log In",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22.px,
                          fontWeight: FontWeight.w500,
                          color: AppColors.grey_500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
