import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:otp_pin_field/otp_pin_field.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/features/auth/screens/otp_verification_screen.dart';
import 'package:quicoo_driver_app/features/profile/models/profile_verification_type.dart';
import 'package:quicoo_driver_app/features/profile/models/profile_verify.dart';
import 'package:quicoo_driver_app/features/profile/profile_cubit/profile_cubit.dart';
import 'package:quicoo_driver_app/features/profile/providers/user_provider.dart';
import 'package:sizer/sizer.dart';
import 'package:timer_count_down/timer_controller.dart';
import 'package:timer_count_down/timer_count_down.dart';

class OtpVerificationDialog extends ConsumerStatefulWidget {
  final String identifier;
  final String type;

  const OtpVerificationDialog({
    required this.identifier,
    required this.type,
    super.key,
  });

  @override
  ConsumerState<OtpVerificationDialog> createState() =>
      _OtpVerificationDialogState();
}

class _OtpVerificationDialogState extends ConsumerState<OtpVerificationDialog> {
  UniqueKey _key = UniqueKey();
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
              "Verify your ${widget.type}",
              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 24.px,
                fontWeight: FontWeight.w700,
                color: AppColors.grey_500,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(
                  "Enter the 6 digit ${maskEmailOrPhone(widget.identifier, "")}",
                                    textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 16.px,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey_300,
                  ),
                ),
              ),
            ),
            SizedBox(height: 5.h),
            BlocConsumer<ProfileCubit, ProfileState>(
              listener: (context, state) {
                state.maybeWhen(
                  orElse: () {},
                  verified: () {
                    //context.read<ProfileCubit>().setUser(user: user);
                    // context.goNamed(AppRoutes.chooseYourCity);
                    Navigator.of(context).pop(true);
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
                        context.read<ProfileCubit>().verifyUserProfile(
                          ProfileVerificationParams(
                            otp: value,
                            type: widget.type,
                          ),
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
                              isInCorrect.value = false;
                              _key = UniqueKey();

                              countdownController.restart();
                              context.read<ProfileCubit>().resendOtpProfile(
                                widget.type,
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
                            ? const SizedBox()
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
                    final currentUser = ref.read(userProfileProvider);

                    return Center(
                      child: Text(
                        "${widget.type} Otp: => ${widget.type == ProfileVerificationType.email
                            ? appUser.otpEmail!.isEmpty
                                  ? currentUser!.otpEmail
                                  : appUser.otpEmail
                            : appUser.otpMobile!.isEmpty
                            ? currentUser!.otpMobile
                            : appUser.otpMobile}",
                        style: TextStyle(
                          fontSize: 20.px,
                          fontWeight: FontWeight.w700,
                          color: AppColors.grey_500,
                        ),
                      ),
                    );
                  },

                  resendOtp: (otpResend) {
                    final currentUser = ref.read(userProfileProvider);

                    return Center(
                      child: Text(
                        "${widget.type} Otp: => ${widget.type == ProfileVerificationType.email
                            ? otpResend.otpEmail == ""
                                  ? currentUser!.otpEmail
                                  : otpResend.otpEmail
                            : otpResend.otpMobile == ""
                            ? currentUser!.otpMobile
                            : otpResend.otpMobile}",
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
          ],
        ),
      ),
    );
  }
}

class OtpVerificationDialog2 extends ConsumerStatefulWidget {
  final String identifier;
  final String type;
  final String? otp;
  final String code;

  const OtpVerificationDialog2({
    required this.identifier,
    required this.type,
    required this.code,
    this.otp,
    super.key,
  });

  @override
  ConsumerState<OtpVerificationDialog2> createState() =>
      _OtpVerificationDialog2State();
}

class _OtpVerificationDialog2State
    extends ConsumerState<OtpVerificationDialog2> {
  UniqueKey _key = UniqueKey();

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> canResend = ValueNotifier<bool>(false);
    final ValueNotifier<bool> isInCorrect = ValueNotifier<bool>(false);

    final CountdownController countdownController = CountdownController(
      autoStart: true,
    );

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 15),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Verify your ${widget.type}",
              style: TextStyle(
                fontSize: 24.px,
                fontWeight: FontWeight.w700,
                color: AppColors.grey_500,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(
                  "Enter the 6 digit ${maskEmailOrPhone(widget.identifier, widget.code)}",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.px,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey_300,
                  ),
                ),
              ),
            ),
            SizedBox(height: 5.h),

            // OTP Input Field
            BlocConsumer<ProfileCubit, ProfileState>(
              listener: (context, state) {
                state.maybeWhen(
                  orElse: () {},
                  verified: () {
                    Navigator.of(context).pop(true);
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
                        context.read<ProfileCubit>().verifyUserProfile(
                          ProfileVerificationParams(
                            otp: value,
                            type: widget.type,
                          ),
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

            // Invalid OTP Text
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

            // Resend OTP Section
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
                              isInCorrect.value = false;
                              _key = UniqueKey();

                              countdownController.restart();
                              context.read<ProfileCubit>().resendOtpProfile(
                                widget.type,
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
                            ? const SizedBox()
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

            SizedBox(height: 2.h),

            // Resend OTP Loading
            BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                return state.maybeWhen(
                  orElse: () => const SizedBox(),
                  resendOtpLoading: () =>
                      const Center(child: CircularProgressIndicator()),
                  resendOtp: (_) => const SizedBox(),
                );
              },
            ),

            SizedBox(height: 3.h),

            // ✅ Show OTP (widget.otp first, else Bloc OTP)
            if (widget.otp != null && widget.otp!.isNotEmpty)
              Center(
                child: Text(
                  "${widget.type} Otp: => ${widget.otp}",
                  style: TextStyle(
                    fontSize: 20.px,
                    fontWeight: FontWeight.w700,
                    color: AppColors.grey_500,
                  ),
                ),
              )
            else
              BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) {
                  return state.maybeWhen(
                    orElse: () => const SizedBox(),
                    updated: (appUser) {
                      final currentUser = ref.read(userProfileProvider);
                      return Center(
                        child: Text(
                          "${widget.type} Otp: => ${widget.type == ProfileVerificationType.email ? (appUser.otpEmail!.isEmpty ? currentUser!.otpEmail : appUser.otpEmail) : (appUser.otpMobile!.isEmpty ? currentUser!.otpMobile : appUser.otpMobile)}",
                          style: TextStyle(
                            fontSize: 20.px,
                            fontWeight: FontWeight.w700,
                            color: AppColors.grey_500,
                          ),
                        ),
                      );
                    },
                    resendOtp: (otpResend) {
                      final currentUser = ref.read(userProfileProvider);
                      return Center(
                        child: Text(
                          "${widget.type} Otp: => ${widget.type == ProfileVerificationType.email ? (otpResend.otpEmail == "" ? currentUser!.otpEmail : otpResend.otpEmail) : (otpResend.otpMobile == "" ? currentUser!.otpMobile : otpResend.otpMobile)}",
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
          ],
        ),
      ),
    );
  }
}
