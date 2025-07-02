import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

class UploadCpvrScreen extends StatelessWidget {
  const UploadCpvrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: AppColors.white,
        title: Text(
          "CPVR",
          style: TextStyle(
            color: AppColors.grey_500,
            fontSize: 24.px,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            context.goNamed(AppRoutes.completeYourProfile);
          },
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.grey_200,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4.h),
            Text(
              "You are NOT required to upload a CPVR document.",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 12.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              "Your vehicle must be registered as a commercial passenger vehicle. Registered commercial passenger vehicles are legally allowed to provide commercial vehicle services in Victoria.",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 12.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              "To apply for CPVR, you will need:\n",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 12.px,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              "- Your vehicle details\n\n- Your Victorian driver accreditation number OR;\n\n- A copy of your Australian drivers licence and passport (current, expired within last two years but not cancelled)",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 12.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              "Register Now",

              style: TextStyle(
                color: AppColors.orange_500,
                fontSize: 16.px,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.orange_500,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 4.h),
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
                Text(
                  "I declare the above is true and correct",
                  style: TextStyle(
                    color: AppColors.grey_500,
                    fontSize: 14.px,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Spacer(),
            InkWell(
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
                    "Submit",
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
    );
  }
}
