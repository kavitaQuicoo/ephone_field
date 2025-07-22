import 'package:ephone_field/ephone_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/custom_button.dart';
import 'package:quicoo_driver_app/features/auth/presentation/cubit/get_country/get_countries_cubit.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:quicoo_driver_app/injection_container.dart';
import 'package:sizer/sizer.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final getCountiresCubit = sl<GetCountriesCubit>()..getCountries();

    final ValueNotifier<bool> isPhoneEmailAdded = ValueNotifier<bool>(false);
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
                child: BlocConsumer<GetCountriesCubit, GetCountriesState>(
                  bloc: getCountiresCubit,
                  listener: (context, state) {},
                  builder: (context, state) {
                    return state.when(
                      initial: () => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.black,
                        ),
                      ),
                      error: () => const Center(child: Text("Error")),
                      loading: () => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.black,
                        ),
                      ),
                      countriesLoaded: (data) => EPhoneField(
                        onFieldSubmitted: (p0) =>
                            isPhoneEmailAdded.value = true,
                        initialCountry: data
                            .map(
                              (e) => Country.values
                                  .where((c) => c.name == e.name)
                                  .first,
                            )
                            .toList()
                            .first,
                        spacing: 2.w,
                        countries: data
                            .map(
                              (e) => Country.values
                                  .where((c) => c.name == e.name)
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
                          hintText: 'Enter Email or Phone Number',
                          hintStyle: TextStyle(color: AppColors.grey_200),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 4.h),
              ValueListenableBuilder(
                valueListenable: isPhoneEmailAdded,
                builder: (context, value, child) {
                  return CustomButton(
                    title: "Sign In",
                    enabled: value,
                    onTap: () => context.push(
                      AppRoutes.otpVerification.withLeadingSlash(),
                    ),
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
