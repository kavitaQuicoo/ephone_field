import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:sizer/sizer.dart';

class SetProfileScreen extends StatelessWidget {
  const SetProfileScreen({super.key});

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
                  onBack: () => context.goNamed(AppRoutes.setPassword),
                ),
                SizedBox(width: 23.w),
                Column(
                  children: [
                    Text(
                      "Profile",
                      style: TextStyle(
                        color: AppColors.grey_500,
                        fontSize: 24.px,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      "Set your Profile",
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
        child: Container(
          height: 80.h,
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 3.0.h),
              Text(
                "Profile Name",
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
                  hintText: 'Profile Name',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),

              SizedBox(height: 3.h),
              Text(
                "Mobile Number",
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

                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                "Date of Birth",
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
                  hintText: "Enter your DOB",
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
              SizedBox(height: 3.h),

              Text(
                "Email ID",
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
                  hintText: "Enter your Email ID",
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
              Spacer(),
              InkWell(
                onTap: () => context.goNamed(AppRoutes.chooseYourCity),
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
                      "Continue",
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
