import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        fit: StackFit.loose,
        alignment: Alignment.topCenter,
        children: [
          FractionalTranslation(
            translation: Offset(0.0, -0.3),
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
            bottom: 30.h,
            left: 30.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Welcome to the',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,

                    fontSize: 24.px,
                    color: AppColors.grey_500,
                  ),
                ),
                Text(
                  'User App',
                  style: TextStyle(
                    fontSize: 24.px,
                    color: AppColors.grey_500,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 14.h,
            child: Container(
              width: 120.px,
              height: 120.px,
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                //color: AppColors.white,
                border: Border.all(color: AppColors.green_500, width: 6.px),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(60.px),
                onTap: () => context.push(AppRoutes.welcome.withLeadingSlash()),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.grey_500,
                  ),
                  child: Text(
                    'Go',
                    style: TextStyle(
                      fontSize: 26.px,
                      color: AppColors.green_500,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Positioned(
          //   bottom: 14.h,
          //   child: Container(
          //     width: 120.px,
          //     height: 120.px,
          //     decoration: BoxDecoration(
          //       shape: BoxShape.circle,
          //       color: AppColors.white,
          //       border: Border.all(color: AppColors.green_500, width: 6.px),
          //     ),
          //   ),
          // ),
          // Positioned(
          //   bottom: 15.h,
          //   child: InkWell(
          //     borderRadius: BorderRadius.circular(60.px),
          //     onTap: () => context.push(AppRoutes.welcome.withLeadingSlash()),
          //     child: Container(
          //       padding: EdgeInsets.symmetric(
          //         vertical: 32.px,
          //         horizontal: 29.px,
          //       ),
          //       decoration: BoxDecoration(
          //         shape: BoxShape.circle,
          //         color: AppColors.grey_500,
          //       ),
          //       child: Text(
          //         'Go',
          //         style: TextStyle(
          //           fontSize: 26.px,
          //           color: AppColors.green_500,
          //           fontWeight: FontWeight.w700,
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
          Positioned(
            bottom: 10.h,
            child: SizedBox(
              width: 100.w,
              child: Divider(
                color: AppColors.grey_50.withAlpha(50),
                thickness: 2.px,
              ),
            ),
          ),
          Positioned(
            bottom: 7.h,
            left: 35.w,
            child: Text(
              'or ride with Quicoo',
              style: TextStyle(
                fontSize: 14.px,
                color: AppColors.purple_500,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
