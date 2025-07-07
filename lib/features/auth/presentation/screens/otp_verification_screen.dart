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
            CustomBackButton(),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Verify your account",
              style: TextStyle(
                fontSize: 24.px,
                fontWeight: FontWeight.w700,
                color: AppColors.grey_500,
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Enter the 4 digit code sent to your\nnumber +61 455-560....",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.px,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey_300,
                  ),
                ),
                Text(
                  "Change",
                  style: TextStyle(
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.purple_500,
                    fontSize: 16.px,
                    fontWeight: FontWeight.w500,
                    color: AppColors.purple_500,
                  ),
                ),
              ],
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
                context.push(AppRoutes.setPassword.withLeadingSlash());
              },
              onChange: (value) {},
            ),
            SizedBox(height: 3.h),
            Text.rich(
              TextSpan(
                text: 'Didn’t receive code?\n',
                style: TextStyle(
                  fontSize: 16.px,
                  fontWeight: FontWeight.w500,
                  color: AppColors.grey_300,
                ),
                children: <InlineSpan>[
                  TextSpan(
                    text: 'RESEND OTP ',
                    style: TextStyle(
                      fontSize: 16.px,
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey_500,
                    ),
                  ),
                  TextSpan(
                    text: 'in 00:00',
                    style: TextStyle(
                      fontSize: 16.px,
                      fontWeight: FontWeight.w500,
                      color: AppColors.grey_300,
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
