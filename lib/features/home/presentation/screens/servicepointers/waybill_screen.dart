import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:sizer/sizer.dart';

class WaybillScreen extends StatelessWidget {
  const WaybillScreen({super.key});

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
                SizedBox(width: 26.w),

                Text(
                  "Waybill",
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Trip Summary",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.px),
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
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Trip:",
                          style: TextStyle(
                            fontSize: 13.px,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                        Spacer(),
                        SizedBox(
                          width: 50.w,

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "10772434",
                                style: TextStyle(
                                  fontSize: 12.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_400,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Divider(thickness: 1, color: AppColors.grey_200),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Rate:",
                          style: TextStyle(
                            fontSize: 13.px,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                        Spacer(),
                        SizedBox(
                          width: 50.w,

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "A\$ 10.58 Base Fare + A\$ 3.78\nper minute + A\$ 3.78 Kms",
                                style: TextStyle(
                                  fontSize: 12.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_400,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Divider(thickness: 1, color: AppColors.grey_200),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Passenger Name:",
                          style: TextStyle(
                            fontSize: 13.px,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                        Spacer(),
                        SizedBox(
                          width: 50.w,

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "Josh Konstas",
                                style: TextStyle(
                                  fontSize: 12.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_400,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Divider(thickness: 1, color: AppColors.grey_200),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Via:",
                          style: TextStyle(
                            fontSize: 13.px,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                        Spacer(),
                        SizedBox(
                          width: 50.w,

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "Quicoo",
                                style: TextStyle(
                                  fontSize: 12.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_400,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Divider(thickness: 1, color: AppColors.grey_200),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "From:",
                          style: TextStyle(
                            fontSize: 13.px,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                        Spacer(),
                        SizedBox(
                          width: 50.w,

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "Jadavpur, Kolkata, West\nBengal, 7000032, India ",
                                style: TextStyle(
                                  fontSize: 12.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_400,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Divider(thickness: 1, color: AppColors.grey_200),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "To:",
                          style: TextStyle(
                            fontSize: 13.px,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                        Spacer(),
                        SizedBox(
                          width: 50.w,

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "8B Bus Terminus Road\nJadavpur, Kolkata,\nWest Bengal",
                                style: TextStyle(
                                  fontSize: 12.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              "Driver",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.px),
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
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Name:",
                          style: TextStyle(
                            fontSize: 13.px,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                        Spacer(),
                        SizedBox(
                          width: 50.w,

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "Nicky Jonas",
                                style: TextStyle(
                                  fontSize: 12.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_400,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Divider(thickness: 1, color: AppColors.grey_200),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "License\nPlate:",
                          style: TextStyle(
                            fontSize: 13.px,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                        Spacer(),
                        SizedBox(
                          width: 50.w,

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "C1226",
                                style: TextStyle(
                                  fontSize: 12.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_400,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Divider(thickness: 1, color: AppColors.grey_200),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Passenger Capacity:",
                          style: TextStyle(
                            fontSize: 13.px,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ),
                        Spacer(),
                        SizedBox(
                          width: 50.w,

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "2",
                                style: TextStyle(
                                  fontSize: 12.px,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey_400,
                                ),
                              ),
                              SizedBox(height: 1.h),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
