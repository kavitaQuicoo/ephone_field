import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class ChooseEarningStyleScreen extends StatelessWidget {
  const ChooseEarningStyleScreen({super.key});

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
                SizedBox(width: 20.w),
                Text(
                  "Choose Your\nEarning Style",
                  style: TextStyle(
                    color: AppColors.grey_500,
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
                "Revolutionizing the way you earn.\nAt Quicoo, you're in control",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 18.px,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 3.h),
              Container(
                width: 100.w,
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.grey_50, width: 1),
                  borderRadius: BorderRadius.circular(8.px),
                  color: AppColors.white,
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "Fixed Fee",
                          style: TextStyle(
                            color: AppColors.grey_500,
                            fontSize: 16.px,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "Keep everything you earn, every ride.",
                          style: TextStyle(
                            color: AppColors.grey_200,
                            fontSize: 12.px,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          "Pay just \$15/day and keep\n100% of your fares",
                          style: TextStyle(
                            color: AppColors.grey_500,
                            fontSize: 14.px,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          "Best for daily drivers ",
                          style: TextStyle(
                            color: AppColors.purple_500,
                            fontSize: 10.px,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    Assets.images.moneyWallet1.image(width: 22.w),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              Container(
                width: 100.w,
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.grey_50, width: 1),
                  borderRadius: BorderRadius.circular(8.px),
                  color: AppColors.white,
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "Pay Per Ride",
                          style: TextStyle(
                            color: AppColors.grey_500,
                            fontSize: 16.px,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "Pay only when you drive, with total flexibility.",
                          style: TextStyle(
                            color: AppColors.grey_200,
                            fontSize: 12.px,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          "Pay a low 10% commission\nper ride",
                          style: TextStyle(
                            color: AppColors.grey_500,
                            fontSize: 14.px,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          "Ideal for part-time drivers",
                          style: TextStyle(
                            color: AppColors.purple_500,
                            fontSize: 10.px,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    Assets.images.moneyWallet1.image(width: 22.w),
                  ],
                ),
              ),
              SizedBox(height: 3.h),
              Assets.images.banner1.image(width: 100.w, fit: BoxFit.fitWidth),
              SizedBox(height: 3.h),
              Divider(color: AppColors.grey_50),
              SizedBox(height: 3.h),
              Text(
                "Quicoo puts drivers first. Unlike other platforms, we give you the power to decide how you earn. You can also switch models anytime in your profile settings",
                style: TextStyle(
                  color: AppColors.grey_200,
                  fontSize: 12.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              InkWell(
                onTap: () => context.push(
                  AppRoutes.completeYourProfile.withLeadingSlash(),
                ),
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
