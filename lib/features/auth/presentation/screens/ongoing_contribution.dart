import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/features/auth/presentation/widgets/contribution_expandable_card.dart';
import 'package:sizer/sizer.dart';

class OngoingContributionScreen extends StatelessWidget {
  const OngoingContributionScreen({super.key});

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
                  onBack: () => context.goNamed(AppRoutes.chooseYourCity),
                ),
                SizedBox(width: 20.w),
                Text(
                  "Contribution",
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
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Choose how you want to earn\nwith Quicoo",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 18.px,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),
              ContributionExpandableCard(
                title: "Rideshare Services",
                type: ContributionExpandableCardType.rider,
              ),
              SizedBox(height: 2.h),
              ContributionExpandableCard(
                title: "Courier Services",
                type: ContributionExpandableCardType.courier,
              ),
              SizedBox(height: 34.h),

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
                                "onBack": AppRoutes.onGoingContribution,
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

              InkWell(
                onTap: () => context.goNamed(AppRoutes.chooseYourEarningStyle),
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
              SizedBox(height: 3.h),
            ],
          ),
        ),
      ),
    );
  }
}
