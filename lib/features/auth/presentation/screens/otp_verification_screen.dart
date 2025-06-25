import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:otp_pin_field/otp_pin_field.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:sizer/sizer.dart';

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(10.h),
        child: Column(
          children: [
            SizedBox(height: 8.h),
            CustomBackButton(onBack: () => context.goNamed(AppRoutes.signup)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Enter Verification Code",
              style: TextStyle(
                fontSize: 24.px,
                fontWeight: FontWeight.w700,
                color: AppColors.grey_500,
              ),
            ),
            Text(
              "We are automatically detecting a SMS send to your mobile number ******7412",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.px,
                fontWeight: FontWeight.w500,
                color: AppColors.grey_400,
              ),
            ),
            SizedBox(height: 5.h),
            OtpPinField(
              autoFillEnable: true,
              autoFocus: true,
              otpPinFieldDecoration:
                  OtpPinFieldDecoration.roundedPinBoxDecoration,
              otpPinFieldStyle: OtpPinFieldStyle(
                defaultFieldBorderColor: AppColors.grey_200,
              ),
              showDefaultKeyboard: true,
              maxLength: 5,
              onSubmit: (value) {
                context.goNamed(AppRoutes.setPassword);
              },
              onChange: (value) {},
            ),
            SizedBox(height: 3.h),
            Text.rich(
              TextSpan(
                text: 'Didn’t receive code?',
                style: TextStyle(
                  fontSize: 16.px,
                  fontWeight: FontWeight.w500,
                  color: AppColors.grey_500,
                ),
                children: <InlineSpan>[
                  TextSpan(
                    text: ' RESEND OTP',
                    style: TextStyle(
                      fontSize: 16.px,
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey_500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
