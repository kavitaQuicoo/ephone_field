import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class ProofOfTripScreen extends StatelessWidget {
  const ProofOfTripScreen({super.key});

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
                SizedBox(width: 12.w),

                Text(
                  "Proof of Trip Status",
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
      body: Container(
        width: 100.0.w,
        height: 100.h,
        padding: EdgeInsets.symmetric(horizontal: 3.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              "You can share this with law enforcement to share\nyour trip status",
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13.px),
            ),
            SizedBox(height: 2.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 4.h),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.grey_200, width: 1),
                borderRadius: BorderRadius.circular(10.px),
                color: AppColors.grey_50,
              ),
              child: SizedBox(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 15.w,
                      backgroundColor: AppColors.grey_200,
                      child: Icon(
                        Icons.person,
                        color: AppColors.white,
                        size: 50.px,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    SizedBox(
                      width: 50.w,

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Name",
                                style: TextStyle(
                                  fontSize: 13.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_200,
                                ),
                              ),
                              Spacer(),
                              Text(
                                "Nicky Jonas",
                                style: TextStyle(
                                  fontSize: 16.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.black,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),
                          Divider(thickness: 1, color: AppColors.grey_200),
                          SizedBox(height: 1.h),
                          Row(
                            children: [
                              Text(
                                "Status",
                                style: TextStyle(
                                  fontSize: 13.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_200,
                                ),
                              ),
                              Spacer(),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 4.w,
                                  vertical: 1.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.black,
                                  borderRadius: BorderRadius.circular(50.px),
                                ),
                                child: Text(
                                  "Active",
                                  style: TextStyle(
                                    fontSize: 13.px,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.green_500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),
                          Divider(thickness: 1, color: AppColors.grey_200),
                          SizedBox(height: 1.h),
                          Row(
                            children: [
                              Text(
                                "License Plate",
                                style: TextStyle(
                                  fontSize: 13.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_200,
                                ),
                              ),
                              Spacer(),
                              Text(
                                "C1226",
                                style: TextStyle(
                                  fontSize: 16.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.black,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Container(
              width: 100.w,
              height: 25.h,
              decoration: BoxDecoration(
                color: AppColors.purple_50,
                borderRadius: BorderRadius.circular(10.px),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    width: 100.w,
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.purple_500,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10.px),
                        topRight: Radius.circular(10.px),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        "Trip Started 11:45 PM  Nov 13, 2024",
                        style: TextStyle(
                          color: AppColors.green_500,
                          fontSize: 16.px,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Assets.images.sedanLeftAngle.image(width: 44.w),
                      Text(
                        "Nicky Jonas is\ncurrently on a Trip\nusing Quicoo App",
                        style: TextStyle(
                          color: AppColors.black,
                          fontSize: 16.px,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Spacer(),
            Padding(
              padding: EdgeInsets.only(left: 4.w),
              child: Text.rich(
                TextSpan(
                  text: 'Law enforcement:\n',
                  style: TextStyle(
                    fontSize: 12.px,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey_300,
                  ),
                  children: <InlineSpan>[
                    TextSpan(
                      text: 'Go to',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                        color: AppColors.grey_500,
                      ),
                    ),
                    TextSpan(
                      text: ' lert.quicoo.com ',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                        color: AppColors.purple_500,
                      ),
                    ),
                    TextSpan(
                      text: 'for any inquires',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                        color: AppColors.grey_500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }
}
