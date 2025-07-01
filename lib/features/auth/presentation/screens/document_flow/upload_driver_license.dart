import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class UploadDriverLicenseScreen extends StatelessWidget {
  const UploadDriverLicenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: AppColors.white,
        title: Text(
          "Driver License",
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
              SizedBox(height: 2.h),
              Center(child: Assets.images.driverLicense.image()),
              SizedBox(height: 2.h),
              Text(
                "Submit Your Victorian\nDriver License",
                style: TextStyle(fontSize: 20.px, fontWeight: FontWeight.w600),
              ),
              Text(
                "To operate as a Quicoo driver in Victoria, you must hold a valid driver license that meets the state’s rideshare regulations. Upload clear and legible photos of the front and back of your Victorian driver license.",
                style: TextStyle(fontSize: 12.px, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Front of the license",
                        style: TextStyle(
                          fontSize: 12.px,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.grey_50.withAlpha(80),
                          borderRadius: BorderRadius.circular(10.px),
                        ),
                        child: Center(child: Assets.svg.uploadFile.svg()),
                      ),
                    ],
                  ),
                  Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Back of the license",
                        style: TextStyle(
                          fontSize: 12.px,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.grey_50.withAlpha(80),
                          borderRadius: BorderRadius.circular(10.px),
                        ),
                        child: Center(child: Assets.svg.uploadFile.svg()),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              Text(
                "License Expiry",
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
                    hintText: 'Mention your license expiry',
                    hintStyle: TextStyle(color: AppColors.grey_50),
                  ),
                ),
              ),

              SizedBox(height: 2.h),
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    height: 1.5,
                  ),
                  children: [
                    TextSpan(
                      text: 'Requirements:\n\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text:
                          'Your license must meet the following conditions:\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: '• Minimum Age: ',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: 'You must be at least 21 years old.\n\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: 'License-Holding Period:\n',

                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                      text:
                          '• You must have held an open, unrestricted driver license for a minimum of 12 months (combined across any state or territory in Australia).\n',
                    ),
                    TextSpan(
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                      text:
                          '• If you have recently converted from an international license, proof of prior licensing may be required.\n',
                    ),
                    TextSpan(
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                      text:
                          '• Be current and valid (not expired, suspended, or disqualified).\n\n',
                    ),
                    TextSpan(
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                      text: 'Include the following details:\n',
                    ),
                    TextSpan(
                      text: '• Full name\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: '• Photo\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: '• Date of birth\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: '• License number\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: '• Expiry date\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: '• Change of address label (if applicable).\n\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: 'Important Notes:\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text:
                          '• Provisional and Learner\'s licenses are not accepted.\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text:
                          '• If you previously held an interstate license, you must upload both your Victorian license and the interstate license.\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text:
                          '• Drivers with a medical condition (“D” Condition) must ensure compliance with Victorian driving regulations.\n\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: 'Why Is This Required?\n\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text:
                          'To comply with Victorian rideshare regulations and ensure safety for all parties involved.\n',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text:
                          'Confirms your eligibility to operate a commercial vehicle under Quicoo’s guidelines.',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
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
