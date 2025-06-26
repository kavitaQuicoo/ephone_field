import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:sizer/sizer.dart';

class SetPasswordScreen extends StatelessWidget {
  const SetPasswordScreen({super.key});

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
                  onBack: () => context.goNamed(AppRoutes.signup),
                ),
                SizedBox(width: 18.w),
                Column(
                  children: [
                    Text(
                      "Set Password",
                      style: TextStyle(
                        color: AppColors.grey_500,
                        fontSize: 24.px,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      "Set your Password",
                      style: TextStyle(
                        color: AppColors.grey_400,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                Spacer(),
              ],
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 3.0.h),
              Text(
                "New Password",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 16.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 1.h),
              TextFormField(
                cursorColor: AppColors.green_500,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_100),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_100),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_100),
                  ),
                  hintText: 'Enter Your Password',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
              Text(
                "Must be at least 8 characters.",
                style: TextStyle(color: AppColors.grey_200, fontSize: 12.px),
              ),
              SizedBox(height: 3.h),
              Text(
                "Confirm Password",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 16.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 1.h),
              TextFormField(
                cursorColor: AppColors.green_500,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_100),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_100),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_100),
                  ),
                  hintText: 'Enter Your Password',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
              Text(
                "Both passwords should match",
                style: TextStyle(color: AppColors.grey_200, fontSize: 12.px),
              ),
              SizedBox(height: 5.h),
              InkWell(
                onTap: () => context.goNamed(AppRoutes.setProfile),
                borderRadius: BorderRadius.circular(44.px),
                child: Container(
                  height: 6.h,
                  width: 95.w,
                  decoration: BoxDecoration(
                    color: AppColors.grey_500,
                    borderRadius: BorderRadius.circular(44.px),
                  ),
                  child: Center(
                    child: Text(
                      "Register",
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
            ],
          ),
        ),
      ),
    );
  }
}
