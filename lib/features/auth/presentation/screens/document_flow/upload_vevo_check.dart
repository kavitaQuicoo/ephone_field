import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class UploadVevoCheckScreen extends StatelessWidget {
  const UploadVevoCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: AppColors.white,
        title: Text(
          "VEVO Check",
          style: TextStyle(
            color: AppColors.grey_500,
            fontSize: 24.px,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            context.pop();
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
              SizedBox(height: 1.h),
              Text(
                "As part of Quicoo's driver registration process, a valid VEVO Check is required for drivers who are not Australian citizens. This ensures compliance with Australian work and visa regulations.",
                style: TextStyle(fontSize: 12.px, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 2.h),
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 12.px,
                    fontWeight: FontWeight.w500,
                  ),
                  children: [
                    TextSpan(
                      text: 'Important Notes\n',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    TextSpan(
                      text: '  1. ',
                      style: TextStyle(color: Colors.black),
                    ),
                    TextSpan(
                      text: 'Citizens: ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    TextSpan(
                      text:
                          'Upload your citizenship document from the list above.\n',
                      style: TextStyle(color: Colors.black),
                    ),
                    TextSpan(
                      text: '  2. ',
                      style: TextStyle(color: Colors.black),
                    ),
                    TextSpan(
                      text: 'Permanent/Temporary Residents: ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    TextSpan(
                      text: 'Upload your VEVO copy after selecting your visa.',
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                "Select your VISA type",
                style: TextStyle(fontSize: 14.px, fontWeight: FontWeight.w500),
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
                    hintText: 'Citizen',
                    hintStyle: TextStyle(color: AppColors.grey_200),
                  ),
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
              SizedBox(height: 2.h),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 12.px,
                        color: AppColors.grey_700,
                        fontWeight: FontWeight.w500,
                      ),
                      children: [
                        TextSpan(
                          text: 'Accepted Documents:\n',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: '• Australian Passport\n'),
                        TextSpan(text: '• Birth Certificate\n'),
                        TextSpan(
                          text: '• Certificate of Australian Citizenship\n',
                        ),
                        TextSpan(text: '• Immigration Status Card\n'),
                        TextSpan(
                          text: '• International Passport (photo page only)\n',
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    "Driver’s licenses are not accepted as proof of identity.\nDocuments must be valid, clear, and include your full name, date of birth, and photo.",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                      color: AppColors.grey_200,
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
