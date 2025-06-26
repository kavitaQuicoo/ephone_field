import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:sizer/sizer.dart';

class CompleteYourProfileScreen extends StatelessWidget {
  const CompleteYourProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(10.h),
        child: Column(
          children: [
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomBackButton(
                  onBack: () =>
                      context.goNamed(AppRoutes.chooseYourEarningStyle),
                ),
                SizedBox(width: 24.w),
                Text(
                  "Welcome",
                  style: TextStyle(
                    color: AppColors.grey_500,
                    fontSize: 24.px,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Spacer(),
              ],
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Please fill Required Steps",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 18.px,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "Here’s what you need to do to set up\nyour account.",
                style: TextStyle(
                  color: AppColors.grey_300,
                  fontSize: 14.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              Row(),
            ],
          ),
        ),
      ),
    );
  }
}
