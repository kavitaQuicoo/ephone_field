import 'dart:convert';

import 'package:ephone_field/ephone_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:otp_pin_field/otp_pin_field.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/features/auth/otp_cubit/otp_cubit.dart';
import 'package:quicoo_driver_app/features/profile/providers/user_provider.dart';

import 'package:sizer/sizer.dart';
import 'package:timer_count_down/timer_controller.dart';
import 'package:timer_count_down/timer_count_down.dart';

  String maskEmailOrPhone(String input, String code) {
    if (input.contains('@')) {
      // Email
      final parts = input.split('@');
      final name = parts[0];
      final domain = parts[1];

      String maskedName;
      if (name.length <= 3) {
        maskedName = name; // Already short, no ***
      } else {
        maskedName = name.substring(0, 3) + '***';
      }
      return 'code send to your email $maskedName@$domain';
    } else {
      // Phone number
      String digitsOnly = input.replaceAll(
        RegExp(r'\D'),
        '',
      ); // Remove non-digit chars
      String last4 = digitsOnly.length > 4
          ? digitsOnly.substring(digitsOnly.length - 4)
          : digitsOnly;
      return 'code send to your phone $code' +
          '*' * (digitsOnly.length - 4) +
          last4;
    }
  }

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final OtpVerificationScreenParams otpVerificationScreenParams;

  const OtpVerificationScreen({
    super.key,
    required this.otpVerificationScreenParams,
  });

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  UniqueKey _key = UniqueKey();

  @override
  void dispose() {
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> canResend = ValueNotifier<bool>(false);
    final ValueNotifier<bool> isInCorrect = ValueNotifier<bool>(false);
    var code =
        int.tryParse(widget.otpVerificationScreenParams.identifier) != null
        ? "+${Country.getCountry(widget.otpVerificationScreenParams.countryCode).dialCode}"
        : "";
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
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w),
              child: Column(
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
                  SizedBox(height: 8), // spacing
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text:
                              "Enter the 6 digit ${maskEmailOrPhone(widget.otpVerificationScreenParams.identifier, code)} ",
                          style: TextStyle(
                            fontSize: 16.px,
                            fontWeight: FontWeight.w500,
                            color: AppColors.grey_300,
                          ),
                        ),
                        WidgetSpan(
                          child: GestureDetector(
                            onTap: () => context.pop(),
                            child: Text(
                              "Change",
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.purple_500,
                                fontSize: 16.px,
                                fontWeight: FontWeight.w500,
                                color: AppColors.purple_500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: 5.h),
            BlocConsumer<OtpCubit, OtpState>(
              listener: (context, state) {
                state.maybeWhen(
                  orElse: () {},
                  otpVerified: (user) {
                    print("====first time=user ${jsonEncode(user)}");
                    var data = jsonEncode(user);
                    var data1 = jsonDecode(data);

                    ref.read(userProfileProvider.notifier).setUser(user);

                    print("====222222=user");

                    if (data1['firstName'] == "") {
                      context.goNamed(
                        AppRoutes.setUpdateProfileScreen,
                        extra:true,
                      );
                    } else if (user.onboardingStage == 'profile') {
                      context.goNamed(
                        AppRoutes.setUpdateProfileScreen,
                        extra: true,
                      );
                    } else {
                      context.goNamed(AppRoutes.dashboard);
                    }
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
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: OtpPinField(
                        key: _key,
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
                          context.read<OtpCubit>().verifyOtp(
                            otp: int.parse(value),
                            countryCode:
                                widget.otpVerificationScreenParams.countryCode,
                            // deviceToken: otpVerificationScreenParams.deviceToken,
                            identifier:
                                widget.otpVerificationScreenParams.identifier,
                            // userGuid: sl
                            //     .get<AppUserCubit>()
                            //     .currentUser!
                            //     .userGuid,
                          );
                        },
                        onChange: (value) {
                          isInCorrect.value = false;
                        },
                      ),
                    );
                  },
                );
              },
            ),
            ValueListenableBuilder(
              valueListenable: isInCorrect,
              builder: (context, value, child) {
                if (value) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 2.h, left: 35),
                        child: Text(
                          'Invalid OTP',
                          style: TextStyle(
                            fontSize: 16.px,
                            fontWeight: FontWeight.w500,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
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
                              isInCorrect.value = false;

                              _key = UniqueKey();
                              // Restart countdown
                              countdownController.restart();
                              context.read<OtpCubit>().sendOTP(
                                countryCode: widget
                                    .otpVerificationScreenParams
                                    .countryCode,
                                identifier: widget
                                    .otpVerificationScreenParams
                                    .identifier,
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
                      seconds: 30,
                      controller: countdownController,
                      onFinished: () {
                        canResend.value = true;
                      },
                      build: (_, double time) {
                        return time <= 0.0
                            ? Text('')
                            : Text(
                                'in ${time.toInt()}s',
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
            SizedBox(height: 20),
            BlocBuilder<OtpCubit, OtpState>(
              builder: (context, state) {
                return state.maybeWhen(
                  orElse: () {
                    return SizedBox();
                  },
                  reSendOtpLoading: () {
                    return Center(child: CircularProgressIndicator());
                  },
                );
              },
            ),
            SizedBox(height: 60),
            BlocBuilder<OtpCubit, OtpState>(
              builder: (context, state) {
                return state.maybeWhen(
                  orElse: () {
                    return SizedBox();
                  },
                  success: (otp) {
                    return Center(
                      child: Text(
                        "Otp: => $otp",
                        style: TextStyle(
                          fontSize: 24.px,
                          fontWeight: FontWeight.w700,
                          color: AppColors.grey_500,
                        ),
                      ),
                    );
                  },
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
  final String countryCode;
  final String identifier;
  // final String deviceToken;
  final int? dialCode;

  const OtpVerificationScreenParams({
    required this.countryCode,
    required this.identifier,
    //  required this.deviceToken,
    this.dialCode,
  });
}
