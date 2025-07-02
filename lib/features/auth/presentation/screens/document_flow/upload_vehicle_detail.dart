import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class UploadVehicleDetailScreen extends StatelessWidget {
  const UploadVehicleDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: AppColors.white,
        title: Text(
          "Vehicle Details",
          style: TextStyle(
            color: AppColors.grey_500,
            fontSize: 24.px,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            context.goNamed(AppRoutes.completeYourProfile);
          },
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.grey_200,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4.h),
            Text(
              "Please Fill Up Vehicle Details",
              style: TextStyle(
                color: AppColors.grey_600,
                fontSize: 14.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              "Choose Vehicle Make",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 12.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 1.h),
            IgnorePointer(
              child: TextFormField(
                decoration: InputDecoration(
                  suffixIcon: Padding(
                    padding: EdgeInsets.only(right: 3.w),
                    child: Transform.rotate(
                      angle: -pi / 2,
                      child: Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.grey_200,
                      ),
                    ),
                  ),
                  suffixIconConstraints: BoxConstraints(minWidth: 6.w),
                  constraints: BoxConstraints(maxHeight: 40.px),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 0.6.h,
                    horizontal: 3.w,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  hintText: 'Select',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
            ),

            SizedBox(height: 2.h),
            Text(
              "Enter Vehicle Model",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 12.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 1.h),
            IgnorePointer(
              child: TextFormField(
                decoration: InputDecoration(
                  suffixIcon: Padding(
                    padding: EdgeInsets.only(right: 3.w),
                    child: Transform.rotate(
                      angle: -pi / 2,
                      child: Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.grey_200,
                      ),
                    ),
                  ),
                  suffixIconConstraints: BoxConstraints(minWidth: 6.w),
                  constraints: BoxConstraints(maxHeight: 40.px),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 0.6.h,
                    horizontal: 3.w,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  hintText: 'Select',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
            ),

            SizedBox(height: 2.h),
            Text(
              "Vehicle Year",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 12.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 1.h),
            IgnorePointer(
              child: TextFormField(
                decoration: InputDecoration(
                  suffixIcon: Padding(
                    padding: EdgeInsets.only(right: 3.w),
                    child: Transform.rotate(
                      angle: -pi / 2,
                      child: Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.grey_200,
                      ),
                    ),
                  ),
                  suffixIconConstraints: BoxConstraints(minWidth: 6.w),
                  constraints: BoxConstraints(maxHeight: 40.px),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 0.6.h,
                    horizontal: 3.w,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  hintText: 'Select',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              "Enter Registration Number",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 12.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 1.h),
            IgnorePointer(
              child: TextFormField(
                decoration: InputDecoration(
                  suffixIconConstraints: BoxConstraints(minWidth: 6.w),
                  constraints: BoxConstraints(maxHeight: 40.px),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 0.6.h,
                    horizontal: 3.w,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  hintText: 'Registration Number',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              "Enter Vehicle Colour",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 12.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 1.h),
            IgnorePointer(
              child: TextFormField(
                decoration: InputDecoration(
                  suffixIconConstraints: BoxConstraints(minWidth: 6.w),
                  constraints: BoxConstraints(maxHeight: 40.px),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 0.6.h,
                    horizontal: 3.w,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40.sp),
                    borderSide: BorderSide(color: AppColors.grey_50),
                  ),
                  hintText: 'Colour',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
            ),

            SizedBox(height: 3.h),
            Text(
              "Add Images of the Vehicle",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 14.px,
                fontWeight: FontWeight.w500,
              ),
            ),

            SizedBox(height: 1.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: AppColors.grey_50.withAlpha(80),
                borderRadius: BorderRadius.circular(10.px),
              ),
              child: Center(child: Assets.svg.uploadFile.svg()),
            ),
            Spacer(),
            InkWell(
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
                    "Submit",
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
          ],
        ),
      ),
    );
  }
}
