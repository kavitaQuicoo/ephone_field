import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/custom_button.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/profile/component/custom_phone_field.dart';
import 'package:quicoo_driver_app/features/profile/models/profile_verification_type.dart';
import 'package:quicoo_driver_app/features/profile/models/user_modal.dart';
import 'package:quicoo_driver_app/features/profile/providers/country_provider.dart';
import 'package:quicoo_driver_app/features/profile/providers/user_provider.dart';
import 'package:quicoo_driver_app/features/profile/profile_cubit/profile_cubit.dart';
import 'package:quicoo_driver_app/features/profile/screen/gender_selection_container.dart';
import 'package:quicoo_driver_app/features/profile/models/update_profile.dart';
import 'package:quicoo_driver_app/features/profile/screen/otp_verification_modal_container.dart';
import 'package:quicoo_driver_app/models/country_data_model.dart'
    as countryModel;
import 'package:sizer/sizer.dart';

class SetUpdateProfileScreen extends ConsumerStatefulWidget {
  final bool showSkip; // 'onboarding' or null
  const SetUpdateProfileScreen({super.key, this.showSkip = true});

  @override
  ConsumerState<SetUpdateProfileScreen> createState() =>
      _SetUpdateProfileScreenState();
}

class _SetUpdateProfileScreenState
    extends ConsumerState<SetUpdateProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _dateController = TextEditingController();

  bool isEmailVerified = false;
  bool isPhoneVerified = false;

  String selectedGender = '';
  String selectedDate = '';
  countryModel.CountryModel? selectedCountry;

  final nameRegExp = RegExp(r'^[a-zA-Z]+$');

  Timer? _profileTimer;

  // Add scaffold key
  final _scaffoldKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    if (widget.showSkip) {
      GetIt.I<IAuthLocalStorageService>().saveLastOnboardingScreen(
        AppRoutes.setUpdateProfileScreen,
      );
      GetIt.I<IAuthLocalStorageService>().saveSkip(widget.showSkip);
    }
    getData();

    // Start polling every 5 seconds
    _profileTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) return;

      getProfile();
    });
  }

  Future<void> getProfile() async {
    try {
      await ref.refresh(userProfileProvider.notifier).fetchUser();
      debugPrint("✅ Profile refreshed at ${DateTime.now()}");
    } catch (e) {
      debugPrint("❌ Failed to refresh profile: $e");
    }
  }

  @override
  void dispose() {
    _profileTimer?.cancel();
    super.dispose();
  }

  getData() {
    print("===get data called===");

    final currentUser = ref.read(userProfileProvider);
    if (currentUser != null) {
      _firstNameController.text = currentUser.firstName ?? '';
      _lastNameController.text = currentUser.lastName ?? '';
      _emailController.text = currentUser.email ?? '';
      _mobileController.text = currentUser.phoneNumber ?? '';
      selectedGender = currentUser.gender ?? '';

      if (currentUser.birthDate != null && currentUser.birthDate!.isNotEmpty) {
        selectedDate = currentUser.birthDate!;
        _dateController.text = currentUser.birthDate!;
      }

      // Verified flags
      isEmailVerified = currentUser.email?.isNotEmpty ?? false;
      isPhoneVerified = currentUser.phoneNumber?.isNotEmpty ?? false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Reset verification when edited
    _emailController.addListener(() {
      final currentUser = ref.read(userProfileProvider);
      if (_emailController.text.trim() != currentUser?.email) {
        setState(() => isEmailVerified = false);
      }
    });

    _mobileController.addListener(() {
      final currentUser = ref.read(userProfileProvider);
      if (_mobileController.text.trim() != currentUser?.phoneNumber) {
        setState(() => isPhoneVerified = false);
      }
    });

    // Set default country
    final countriesData = ref.read(countryProvider)?.data?.countries;
    final currentUser = ref.read(userProfileProvider);
    if (countriesData != null && countriesData.isNotEmpty) {
      selectedCountry = countriesData.firstWhere(
        (c) => c.countryCode == currentUser?.countryCode,
        orElse: () => countriesData.first,
      );
    }
  }

  String? validateFirstName(String value) {
    if (value.isEmpty || !nameRegExp.hasMatch(value)) {
      return 'First name can only contain letters';
    }
    return null;
  }

  String? validateLastName(String value) {
    if (value.isEmpty || !nameRegExp.hasMatch(value)) {
      return 'Last name can only contain letters';
    }
    return null;
  }

  String? validateEmail(String value) {
    if (value.isEmpty) return 'Email required';
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(value)) return 'Invalid email';
    return null;
  }

  Widget _buildTopBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 6.h),
          BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              return GestureDetector(
                onTap: () => context.goNamed(AppRoutes.dashboard),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 1.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (!widget.showSkip) ...[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(width: 3.w),
                            Icon(
                              Icons.arrow_back,
                              size: 18,
                              color: AppColors.grey_200,
                            ),
                            SizedBox(width: 2.w), // 👈 instead of Spacer()
                          ],
                        ),
                      ],

                      if (widget.showSkip) ...[
                        SizedBox(width: 2.w), // 👈 instead of Spacer()
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Skip",
                              style: TextStyle(
                                fontSize: 13.px,
                                color: AppColors.grey_200,
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_outlined,
                              size: 18.px,
                              color: AppColors.grey_200,
                            ),
                            SizedBox(width: 2.w),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
          GestureDetector(
            onTap: () async {
              print("===profile tapped==widget.showSkip=${widget.showSkip}");
              GetIt.I<IAuthLocalStorageService>().saveSkip(widget.showSkip);

              context
                  .push(AppRoutes.uploadProfilePicture.withLeadingSlash())
                  .then((_) {
                    // Delayed refresh after 8 seconds
                    Future.delayed(const Duration(seconds: 8), () {
                      if (mounted) {
                        print("===== 8 seconds passed, refreshing =====");
                        setState(() {
                          getData();
                        });
                      }
                    });
                  });
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Profile',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  "Set your Profile",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 1.h),
                const ProfileWithIcon(),
                SizedBox(height: 2.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Update the showAppSnackBar to use scaffold key
  void _showSnackBar(String message) {
    if (!mounted) return;
    _scaffoldKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 18, color: Color(0xFF212121)),
        ),
        backgroundColor: const Color(0xFFF5BC2F),
        behavior: SnackBarBehavior.fixed,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> _onContinuePressed() async {
    if (!mounted) return;

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _mobileController.text.trim();

    if (firstName.isEmpty) {
      _showSnackBar("Please enter your first name");
      return;
    }
    if (email.isEmpty) {
      _showSnackBar("Please enter your email");
      return;
    }
    if (phone.isEmpty) {
      _showSnackBar("Please enter your phone number");
      return;
    }

    final user = ref.read(userProfileProvider);
    if (user == null) {
      _showSnackBar("User not found");
      return;
    }

    // Update Profile only after OTP verification
    if (mounted) {
      context.read<ProfileCubit>().updateUserProfile(
        ProfileParam(
          userGuid: user.userGuid.toString(),
          firstName: firstName,
          lastName: lastName,
          phoneNumber: phone,
          email: email.toLowerCase(),
          gender: selectedGender,
          countryCode: selectedCountry?.countryCode ?? user.countryCode,
          birthDate: _dateController.text.trim().isEmpty
              ? ""
              : _dateController.text.trim(),
        ),
      );
    }
  }

  Future<void> _handleOtpVerification(AppUserModel user) async {
    bool emailVerified = isEmailVerified;
    bool phoneVerified = isPhoneVerified;
    final dialCode = countryDialCodes[selectedCountry!.countryCode] ?? 0;

    print("==diacode===$dialCode");

    Future<bool> showOtpDialog(String identifier, String type) async {
      return await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (_) =>
                OtpVerificationDialog(identifier: identifier, type: type),
          ) ??
          false;
    }

    Future<bool> showOtpDialog2(
      String identifier,
      String type,
      String? otp,
    ) async {
      return await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (_) => OtpVerificationDialog2(
              identifier: identifier,
              type: type,
              otp: otp,
              code: '+$dialCode',
            ),
          ) ??
          false;
    }

    // Check and show dialogs sequentially
    if (user.otpEmail != null && user.otpEmail!.isNotEmpty) {
      final result = await showOtpDialog(
        _emailController.text,
        ProfileVerificationType.email,
      );
      setState(() {
        isEmailVerified = result;
        emailVerified = result;
      });
    }

    if (user.otpMobile != null && user.otpMobile!.isNotEmpty) {
      if ((user.otpEmail == null || emailVerified)) {
        if (user.otpEmail!.isNotEmpty) {
          await Future.delayed(const Duration(seconds: 2));
        }
        final result = await showOtpDialog2(
          _mobileController.text,
          ProfileVerificationType.number,
          user.otpMobile,
        );
        setState(() {
          isPhoneVerified = result;
          phoneVerified = result;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final countries = ref.watch(countryProvider)?.data?.countries ?? [];
    selectedCountry ??= countries.isNotEmpty ? countries.first : null;

    return ScaffoldMessenger(
      key: _scaffoldKey,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildTopBar(),
                SizedBox(height: 5.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // First + Last Name
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _firstNameController,
                              validator: (v) => validateFirstName(v!),
                              decoration: InputDecoration(
                                label: RichText(
                                  text: TextSpan(
                                    text: 'First Name ',
                                    style: TextStyle(
                                      color: Color(0xFF9E9E9E),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '*',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                                hintStyle: TextStyle(
                                  color: Color(0xFF9E9E9E),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(40.sp),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 1.h),
                          Expanded(
                            child: TextFormField(
                              controller: _lastNameController,
                              // validator: (v) => validateLastName(v!),
                              decoration: InputDecoration(
                                hintStyle: TextStyle(
                                  color: Color(0xFF9E9E9E),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                labelStyle: TextStyle(
                                  color: Color(0xFF9E9E9E),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                labelText: 'Last Name',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(40.sp),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),

                      // Email (Always Editable)
                      TextFormField(
                        controller: _emailController,
                        validator: (v) => validateEmail(v!),
                        decoration: InputDecoration(
                          label: RichText(
                            text: TextSpan(
                              text: 'Email Address ',
                              style: TextStyle(
                                color: Color(0xFF9E9E9E),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                TextSpan(
                                  text: '*',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                          suffixIcon: isEmailVerified
                              ? const Icon(
                                  Icons.check_circle,
                                  color: Colors.blue,
                                  size: 20,
                                )
                              : null,
                          hintStyle: TextStyle(
                            color: Color(0xFF9E9E9E),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(40.sp),
                          ),
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // Phone (Always Editable)
                      CustomPhoneField(
                        controller: _mobileController,
                        initialCountry: selectedCountry!,
                        isVerified: isPhoneVerified,
                        // hide flag and code when phone is empty
                        showCountryCode: _mobileController.text.isNotEmpty,
                      ),
                      SizedBox(height: 2.h),
                      TextFormField(
                        controller: _dateController,
                        readOnly: true,
                        decoration: InputDecoration(
                          suffixIcon: const Icon(Icons.calendar_today),
                          hintStyle: const TextStyle(
                            color: Color(0xFF9E9E9E),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          labelStyle: const TextStyle(
                            color: Color(0xFF9E9E9E),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          labelText: 'Date of Birth',
                        ),
                        onTap: () async {
                          FocusScope.of(context).unfocus(); // Close keyboard

                          final selectedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime(2000),
                            firstDate: DateTime(1900),
                            lastDate: DateTime.now(),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: ColorScheme.light(
                                    primary: AppColors.black, // Selected color
                                    onPrimary: Colors.white,
                                    onSurface: Colors.black,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );

                          if (selectedDate != null) {
                            final today = DateTime.now();
                            final age =
                                today.year -
                                selectedDate.year -
                                ((today.month < selectedDate.month ||
                                        (today.month == selectedDate.month &&
                                            today.day < selectedDate.day))
                                    ? 1
                                    : 0);

                            if (age < 18) {
                              // ❌ Underage — show SnackBar and clear date
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Age must be at least 18 years old',
                                  ),
                                  // backgroundColor: Colors.redAccent,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              setState(() {
                                _dateController.clear();
                              });
                            } else {
                              // ✅ Valid DOB
                              setState(() {
                                _dateController.text = selectedDate
                                    .toIso8601String()
                                    .split('T')
                                    .first;
                              });
                            }
                          }
                        },
                      ),

                      SizedBox(height: 2.h),

                      // Gender
                      GenderSelectionContainer(
                        selectedGender: selectedGender,
                        onGenderSelected: (value) {
                          selectedGender = value ?? '';
                        },
                      ),
                      SizedBox(height: 5.h),

                      // Continue Button
                      BlocConsumer<ProfileCubit, ProfileState>(
                        listener: (context, state) {
                          state.maybeWhen(
                            updated: (user) async {
                              if (!mounted) return;
                              ref
                                  .read(userProfileProvider.notifier)
                                  .setUser(user);

                              // // Only navigate if both verified (or not required)
                              if ((user.otpEmail == '') &&
                                  (user.otpMobile == '')) {
                                context.goNamed(AppRoutes.dashboard);
                              } else {
                                await _handleOtpVerification(user);
                              }
                            },
                            error: (message) {
                              if (!mounted) return;
                              _showSnackBar(message);
                            },
                            orElse: () {},
                          );
                        },
                        builder: (context, state) {
                          return state.maybeWhen(
                            loading: () => const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.black,
                              ),
                            ),
                            orElse: () => CustomButton(
                              enabled: true,
                              title: isPhoneVerified && isEmailVerified
                                  ? 'Continue'
                                  : 'Next',
                              onTap: () => _onContinuePressed(),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 5.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileWithIcon extends ConsumerStatefulWidget {
  const ProfileWithIcon({super.key});

  @override
  ConsumerState<ProfileWithIcon> createState() => _ProfileWithIconState();
}

class _ProfileWithIconState extends ConsumerState<ProfileWithIcon> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProfileProvider);

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            margin: EdgeInsets.only(top: 2.h),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFAFAFA),
            ),
            child: ClipOval(
              child:
                  user != null &&
                      user.profilePic != null &&
                      user.profilePic!.isNotEmpty
                  ? Image.network(
                      user.profilePic!,
                      fit: BoxFit.cover,
                      width: 120,
                      height: 120,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.person,
                          size: 60,
                          color: Colors.grey[400],
                        );
                      },
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Center(child: CircularProgressIndicator());
                      },
                    )
                  : Icon(Icons.person, size: 60, color: Colors.grey[400]),
            ),
          ),

          // Bottom-right camera icon
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFBFFA39),
              ),
              child: const Icon(Icons.camera_alt, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
