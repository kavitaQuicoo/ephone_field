import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:otp_pin_field/otp_pin_field.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/features/profile/models/profile_verification_type.dart';
import 'package:quicoo_driver_app/features/profile/models/profile_verify.dart';
import 'package:quicoo_driver_app/features/profile/profile_cubit/profile_cubit.dart';
import 'package:sizer/sizer.dart';
import 'package:timer_count_down/timer_controller.dart';
import 'package:timer_count_down/timer_count_down.dart';

class OtpVerificationDialog extends StatelessWidget {
  final String identifier;
  final String type;

  const OtpVerificationDialog({
    required this.identifier,
    required this.type,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> canResend = ValueNotifier<bool>(false);
    final ValueNotifier<bool> isInCorrect = ValueNotifier<bool>(false);

    final CountdownController countdownController = CountdownController(
      autoStart: true,
    );
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 15),

      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Verify your $type",
              style: TextStyle(
                fontSize: 24.px,
                fontWeight: FontWeight.w700,
                color: AppColors.grey_500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Enter the 6 digit $identifier",
                  style: TextStyle(
                    fontSize: 16.px,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey_300,
                  ),
                ),
              ],
            ),
            SizedBox(height: 5.h),
            BlocConsumer<ProfileCubit, ProfileState>(
              listener: (context, state) {
                state.maybeWhen(
                  orElse: () {},
                  verified: () {
                    //context.read<ProfileCubit>().setUser(user: user);
                    context.goNamed(AppRoutes.chooseYourCity);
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
                       context.read<ProfileCubit>().verifyUserProfile(
                          ProfileVerificationParams(otp: value, type: type),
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
                  return const SizedBox.shrink();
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
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: value
                          ? () {
                              canResend.value = false;
                              countdownController.restart();
                              context.read<ProfileCubit>().resendOtpProfile(type);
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
                            ? const SizedBox()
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
            SizedBox(height: 2.h),
            BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                return state.maybeWhen(
                  orElse: () {
                    return SizedBox();
                  },
                  resendOtpLoading: () {
                    return Center(child: CircularProgressIndicator());
                  },
                  resendOtp: (otpResend) {
                    return SizedBox();
                  },
                );
              },
            ),

            SizedBox(height: 3.h),
            BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                return state.maybeWhen(
                  orElse: () {
                    return SizedBox();
                  },
                  updated: (appUser) {
                    return Center(
                      child: Text(
                        "$type Otp: => ${type == ProfileVerificationType.email ? appUser.otpEmail : appUser.otpMobile}",
                        style: TextStyle(
                          fontSize: 20.px,
                          fontWeight: FontWeight.w700,
                          color: AppColors.grey_500,
                        ),
                      ),
                    );
                  },

                  resendOtp: (otpResend) {
                    return Center(
                      child: Text(
                        "$type Otp: => ${type == ProfileVerificationType.email ? otpResend.otpEmail : otpResend.otpMobile}",
                        style: TextStyle(
                          fontSize: 20.px,
                          fontWeight: FontWeight.w700,
                          color: AppColors.grey_500,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            // BlocListener(
            //   listener: (context, state) {},
            //   child: InkWell(
            //     onTap: () async {
            //       sl.get<ProfileCubit>().verifyUserProfile(
            //        ProfileVerificationParams(type: type, otp: otp)
            //       );
            //     },
            //     borderRadius: BorderRadius.circular(44.px),
            //     child: Container(
            //       margin: EdgeInsets.symmetric(horizontal: 20),
            //       height: 6.h,
            //       width: 95.w,
            //       decoration: BoxDecoration(
            //         color: AppColors.grey_500,
            //         borderRadius: BorderRadius.circular(44.px),
            //       ),
            //       child: Center(
            //         child: Text(
            //           "Continue",
            //           textAlign: TextAlign.center,
            //           style: TextStyle(
            //             fontSize: 22.px,
            //             fontWeight: FontWeight.w500,
            //             color: AppColors.green_500,
            //           ),
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
