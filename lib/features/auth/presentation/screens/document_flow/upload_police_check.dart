import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class UploadPoliceCheckScreen extends StatelessWidget {
  const UploadPoliceCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: AppColors.white,
        title: Text(
          "Police Check",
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
              Center(child: Assets.images.policeCheck.image()),
              SizedBox(height: 2.h),
              Text(
                "To ensure safety and compliance with Australian laws, a valid police check is required. This step verifies your criminal background and confirms your suitability for specific roles and responsibilities.",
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
                "Police Check Expiry",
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
                    hintText: 'Mention your Police Check expiry',
                    hintStyle: TextStyle(color: AppColors.grey_50),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Text.rich(
                TextSpan(
                  style: TextStyle(
                    color: AppColors.grey_500,
                    fontSize: 12.px,
                    fontWeight: FontWeight.w500,
                  ),
                  children: [
                    TextSpan(
                      text: 'Why is a Police Check Required?\n',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          '• A police check ensures a safe and secure environment for all stakeholders.\n',
                    ),
                    TextSpan(
                      text:
                          '• It verifies that you have no disqualifying criminal convictions that could affect your ability to perform work in compliance with Australian regulations.\n',
                    ),
                    TextSpan(
                      text:
                          '• This requirement applies to all applicants, regardless of citizenship or residency status.\n\n',
                    ),

                    TextSpan(
                      text: 'Important Notes:\n\n',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: '1. Upload a clear and valid police check.\n',
                    ),
                    TextSpan(
                      text:
                          '2. Ensure your name, photo, and other details are legible in the uploaded document.\n',
                    ),
                    TextSpan(
                      text:
                          '3. The document must be issued within the last 3 months to be considered valid.\n\n',
                    ),

                    TextSpan(
                      text: 'Helpful Resources:\n\n',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          '• Apply for a National Police Check via the Australian Federal Police (AFP):\n',
                    ),
                    TextSpan(
                      text:
                          'Australian Federal Police - National Police Checks\n',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    TextSpan(
                      text:
                          '• Access police check services through trusted providers:\n',
                    ),

                    TextSpan(
                      text: 'National Crime Check\n',
                      style: TextStyle(
                        color: Colors.red,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.red,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // Handle link tap
                        },
                    ),
                    TextSpan(
                      text: 'Australian National Character Check\n',
                      style: TextStyle(
                        color: Colors.red,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.red,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // Handle link tap
                        },
                    ),

                    TextSpan(
                      text: '• Learn more about criminal background checks:\n',
                    ),

                    TextSpan(
                      text: 'Australian Criminal Intelligence Commission',
                      style: TextStyle(
                        color: Colors.red,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.red,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // Handle link tap
                        },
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
