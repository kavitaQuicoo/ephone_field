import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class UploadBankingDetailsScreen extends StatelessWidget {
  const UploadBankingDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: AppColors.white,
        title: Text(
          "Bank Details",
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
              "Please Fill Up Bank Details",
              style: TextStyle(
                color: AppColors.grey_600,
                fontSize: 14.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              "Bank Name",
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
            Text(
              "Name of the financial institution (e.g., Commonwealth Bank, Westpac)",
              style: TextStyle(
                color: AppColors.grey_300,
                fontSize: 10.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              "Full Name on Account",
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
                  hintText: 'Name',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
            ),

            Text(
              "The account holder's name as registered with the bank",
              style: TextStyle(
                color: AppColors.grey_300,
                fontSize: 10.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              "BSB (Bank State Branch) Number",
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
                  hintText: 'Number',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
            ),
            Text(
              "A 6-digit code identifying the bank and branch (e.g., 123-456)",
              style: TextStyle(
                color: AppColors.grey_300,
                fontSize: 10.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              "Account Number",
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
            Text(
              "A unique account number (up to 9 digits) for the driver’s account",
              style: TextStyle(
                color: AppColors.grey_300,
                fontSize: 10.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              "Upload a digital copy of your bank details.",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 14.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              "This ensures seamless payments to your account.",
              style: TextStyle(
                color: AppColors.grey_300,
                fontSize: 10.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2.h),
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
