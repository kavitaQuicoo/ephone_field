import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/core/ui/widgets/custom_button.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> _valueNotifier = ValueNotifier<bool>(false);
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
                SizedBox(width: 22.w),

                Text(
                  "Emergency",
                  style: TextStyle(
                    color: AppColors.black,
                    fontSize: 22.px,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Spacer(),
              ],
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),

              decoration: BoxDecoration(
                border: Border.all(color: AppColors.grey_100),
                borderRadius: BorderRadius.circular(8.px),
              ),
              width: 100.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Car Information",
                    style: TextStyle(
                      fontSize: 16.px,
                      color: AppColors.grey_300,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    "S558DCH",
                    style: TextStyle(
                      fontSize: 20.px,
                      color: AppColors.grey_500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "Toyota Camry Ascent • White",
                    style: TextStyle(
                      fontSize: 14.px,
                      color: AppColors.grey_500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "Current Location",
                    style: TextStyle(
                      fontSize: 16.px,
                      color: AppColors.grey_300,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.grey_50,
                        ),
                        child: Assets.images.mapLocator1.image(
                          width: 16.px,
                          height: 16.px,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        "230 East PKwy, Northfield\nSA 5085 Australia",
                        style: TextStyle(
                          fontSize: 20.px,
                          color: AppColors.grey_500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                Assets.images.sos.image(width: 100.w, height: 100.w),
                Text(
                  "SOS",
                  style: TextStyle(
                    fontSize: 50.px,
                    color: AppColors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Text(
              "After  pressing the SOS button, we will\ncontact the nearest hospital, police\nstation to your current location. ",

              style: TextStyle(color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}
