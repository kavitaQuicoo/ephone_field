import 'package:ephone_field/ephone_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:quicoo_driver_app/core/ui/widgets/logout_button.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/state/country_app_state/country_app_state.dart';
import 'package:quicoo_driver_app/models/country_data_model.dart' as countryModel;
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/custom_button.dart';
import 'package:quicoo_driver_app/features/profile/models/profile_verification_type.dart';
import 'package:quicoo_driver_app/features/profile/models/update_profile.dart';
import 'package:quicoo_driver_app/features/profile/profile_cubit/profile_cubit.dart';
import 'package:quicoo_driver_app/features/profile/screen/gender_selection_container.dart';
import 'package:quicoo_driver_app/features/profile/screen/otp_verification_modal_container.dart';
import 'package:quicoo_driver_app/state/user_app_state/user_app_state.dart';
import 'package:sizer/sizer.dart';

// class SetUpdateProfileParam {
//   final String countreCode;

//   SetUpdateProfileParam(this.countreCode);
// }

class SetUpdateProfileScreen extends StatefulWidget {
  final String? countreCode;
  const SetUpdateProfileScreen({this.countreCode, super.key});

  @override
  State<SetUpdateProfileScreen> createState() => _SetUpdateProfileScreenState();
}

class _SetUpdateProfileScreenState extends State<SetUpdateProfileScreen> {
  final TextEditingController _firstNameTextController =
      TextEditingController();
  final TextEditingController _lastNameTextController = TextEditingController();
  final TextEditingController _emailTextController = TextEditingController();
  final TextEditingController _mobileNoTextController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  late ValueNotifier<bool> isformValid;
  final _formKey = GlobalKey<FormState>();
  String selectedGender = "";
  String selectedDate = "";
  countryModel.Country? selectedCountry;
  final nameRegExp = RegExp(r'^[a-zA-Z]+$');

  String? validateFirstName(String value) {
    if (!nameRegExp.hasMatch(value) && value.isNotEmpty) {
      isformValid.value = false;
      return 'The first name may only contain alphabetical characters.';
    }
    isformValid.value = true;
    return null; // Valid
  }

  String? validateLastName(String value) {
    if (!nameRegExp.hasMatch(value) && value.isNotEmpty) {
      isformValid.value = false;
      return 'The last name may only contain alphabetical characters.';
    }
    isformValid.value = true;
    return null; // Valid
  }

  // final List<String> genders = ['Male', 'Female', 'Other'];
  String? validateEmailOrPhone(String value) {
    final numberRegExp = RegExp(r'^\+?\d+$');
    if (value.isNotEmpty) {
      var isNumber = numberRegExp.hasMatch(value);
      if (!isNumber) {
        final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        isformValid.value = emailRegExp.hasMatch(value);
        return null;
      } else {
        var maxLength = Country.values
            .where((c) => c.name == selectedCountry?.countryName)
            .first
            .maxLength;
        if (value.startsWith('+')) {
          isformValid.value = maxLength == value.substring(3).length;
          return null;
          // remove + and next two digits
        } else {
          isformValid.value = false;
          return null;
        }
      }
    }
    isformValid.value = true;
    return null; // Valid
  }

  @override
  void initState() {
    super.initState();
    GetIt.I<IAuthLocalStorageService>().saveLastOnboardingScreen(
      AppRoutes.setUpdateProfileScreen,
    );
    isformValid = ValueNotifier<bool>(false);
    var currentUser = context.read<UserAppState>().currentUser;

    _emailTextController.text = currentUser?.email ?? "";
    _mobileNoTextController.text = currentUser?.phoneNumber ?? "";
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.green_500, // Selected color
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        // selectedDate = pickedDate.toIso8601String();
        selectedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
        _dateController.text = selectedDate.split(' ')[0];
      });
    }
  }

  Widget _buildTopBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.only(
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
              return state.maybeWhen(
                orElse: () {
                  return GestureDetector(
                    onTap: () {
                      context.goNamed(AppRoutes.rideLocationScreen);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 1.h),
                      child: Row(
                        //mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          LogoutButton(),
                          Spacer(),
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
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          GestureDetector(
            onTap: () {
              context.push(AppRoutes.uploadProfilePicture.withLeadingSlash());
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Profile',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                //SizedBox(height: 3.h),
                Text(
                  "Set your Profile",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 1.h),
                ProfileWithIcon(),
                SizedBox(height: 2.h),
              ],
            ),
          ),

          //Spacer(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var countries = context.read<CountryAppState>().countries!;
    // var currentUser = sl.get<AppUserCubit>().currentUser;
    var currentUser = context.read<UserAppState>().currentUser;
    selectedCountry = selectedCountry ?? countries.first;
    // _emailTextController.text = currentUser?.email ?? "";
    // _mobileNoTextController.text = currentUser?.phoneNumber ?? "";
    //selectedCountry = countries.first;
    var enableEmail = currentUser?.email != null && currentUser!.email.isEmpty;
    isformValid.value = _emailTextController.text.isNotEmpty;
    var enableMobbile =
        currentUser?.phoneNumber == null ||
        (currentUser?.phoneNumber != null && currentUser!.phoneNumber.isEmpty);
    isformValid.value = _mobileNoTextController.text.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.white,
      // appBar: PreferredSize(
      //   preferredSize: Size.fromHeight(32.h),
      //   child: Container(
      //     decoration: BoxDecoration(
      //       color: Colors.black,
      //       borderRadius: BorderRadius.only(
      //         bottomLeft: Radius.circular(30),
      //         bottomRight: Radius.circular(30),
      //       ),
      //     ),
      //     child: Column(
      //       crossAxisAlignment: CrossAxisAlignment.center,
      //       children: [
      //         SizedBox(height: 8.h),
      //         BlocBuilder<ProfileCubit, ProfileState>(
      //           builder: (context, state) {
      //             return state.maybeWhen(
      //               orElse: () {
      //                 return GestureDetector(
      //                   onTap: () {
      //                     context.goNamed(AppRoutes.rideLocationScreen);
      //                   },
      //                   child: Row(
      //                     //mainAxisSize: MainAxisSize.min,
      //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //                     children: [
      //                       LogoutButton(),
      //                       Spacer(),
      //                       Row(
      //                         mainAxisSize: MainAxisSize.min,
      //                         children: [
      //                           Text(
      //                             "Skip",
      //                             style: TextStyle(
      //                               fontSize: 13.px,
      //                               color: AppColors.grey_200,
      //                             ),
      //                           ),
      //                           Icon(
      //                             Icons.arrow_forward_ios_outlined,
      //                             size: 18.px,
      //                             color: AppColors.grey_200,
      //                           ),
      //                         ],
      //                       ),
      //                     ],
      //                   ),
      //                 );
      //               },
      //             );
      //           },
      //         ),
      //         GestureDetector(
      //           onTap: () {
      //             context.push(
      //               AppRoutes.uploadProfilePicture.withLeadingSlash(),
      //             );
      //           },
      //           child: Column(
      //             children: [
      //               Text(
      //                 'Profile',
      //                 style: TextStyle(
      //                   fontSize: 24,
      //                   fontWeight: FontWeight.bold,
      //                   color: Colors.white,
      //                 ),
      //               ),
      //               //SizedBox(height: 3.h),
      //               Text(
      //                 "Set your Profile",
      //                 style: TextStyle(
      //                   fontSize: 16,
      //                   fontWeight: FontWeight.w500,
      //                   color: Colors.white,
      //                 ),
      //               ),
      //               SizedBox(height: 1.h),
      //               ProfileWithIcon(),
      //             ],
      //           ),
      //         ),

      //         Spacer(),
      //       ],
      //     ),
      //   ),
      // ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTopBar(),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 5.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _firstNameTextController,
                            cursorColor: AppColors.green_500,
                            onChanged: (value) {
                              validateFirstName(value);
                            },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(40.sp),
                                borderSide: BorderSide(
                                  color: AppColors.grey_100,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(40.sp),
                                borderSide: BorderSide(
                                  color: AppColors.grey_100,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(40.sp),
                                borderSide: BorderSide(
                                  color: AppColors.grey_100,
                                ),
                              ),
                              labelText: 'First Name',
                              labelStyle: TextStyle(color: AppColors.grey_200),
                            ),
                          ),
                        ),
                        SizedBox(width: 1.h),
                        Expanded(
                          child: TextFormField(
                            controller: _lastNameTextController,
                            onChanged: (value) => validateLastName(value),
                            cursorColor: AppColors.green_500,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(40.sp),
                                borderSide: BorderSide(
                                  color: AppColors.grey_100,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(40.sp),
                                borderSide: BorderSide(
                                  color: AppColors.grey_100,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(40.sp),
                                borderSide: BorderSide(
                                  color: AppColors.grey_100,
                                ),
                              ),
                              labelText: 'Last Name',
                              labelStyle: TextStyle(color: AppColors.grey_200),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    TextFormField(
                      controller: _emailTextController,
                      onChanged: (value) => validateEmailOrPhone(value),
                      enabled: enableEmail,
                      cursorColor: AppColors.green_500,
                      decoration: InputDecoration(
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
                        suffixIcon:
                            currentUser?.email != null &&
                                currentUser!.email.isNotEmpty
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: Colors.blue,
                                    size: 20,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Verified',
                                    style: TextStyle(
                                      color: Colors.blue,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                ],
                              )
                            : null,
                        labelText: "Email ID",
                        labelStyle: TextStyle(color: AppColors.grey_200),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    // TextFormField(
                    //   controller: _mobileNoTextController,
                    //   enabled:
                    //       currentUser?.phoneNumber == null ||
                    //       (currentUser?.phoneNumber != null &&
                    //           currentUser!.phoneNumber!.isEmpty),
                    //   cursorColor: AppColors.green_500,
                    //   decoration: InputDecoration(
                    //     border: OutlineInputBorder(
                    //       borderRadius: BorderRadius.circular(40.sp),
                    //       borderSide: BorderSide(color: AppColors.grey_100),
                    //     ),
                    //     focusedBorder: OutlineInputBorder(
                    //       borderRadius: BorderRadius.circular(40.sp),
                    //       borderSide: BorderSide(color: AppColors.grey_100),
                    //     ),
                    //     labelText: "Mobile No",
                    //     labelStyle: TextStyle(color: AppColors.grey_200),
                    //     enabledBorder: OutlineInputBorder(
                    //       borderRadius: BorderRadius.circular(40.sp),
                    //       borderSide: BorderSide(color: AppColors.grey_100),
                    //     ),
                    //     hintStyle: TextStyle(color: AppColors.grey_200),
                    //   ),
                    // ),
                    EPhoneField(
                      // enabled: enableMobbile,
                      controller: _mobileNoTextController,
                      phoneValidator: (value) {
                        if (value != null) {
                          return validateEmailOrPhone(value);
                        }
                        return null;
                      },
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
                        selectedCountry = countries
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
                        hintText: 'phone Number',
                        hintStyle: TextStyle(color: AppColors.grey_200),
                        suffixIcon:
                            currentUser?.phoneNumber != null &&
                                currentUser!.phoneNumber.isNotEmpty
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: Colors.blue,
                                    size: 20,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Verified',
                                    style: TextStyle(
                                      color: Colors.blue,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                ],
                              )
                            : null,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    TextFormField(
                      controller: _dateController,
                      readOnly: true, // Prevent keyboard
                      cursorColor: AppColors.green_500,
                      onTap: () => _selectDate(context),
                      decoration: InputDecoration(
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
                        labelText: "Date of Birth",
                        labelStyle: TextStyle(color: AppColors.grey_200),
                        suffixIcon: IconButton(
                          icon: Icon(
                            Icons.calendar_today,
                            color: AppColors.grey_200,
                          ),
                          onPressed: () => _selectDate(context),
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    GenderSelectionContainer(
                      onGenderSelected: (value) {
                        selectedGender = value ?? '';
                      },
                    ),
                    SizedBox(height: 5.h),
                    BlocConsumer<ProfileCubit, ProfileState>(
                      listener: (context, state) {
                        state.maybeWhen(
                          updated: (user) async {
                            var currentUser = context
                                .read<UserAppState>()
                                .currentUser;
                            if (_emailTextController.text.isNotEmpty &&
                                currentUser?.email !=
                                    _emailTextController.text) {
                              await showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (_) => PopScope(
                                  canPop: false,
                                  child: OtpVerificationDialog(
                                    identifier: _emailTextController.text,
                                    type: ProfileVerificationType.email,
                                  ),
                                ),
                              );
                            } else if (_mobileNoTextController
                                    .text
                                    .isNotEmpty &&
                                currentUser?.phoneNumber !=
                                    _mobileNoTextController.text) {
                              await showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (_) => PopScope(
                                  canPop: false,
                                  child: OtpVerificationDialog(
                                    identifier: _mobileNoTextController.text,
                                    type: ProfileVerificationType.number,
                                  ),
                                ),
                              );
                            } else {
                              context.read<UserAppState>().setUser(user);
                              context.goNamed(AppRoutes.rideLocationScreen);
                            }
                          },

                          orElse: () {
                          },
                        );
                      },
                      builder: (context, state) {
                        return state.maybeWhen(
                          orElse: () {
                            return ValueListenableBuilder(
                              valueListenable: isformValid,
                              builder: (context, value, child) {
                                return CustomButton(
                                  enabled: value,
                                  title: "Continue",
                                  onTap: () {
                                    var user = context
                                        .read<UserAppState>()
                                        .currentUser;
                                    context
                                        .read<ProfileCubit>()
                                        .updateUserProfile(
                                          ProfileParam(
                                            userGuid: user!.userGuid,
                                            firstName:
                                                _firstNameTextController.text,
                                            lastName:
                                                _lastNameTextController.text,
                                            phoneNumber:
                                                _mobileNoTextController.text,
                                            email: _emailTextController.text,
                                            gender: selectedGender,
                                            countryCode:
                                                selectedCountry?.countryCode ??
                                                user.countryCode,
                                            birthDate: selectedDate,
                                          ),
                                        );
                                  },
                                );
                                // return InkWell(
                                //   onTap: value
                                //       ? () async {
                                //           sl<ProfileCubit>().updateUserProfile(
                                //             ProfileParam(
                                //               userGuid: widget.userGuid,
                                //               firstName:
                                //                   _firstNameTextController.text,
                                //               lastName:
                                //                   _lastNameTextController.text,
                                //               phoneNumber:
                                //                   _mobileNoTextController.text,
                                //               email: _emailTextController.text,
                                //               gender: selectedGender,
                                //               countryCode:
                                //                   selectedCountry?.countryCode,
                                //               birthDate: selectedDate,
                                //             ),
                                //           );
                                //           // await showDialog(
                                //           //   context: context,
                                //           //   barrierDismissible: false,
                                //           //   builder: (_) {
                                //           //     return OtpVerificationDialog(
                                //           //       identifier: "4523658798658",
                                //           //       type: ProfileVerificationType.number,
                                //           //     );
                                //           //   },
                                //           // );
                                //         }
                                //       : null,
                                //   borderRadius: BorderRadius.circular(44.px),
                                //   child: Container(
                                //     height: 6.h,
                                //     width: 95.w,
                                //     decoration: BoxDecoration(
                                //       color: AppColors.grey_500,
                                //       borderRadius: BorderRadius.circular(44.px),
                                //     ),
                                //     child: Center(
                                //       child: Text(
                                //         "Continue",
                                //         textAlign: TextAlign.center,
                                //         style: TextStyle(
                                //           fontSize: 22.px,
                                //           fontWeight: FontWeight.w500,
                                //           color: AppColors.green_500,
                                //         ),
                                //       ),
                                //     ),
                                //   ),
                                // );
                              },
                            );
                          },
                          loading: () {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.black,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileWithIcon extends StatelessWidget {
  const ProfileWithIcon({super.key});

  @override
  Widget build(BuildContext context) {
    var user = context.read<UserAppState>().currentUser;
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
            child: user != null && user.profilePic.isNotEmpty
                ? ClipOval(
                    child: Image.network(
                      user.profilePic,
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
                    ),
                  )
                : null,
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