import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/features/auth/screens/otp_verification_screen.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(10.h),
        child: Column(
          children: [
            SizedBox(height: 8.h),
            CustomBackButton(),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          child: Column(
            children: [
              Text.rich(
                TextSpan(
                  text: 'Sign up',
                  style: TextStyle(
                    fontSize: 30.px,
                    fontWeight: FontWeight.w700,
                    color: AppColors.grey_500,
                  ),
                  children: <InlineSpan>[
                    TextSpan(
                      text: ' with your email and phone number',
                      style: TextStyle(
                        fontSize: 24.px,
                        fontWeight: FontWeight.w500,
                        color: AppColors.grey_400,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 3.h),
              TextFormField(
                cursorColor: AppColors.green_500,
                keyboardType: TextInputType.phone,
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
                  hintText: 'Enter Phone Number or Email',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
              SizedBox(height: 3.h),
              InkWell(
                onTap: () => context.push(
                  AppRoutes.otpVerification.withLeadingSlash(),
                  extra: OtpVerificationScreenParams(
                    countryCode: "",
                    deviceToken: "",
                    identifier: "mohan"
                  ),
                ),
                borderRadius: BorderRadius.circular(44.px),
                child: Container(
                  height: 6.h,
                  width: 90.w,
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
              SizedBox(height: 3.h),

              Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  SizedBox(width: 42.w, child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2.5.w),
                    child: Text("or"),
                  ),
                  SizedBox(width: 42.w, child: Divider()),
                ],
              ),
              SizedBox(height: 2.h),
              InkWell(
                borderRadius: BorderRadius.circular(44.px),
                child: Container(
                  height: 5.h,
                  width: 90.w,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.grey_200),
                    borderRadius: BorderRadius.circular(44.px),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Assets.images.gmail.image(width: 24.px, height: 24.px),
                        SizedBox(width: 3.w),
                        Text(
                          "Sign up with Google",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16.px,
                            fontWeight: FontWeight.w500,
                            color: AppColors.grey_500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 2.0.h),
              InkWell(
                borderRadius: BorderRadius.circular(44.px),
                child: Container(
                  height: 5.h,
                  width: 90.w,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.grey_200),
                    borderRadius: BorderRadius.circular(44.px),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Assets.images.applelogo.image(
                          width: 24.px,
                          height: 24.px,
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          "Sign up with Apple",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16.px,
                            fontWeight: FontWeight.w500,
                            color: AppColors.grey_500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                "By proceeding, you consent to receiving calls, WhatsApp or SMS/RCS messages, including by automated means, from Uber and its affiliates to the number provided.",
                style: TextStyle(fontSize: 12.px, color: AppColors.orange_500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
