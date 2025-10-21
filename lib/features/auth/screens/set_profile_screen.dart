import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:sizer/sizer.dart';

// Create a provider to persist form data
final profileFormDataProvider = StateNotifierProvider<ProfileFormDataNotifier, ProfileFormData>((ref) {
  return ProfileFormDataNotifier();
});

class ProfileFormData {
  final String firstName;
  final String lastName;
  final String email;
  final String dateOfBirth;

  ProfileFormData({
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.dateOfBirth = '',
  });

  ProfileFormData copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? dateOfBirth,
  }) {
    return ProfileFormData(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    );
  }
}

class ProfileFormDataNotifier extends StateNotifier<ProfileFormData> {
  ProfileFormDataNotifier() : super(ProfileFormData());

  void updateFirstName(String firstName) {
    state = state.copyWith(firstName: firstName);
  }

  void updateLastName(String lastName) {
    state = state.copyWith(lastName: lastName);
  }

  void updateEmail(String email) {
    state = state.copyWith(email: email);
  }

  void updateDateOfBirth(String dateOfBirth) {
    state = state.copyWith(dateOfBirth: dateOfBirth);
  }

  void clearData() {
    state = ProfileFormData();
  }
}

class SetProfileScreen extends ConsumerStatefulWidget {
  const SetProfileScreen({super.key});

  @override
  ConsumerState<SetProfileScreen> createState() => _SetProfileScreenState();
}

class _SetProfileScreenState extends ConsumerState<SetProfileScreen> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  late TextEditingController _dateController;

  @override
  void initState() {
    super.initState();
    
    // Initialize controllers with saved data
    final formData = ref.read(profileFormDataProvider);
    _firstNameController = TextEditingController(text: formData.firstName);
    _lastNameController = TextEditingController(text: formData.lastName);
    _emailController = TextEditingController(text: formData.email);
    _dateController = TextEditingController(text: formData.dateOfBirth);

    // Add listeners to save data as user types
    _firstNameController.addListener(() {
      ref.read(profileFormDataProvider.notifier).updateFirstName(_firstNameController.text);
    });
    _lastNameController.addListener(() {
      ref.read(profileFormDataProvider.notifier).updateLastName(_lastNameController.text);
    });
    _emailController.addListener(() {
      ref.read(profileFormDataProvider.notifier).updateEmail(_emailController.text);
    });
    _dateController.addListener(() {
      ref.read(profileFormDataProvider.notifier).updateDateOfBirth(_dateController.text);
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(10.h),
        child: Column(
          children: [
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomBackButton(),
                SizedBox(width: 23.w),
                Column(
                  children: [
                    Text(
                      "Profile",
                      style: TextStyle(
                        color: AppColors.grey_500,
                        fontSize: 24.px,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      "Set your Profile",
                      style: TextStyle(
                        color: AppColors.grey_400,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                Spacer(),
              ],
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          height: 80.h,
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 3.0.h),
              Text(
                "Profile Name",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 16.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 1.h),
              TextFormField(
                controller: _firstNameController,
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
                  hintText: 'Profile Name',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),

              SizedBox(height: 3.h),
              Text(
                "Mobile Number",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 16.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 1.h),
              TextFormField(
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
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                "Date of Birth",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 16.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 1.h),
              TextFormField(
                controller: _dateController,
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
                  hintText: "Enter your DOB",
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
              SizedBox(height: 3.h),

              Text(
                "Email ID",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 16.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 1.h),
              TextFormField(
                controller: _emailController,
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
                  hintText: "Enter your Email ID",
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),
              Spacer(),
              InkWell(
                onTap: () {
                  // Clear the form data when continuing
                  ref.read(profileFormDataProvider.notifier).clearData();
                  context.push(AppRoutes.dashboard);
                },
                borderRadius: BorderRadius.circular(44.px),
                child: Container(
                  height: 6.h,
                  width: 95.w,
                  decoration: BoxDecoration(
                    color: AppColors.grey_500,
                    borderRadius: BorderRadius.circular(44.px),
                  ),
                  child: Center(
                    child: Text(
                      "Continue",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22.px,
                        fontWeight: FontWeight.w500,
                        color: AppColors.green_500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
