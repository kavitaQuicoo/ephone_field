import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/features/auth/presentation/widgets/document_list_item.dart';
import 'package:quicoo_driver_app/features/onboarding/data/mock_data.dart';
import 'package:sizer/sizer.dart';

class CompleteYourProfileScreen extends StatelessWidget {
  const CompleteYourProfileScreen({super.key});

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
                  onBack: () =>
                      context.goNamed(AppRoutes.chooseYourEarningStyle),
                ),
                SizedBox(width: 24.w),
                Text(
                  "Welcome",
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: Text(
                "Please fill Required Steps",
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 18.px,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: Text(
                "Here’s what you need to do to set up\nyour account.",
                style: TextStyle(
                  color: AppColors.grey_300,
                  fontSize: 14.px,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Spacer(),
                      Text.rich(
                        TextSpan(
                          text: '1',
                          style: TextStyle(
                            fontSize: 16.px,
                            fontWeight: FontWeight.w600,
                            color: AppColors.grey_500,
                          ),
                          children: <InlineSpan>[
                            TextSpan(
                              text: '/11 items',
                              style: TextStyle(
                                fontSize: 12.px,
                                fontWeight: FontWeight.w500,
                                color: AppColors.grey_300,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 14.w,
                    child: LinearProgressIndicator(
                      minHeight: 1.h,
                      value: 0.1,
                      borderRadius: BorderRadius.circular(30.px),
                      backgroundColor: AppColors.black,
                      color: AppColors.green_500,
                    ),
                  ),
                ],
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              itemCount: documentItems.length + 1,
              separatorBuilder: (context, index) =>
                  Divider(thickness: 1, color: AppColors.grey_50),
              physics: NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                if (index < documentItems.length) {
                  return DocumentListItemWidget(
                    onTap: () =>
                        context.goNamed(AppRoutes.uploadProfilePicture),
                    subtitle: documentItems[index].subtitle,
                    documentStatus: documentItems[index].status,
                    title: documentItems[index].title,
                  );
                } else {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    child: Text(
                      "Australian regulations require applications to pass all checks to be eligible to work as a rideshare driver",
                      style: TextStyle(
                        color: AppColors.orange_500,
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }
              },
            ),
            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: InkWell(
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
            ),
            SizedBox(height: 3.h),
          ],
        ),
      ),
    );
  }
}
