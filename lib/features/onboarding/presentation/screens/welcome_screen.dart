import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ephone_field/ephone_field.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:sizer/sizer.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/auth/otp_cubit/otp_cubit.dart';
import 'package:quicoo_driver_app/features/auth/screens/otp_verification_screen.dart';
import 'package:quicoo_driver_app/features/profile/providers/country_provider.dart';
import 'package:quicoo_driver_app/models/country_data_model.dart'
    as countryModel;

final isPhoneEmailAddedProvider = StateProvider<bool>((ref) => false);

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final TextEditingController _controller = TextEditingController();

@override
void dispose() {
  // Remove listeners and check if controller is still attached
  if (mounted) {
    _controller.dispose();
  }
  super.dispose();
}


  void _validate(String val, countryModel.CountryModel? country) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    final phoneRegex = RegExp(r'^\+?\d+$');

    final notifier = ref.read(isPhoneEmailAddedProvider.notifier);

    if (emailRegex.hasMatch(val)) {
      notifier.state = true;
    } else if (phoneRegex.hasMatch(val) && country != null) {
      notifier.state = val.length >= 8 && val.length <= 15;
    } else {
      notifier.state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final countries = ref.watch(countryProvider);
    final selectedCountry = ref.watch(selectedCountryProvider);
    final isValid = ref.watch(isPhoneEmailAddedProvider);

    if (countries == null ||
        countries.data == null ||
        countries.data!.countries.isEmpty ||
        selectedCountry == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 6.h),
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
                SizedBox(height: 8.h),
                EPhoneField(
                  countryPickerButtonWidth: 70,
                  controller: _controller,
                  initialCountry: Country.values.firstWhere(
                    (e) => e.name == selectedCountry.countryName,
                    orElse: () => Country.india,
                  ),
                  countries: countries.data!.countries
                      .map(
                        (e) => Country.values.firstWhere(
                          (c) => c.name == e.countryName,
                          orElse: () => Country.india,
                        ),
                      )
                      .toList(),
                  // spacing: 2.w,
                  // boxDecoration: BoxDecoration(
                  //   borderRadius: BorderRadius.circular(40),
                  //   border: Border.all(color: AppColors.grey_100),
                  // ),
                  onChanged: (val) {
                   if (!mounted) return;
  _validate(val, selectedCountry);
  setState(() {}); // refresh suffix icon safely
                  },
                  onCountryChanged: (c) {
                    final newCountry = countries.data!.countries.firstWhere(
                      (x) => x.countryName == c.name,
                    );
                    ref.read(selectedCountryProvider.notifier).state = newCountry;
                  },
                  
                  decoration: InputDecoration(
                    labelText: 'Email or Phone Number',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    hintText: '',
                  labelStyle: const TextStyle(color: Color(0xFF999999),fontSize: 14,fontWeight: FontWeight.w500),
                    hintStyle: const TextStyle(color: Color(0xFF999999),fontSize: 14,fontWeight: FontWeight.w500),
                    // Border style (matches: border 1px solid #6A6A6A, radius 30)
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(
                        color: Color(0xFF6A6A6A),
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(
                        color: Color(0xFF6A6A6A),
                        width: 1,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    suffixIcon: _controller.text.isNotEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(
                              6.0,
                            ), // similar to your padding:3px
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFFAFAFA,
                                ), // background: #FAFAFA
                                shape: BoxShape.circle, // border-radius:16px
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                iconSize: 14, // fits nicely inside 16x16 box
                                icon: const Icon(Icons.clear, color: Colors.grey),
                                onPressed: () {
                                  _controller.clear();
                                  ref
                                          .read(
                                            isPhoneEmailAddedProvider.notifier,
                                          )
                                          .state =
                                      false;
                                  setState(() {});
                                },
                              ),
                            ),
                          )
                        : null,
                  ),
                
                ),
                SizedBox(height: 4.h),
                BlocConsumer<OtpCubit, OtpState>(
                  listener: (context, state) {
                    state.maybeWhen(
                      success: (_) {
                        context.push(
                          AppRoutes.otpVerification.withLeadingSlash(),
                          extra: OtpVerificationScreenParams(
                            countryCode: selectedCountry.countryCode,
                            identifier: _controller.text,
                          ),
                        );
                      },
                      orElse: () {},
                    );
                  },
                  builder: (context, state) {
                    return state.maybeWhen(
                      loading: () => const Center(
                        child: CircularProgressIndicator(color: AppColors.black),
                      ),
                      orElse: () => ElevatedButton(
                        onPressed:isValid? () {
                          context.read<OtpCubit>().sendOTP(
                            countryCode: selectedCountry.countryCode,
                            identifier: _controller.text,
                          );
                        }:null,
                        child: Text("Sign In"),
                        style: AppStyles.primaryButton,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
