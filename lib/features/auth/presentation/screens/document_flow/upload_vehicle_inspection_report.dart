import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class UploadVehicleInspectionReportScreen extends StatelessWidget {
  const UploadVehicleInspectionReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: AppColors.white,
        title: Text(
          "Vehicle Inspection Report",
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
        padding: EdgeInsetsGeometry.symmetric(horizontal: 3.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 3.h),
              Text(
                "Vehicle Inspection Report",
                style: TextStyle(fontSize: 14.px, fontWeight: FontWeight.w700),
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
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.grey_50.withAlpha(80),
                  borderRadius: BorderRadius.circular(10.px),
                ),
                child: Center(child: Assets.svg.uploadFile.svg()),
              ),
              SizedBox(height: 2.h),
              Text(
                "Vehicle Inspection Expiry",
                style: TextStyle(fontSize: 14.px, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 1.h),
              IgnorePointer(
                child: TextFormField(
                  decoration: InputDecoration(
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: 3.w),
                      child: Assets.svg.calender.svg(fit: BoxFit.fitWidth),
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
                    hintText: 'Mention your inspection expiry',
                    hintStyle: TextStyle(color: AppColors.grey_50),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                "You must ensure that your vehicle passes a vehicle inspection and it should be done annually.\n\nPlease note that we accept both the Vehicle Inspection Report from an approved inspection station OR the certificate of roadworthiness (also known as a 'roadworthy' or 'RWC') document from a Licenced Vehicle Tester.",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 12.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: AppColors.grey_500,
                    fontSize: 12.px,
                    fontWeight: FontWeight.w500,
                  ),
                  children: [
                    TextSpan(text: 'Please '),
                    TextSpan(
                      text: 'click here',
                      style: TextStyle(
                        color: Colors.red,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // Handle click here link
                        },
                    ),
                    TextSpan(
                      text: ' to find the Roadworthy Tester Location.\n\n',
                    ),

                    TextSpan(
                      text:
                          'The vehicle Inspection document must meet the following requirements:\n\n',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    TextSpan(
                      text:
                          '- Issued within 12 months of your application or within 30 days if you are submitting the RWC document\n\n',
                    ),
                    TextSpan(text: '- Must show a pass result\n\n'),
                    TextSpan(
                      text:
                          '- Must submit every page of the vehicle inspection report.\n\n',
                    ),

                    TextSpan(
                      text: '1. ',
                      style: TextStyle(color: Colors.red),
                    ),
                    TextSpan(
                      text: 'Apply for Vehicle Inspection >\n',
                      style: TextStyle(
                        color: Colors.red,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // Handle Apply for Vehicle Inspection
                        },
                    ),

                    TextSpan(
                      text: '2. ',
                      style: TextStyle(color: Colors.red),
                    ),
                    TextSpan(
                      text: 'Apply for Roadworthy Certificate >',
                      style: TextStyle(
                        color: Colors.red,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // Handle Apply for Roadworthy Certificate
                        },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                "If your vehicle was manufactured within the last 12 months or if it's a brand new, please upload your vehicle registration document. You do not have to get your vehicle inspected if it's a brand new car.",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 12.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4.h),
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
      ),
    );
  }
}
