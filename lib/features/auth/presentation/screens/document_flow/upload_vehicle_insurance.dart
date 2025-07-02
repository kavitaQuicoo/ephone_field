import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

import '../../../../../gen/assets.gen.dart';

class UploadVehicleInsuranceScreen extends StatelessWidget {
  const UploadVehicleInsuranceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: AppColors.white,
        title: Text(
          "Vehicle Insurance",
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
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Assets.images.vevo.image()),
              SizedBox(height: 3.h),
              Text(
                "Vehicle Insurance Declaration",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 20.px,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "To operate on Quicoo, your vehicle must have valid insurance that meets Australian legal standards.",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 12.px,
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
              SizedBox(height: 2.h),
              Text(
                "Vehicle insurance Expiry",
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
                    hintText: 'Mention your insurance expiry',
                    hintStyle: TextStyle(color: AppColors.grey_50),
                  ),
                ),
              ),
              Text.rich(
                TextSpan(
                  style: TextStyle(
                    color: AppColors.grey_500,
                    fontSize: 12.px,
                    fontWeight: FontWeight.w500,
                  ),
                  children: [
                    TextSpan(
                      text: 'Minimum Insurance Requirements:\n',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    TextSpan(
                      text: '\nCompulsory Third-Party (CTP) Insurance:\n',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          'Covers personal injuries to others caused by your vehicle (required by law).\n',
                    ),

                    TextSpan(
                      text: '\nThird-Party Property Damage Insurance:\n',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          'Covers damage to other people’s property (mandatory for Quicoo drivers).\n',
                    ),

                    TextSpan(
                      text: '\nComprehensive Insurance (Recommended):\n',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          'Provides full coverage, including damage to your own vehicle.\n',
                    ),

                    TextSpan(
                      text: '\nDeclaration:\n',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          '"I confirm that my vehicle has valid CTP Insurance and at least Third-Party Property Damage Insurance. '
                          'I understand Comprehensive Insurance is recommended for added protection. I agree to maintain valid insurance while using Quicoo."',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Radio<bool>(
                    overlayColor: WidgetStatePropertyAll(AppColors.green_500),
                    focusColor: AppColors.green_500,
                    activeColor: AppColors.green_500,
                    value: true,
                    groupValue: true,
                    onChanged: (value) {},
                  ),
                  Text(
                    "I declare the above is true and correct",
                    style: TextStyle(
                      color: AppColors.grey_500,
                      fontSize: 14.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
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
