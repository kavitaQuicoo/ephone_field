import 'package:ephone_field/ephone_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/state/country_app_state/country_app_state.dart';
import 'package:quicoo_driver_app/models/country_data_model.dart' as countryModel;
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/custom_button.dart';
import 'package:quicoo_driver_app/features/auth/otp_cubit/otp_cubit.dart';
import 'package:quicoo_driver_app/features/auth/screens/otp_verification_screen.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late ValueNotifier<bool> isPhoneEmailAdded;
  late ValueNotifier<countryModel.Country> country;
  final TextEditingController loginController = TextEditingController();
  @override
  void initState() {
    super.initState();
    isPhoneEmailAdded = ValueNotifier<bool>(false);

    country = ValueNotifier(context.read<CountryAppState>().countries!.first);
  }

  String? validateEmailOrPhone(String value) {
    isPhoneEmailAdded.value = value.isNotEmpty;
    final numberRegExp = RegExp(r'^\+?\d+$');

    if (value.isNotEmpty) {
      var isNumber = numberRegExp.hasMatch(value);
      if (!isNumber) {
        final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        isPhoneEmailAdded.value = emailRegExp.hasMatch(value);
      } else {
        var maxLength = Country.values
            .where((c) => c.name == country.value.countryName)
            .first
            .maxLength;

        isPhoneEmailAdded.value = value.startsWith('+')
            ? maxLength == value.substring(3).length
            : false;
      }
    }
    return null; // Valid
  }

  @override
  Widget build(BuildContext context) {
    var countries = context.read<CountryAppState>().countries!;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 5.h),
              Center(
                child: Text(
                  "Log in or\ncreate an account",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28.px,
                    fontWeight: FontWeight.bold,
                    color: AppColors.grey_500,
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              InkWell(
                borderRadius: BorderRadius.circular(44.px),
                child: Container(
                  height: 5.h,
                  width: 100.w,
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
                          "Sign in with Google",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.px,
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
              // ElevatedButton(onPressed: (){
              //   context.read<OnboardingState>().triggerGetData();
              // }, child: Text("data")),
              InkWell(
                borderRadius: BorderRadius.circular(44.px),
                child: Container(
                  height: 5.h,
                  width: 100.w,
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
                          "Sign in with Apple",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.px,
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
              SizedBox(
                height: 4.h,
                child: EPhoneField(
                  controller: loginController,

                  onChanged: (value) {
                    validateEmailOrPhone(value);
                  },
                  initialCountry: countries
                      .map(
                        (e) => Country.values
                            .where((c) => c.name == e.countryName)
                            .first,
                      )
                      .toList()
                      .first,
                  spacing: 2.w,
                  countries: countries
                      .map(
                        (e) => Country.values
                            .where((c) => c.name == e.countryName)
                            .first,
                      )
                      .toList(),
                  pickerHeight: CountryPickerHeigth.h50,

                  boxDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40.sp),
                    border: Border.all(color: AppColors.grey_100),
                  ),
                  countryPickerButtonPadding: EdgeInsets.symmetric(
                    horizontal: 2.w,
                    vertical: 1.h,
                  ),
                  onCountryChanged: (value) {
                    country.value = countries
                        .where((e) => e.countryName == value.name)
                        .first;
                  },

                  countryPickerButtonWidth: 20.w,
                  emptyLabelText: "",
                  cursorColor: AppColors.green_500,
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 0.5.h,
                      horizontal: 6.w,
                    ),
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

                    labelText: 'Enter Email or Phone Number',
                    labelStyle: TextStyle(color: AppColors.grey_200),
                  ),
                ),
              ),
              // SizedBox(
              //   height: 4.h,
              //   child: BlocConsumer<GetCountriesCubit, GetCountriesState>(
              //     listener: (context, state) {
              //       state.maybeWhen(
              //         orElse: () {},
              //         countriesLoaded: (data) {
              //           country = ValueNotifier(data.first);
              //         },
              //       );
              //     },
              //     builder: (context, state) {
              //       return state.when(
              //         initial: () => const Center(
              //           child: CircularProgressIndicator(
              //             color: AppColors.black,
              //           ),
              //         ),
              //         error: () => const Center(child: Text("Error")),
              //         loading: () => const Center(
              //           child: CircularProgressIndicator(
              //             color: AppColors.black,
              //           ),
              //         ),
              //         countriesLoaded: (data) => EPhoneField(
              //           controller: loginController,

              //           onChanged: (value) {
              //             validateEmailOrPhone(value);
              //           },
              //           initialCountry: data
              //               .map(
              //                 (e) => Country.values
              //                     .where((c) => c.name == e.countryName)
              //                     .first,
              //               )
              //               .toList()
              //               .first,
              //           spacing: 2.w,
              //           countries: data
              //               .map(
              //                 (e) => Country.values
              //                     .where((c) => c.name == e.countryName)
              //                     .first,
              //               )
              //               .toList(),
              //           pickerHeight: CountryPickerHeigth.h50,

              //           boxDecoration: BoxDecoration(
              //             borderRadius: BorderRadius.circular(40.sp),
              //             border: Border.all(color: AppColors.grey_100),
              //           ),
              //           countryPickerButtonPadding: EdgeInsets.symmetric(
              //             horizontal: 2.w,
              //             vertical: 1.h,
              //           ),
              //           onCountryChanged: (value) {
              //             country.value = data
              //                 .where((e) => e.countryName == value.name)
              //                 .first;
              //           },

              //           countryPickerButtonWidth: 20.w,
              //           emptyLabelText: "",
              //           cursorColor: AppColors.green_500,
              //           decoration: InputDecoration(
              //             contentPadding: EdgeInsets.symmetric(
              //               vertical: 0.5.h,
              //               horizontal: 6.w,
              //             ),
              //             border: OutlineInputBorder(
              //               borderRadius: BorderRadius.circular(40.sp),
              //               borderSide: BorderSide(color: AppColors.grey_100),
              //             ),
              //             focusedBorder: OutlineInputBorder(
              //               borderRadius: BorderRadius.circular(40.sp),
              //               borderSide: BorderSide(color: AppColors.grey_100),
              //             ),
              //             enabledBorder: OutlineInputBorder(
              //               borderRadius: BorderRadius.circular(40.sp),
              //               borderSide: BorderSide(color: AppColors.grey_100),
              //             ),

              //             labelText: 'Enter Email or Phone Number',
              //             labelStyle: TextStyle(color: AppColors.grey_200),
              //           ),
              //         ),
              //       );
              //     },
              //   ),
              // ),
              SizedBox(height: 8.h),
              ValueListenableBuilder(
                valueListenable: isPhoneEmailAdded,
                builder: (context, value, child) {
                  return BlocConsumer<OtpCubit, OtpState>(
                    listener: (context, state) {
                      state.maybeWhen(
                        orElse: () {},
                        initial: () {},
                        loading: () {},
                        success: (otp) {
                          final location = GoRouter.of(
                            context,
                          ).currentRouteName;
                          if (location != "otpVerification") {
                            context.push(
                              AppRoutes.otpVerification.withLeadingSlash(),
                              extra: OtpVerificationScreenParams(
                                countryCode: country.value.countryCode!,
                                identifier: loginController.text,
                                deviceToken:
                                    'b2c86f4aa1bd7030ce37e8bd312c3ff69c867490aa1d1ee7ac305d7db69bba17',
                              ),
                            );
                          }
                        },
                        otpVerified: (verified) {},
                        error: (e) {},
                      );
                    },
                    builder: (context, state) {
                      return state.maybeWhen(
                        orElse: () => CustomButton(
                          title: "Sign In",
                          enabled: value,
                          onTap: () {
                            context.read<OtpCubit>().sendOTP(
                              countryCode: country.value.countryCode!,
                              identifier: loginController.text,
                            );
                          },
                        ),
                        loading: () => const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.black,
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
      ),
    );
  }
}