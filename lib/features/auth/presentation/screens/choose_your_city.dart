import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:sizer/sizer.dart';

class ChooseYourCityScreen extends StatelessWidget {
  const ChooseYourCityScreen({super.key});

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
                CustomBackButton(
                  onBack: () => context.goNamed(AppRoutes.setProfile),
                ),
                SizedBox(width: 13.w),
                Text(
                  "Choose Your City",
                  style: TextStyle(
                    color: AppColors.orange_500,
                    fontSize: 24.px,
                    fontWeight: FontWeight.w700,
                  ),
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
              SizedBox(height: 2.0.h),
              Text(
                "Earn with Quicoo",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 18.px,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "Decide when, where and how you want to earn ",
                style: TextStyle(
                  color: AppColors.grey_300,
                  fontSize: 14.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                "Where would you like to earn?",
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
                  hintText: 'Melbourne',
                  hintStyle: TextStyle(color: AppColors.grey_200),
                ),
              ),

              SizedBox(height: 3.h),
              Text(
                "Referral Code(optional)",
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
              Row(
                children: [
                  Radio<bool>(
                    overlayColor: WidgetStatePropertyAll(AppColors.green_500),
                    focusColor: AppColors.green_500,
                    activeColor: AppColors.green_500,
                    value: true,
                    groupValue: true,
                    onChanged: (value) {},
                  ),
                  Text.rich(
                    TextSpan(
                      text: 'By signing up. you agree to the',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                        color: AppColors.grey_200,
                      ),
                      children: <InlineSpan>[
                        TextSpan(
                          text: ' Terms of service ',
                          style: TextStyle(
                            fontSize: 12.px,
                            fontWeight: FontWeight.w500,
                            color: AppColors.grey_500,
                          ),
                        ),
                        TextSpan(
                          text: 'and ',
                          style: TextStyle(
                            fontSize: 12.px,
                            fontWeight: FontWeight.w500,
                            color: AppColors.grey_200,
                          ),
                        ),
                        TextSpan(
                          text: '\nPrivacy policy. ',
                          style: TextStyle(
                            fontSize: 12.px,
                            fontWeight: FontWeight.w500,
                            color: AppColors.grey_500,
                          ),
                        ),
                        TextSpan(
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => context.goNamed(
                              AppRoutes.termsandConditions,
                              queryParameters: {
                                "onBack": AppRoutes.chooseYourCity,
                              },
                            ),
                          text: 'View Terms',
                          style: TextStyle(
                            fontSize: 12.px,
                            fontWeight: FontWeight.w500,
                            color: AppColors.green_600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Spacer(),
              InkWell(
                onTap: () => context.goNamed(AppRoutes.onGoingContribution),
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
                      "Next",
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
