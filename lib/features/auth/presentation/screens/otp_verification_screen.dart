import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:otp_pin_field/otp_pin_field.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/features/auth/domain/entity/send_otp_entity.dart';
import 'package:quicoo_driver_app/features/auth/presentation/cubit/otp_cubit/otp_cubit.dart';
import 'package:quicoo_driver_app/injection_container.dart';
import 'package:sizer/sizer.dart';
import 'package:timer_count_down/timer_controller.dart';
import 'package:timer_count_down/timer_count_down.dart';

class OtpVerificationScreen extends StatelessWidget {
  final OtpVerificationScreenParams otpVerificationScreenParams;

  const OtpVerificationScreen({
    super.key,
    required this.otpVerificationScreenParams,
  });

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> canResend = ValueNotifier<bool>(false);
    final ValueNotifier<bool> isInCorrect = ValueNotifier<bool>(false);

    final CountdownController countdownController = CountdownController(
      autoStart: true,
    );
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
                  "Enter the 6 digit ${otpVerificationScreenParams.sendOtpEntity.message}  ",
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
            BlocConsumer<OtpCubit, OtpState>(
              listener: (context, state) {
                state.maybeWhen(
                  orElse: () {},
                  otpVerified: (data) {
                    context.pushNamed(AppRoutes.home);
                  },
                  error: (message) {
                    isInCorrect.value = true;
                  },
                );
              },
              builder: (context, state) {
                return ValueListenableBuilder(
                  valueListenable: isInCorrect,
                  builder: (context, value, child) {
                    return OtpPinField(
                      autoFillEnable: true,
                      autoFocus: true,

                      otpPinFieldDecoration:
                          OtpPinFieldDecoration.roundedPinBoxDecoration,
                      otpPinFieldStyle: OtpPinFieldStyle(
                        activeFieldBorderColor: value
                            ? Colors.red
                            : AppColors.grey_200,
                        defaultFieldBorderColor: value
                            ? Colors.red
                            : AppColors.grey_200,
                      ),
                      showDefaultKeyboard: true,
                      maxLength: 6,
                      onSubmit: (value) {
                        sl<OtpCubit>().verifyOTP(
                          otp: value,
                          appCode: AppConstants.appCode,
                          identifier: otpVerificationScreenParams.identifier,
                          roleID: AppConstants.roleID,
                          countryID: otpVerificationScreenParams.countryID,
                        );
                      },
                      onChange: (value) {
                        isInCorrect.value = false;
                      },
                    );
                  },
                );
              },
            ),
            ValueListenableBuilder(
              valueListenable: isInCorrect,
              builder: (context, value, child) {
                if (value) {
                  return Padding(
                    padding: EdgeInsets.only(top: 2.h),
                    child: Text(
                      'Invalid OTP',
                      style: TextStyle(
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                        color: Colors.red,
                      ),
                    ),
                  );
                } else {
                  return SizedBox.shrink();
                }
              },
            ),
            SizedBox(height: 3.h),
            ValueListenableBuilder(
              valueListenable: canResend,
              builder: (context, value, child) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Didn’t receive code?',
                      style: TextStyle(
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                        color: AppColors.grey_300,
                      ),
                    ),
                    const SizedBox(width: 8), // spacing between text and button
                    GestureDetector(
                      onTap: value
                          ? () {
                              canResend.value = false;
                              countdownController.restart();
                              sl<OtpCubit>().resendOTP(
                                identifier:
                                    otpVerificationScreenParams.identifier,
                                roleID: AppConstants.roleID,
                                countryID:
                                    otpVerificationScreenParams.countryID,
                              );
                            }
                          : null,
                      child: Text(
                        'RESEND OTP ',
                        style: TextStyle(
                          fontSize: 16.px,
                          fontWeight: FontWeight.w600,
                          color: value
                              ? AppColors.grey_500
                              : AppColors.grey_200,
                          decoration: value ? TextDecoration.underline : null,
                        ),
                      ),
                    ),
                    Countdown(
                      seconds: 15,
                      controller: countdownController,

                      onFinished: () {
                        canResend.value = true;
                      },
                      build: (_, double time) {
                        return time <= 0.0
                            ? Text('')
                            : Text(
                                'in ${time.toInt()}',
                                style: TextStyle(
                                  fontSize: 16.px,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.grey_300,
                                ),
                              );
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class OtpVerificationScreenParams {
  final SendOtpEntity sendOtpEntity;
  final String identifier;
  final String countryID;
  const OtpVerificationScreenParams({
    required this.sendOtpEntity,
    required this.identifier,
    required this.countryID,
  });
}
