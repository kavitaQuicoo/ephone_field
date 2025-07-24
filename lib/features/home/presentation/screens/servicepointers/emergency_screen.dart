import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/core/ui/widgets/custom_button.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> _valueNotifier = ValueNotifier<bool>(false);
    return Scaffold(
      backgroundColor: Colors.red,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(10.h),
        child: Column(
          children: [
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomBackButton(fontColor: AppColors.white),
                SizedBox(width: 22.w),

                Text(
                  "Emergency",
                  style: TextStyle(
                    color: AppColors.white,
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
          crossAxisAlignment: CrossAxisAlignment.center,

          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),

              decoration: BoxDecoration(
                border: Border.all(color: AppColors.white),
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
                      color: AppColors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    "S558DCH",
                    style: TextStyle(
                      fontSize: 20.px,
                      color: AppColors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "Toyota Camry Ascent • White",
                    style: TextStyle(
                      fontSize: 14.px,
                      color: AppColors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Divider(thickness: 1, color: AppColors.white),
                  SizedBox(height: 1.h),
                  Text(
                    "Current Location",
                    style: TextStyle(
                      fontSize: 16.px,
                      color: AppColors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        "230 East PKwy, Northfield\nSA 5085 Australia",
                        style: TextStyle(
                          fontSize: 14.px,
                          color: AppColors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Spacer(),
                      Assets.images.mapLocator3.image(
                        width: 28.px,
                        height: 28.px,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () {
                launchUrl(Uri.parse('tel:000'));
              },
              child: Assets.images.sos2.image(width: 100.w, height: 100.w),
            ),
            Center(
              child: Text(
                "Please Standby, we are currently requesting for help",

                style: TextStyle(
                  color: AppColors.white,

                  fontSize: 19.px,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
