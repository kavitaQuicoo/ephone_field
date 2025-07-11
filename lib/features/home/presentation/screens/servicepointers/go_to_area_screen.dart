import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/core/ui/widgets/custom_button.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class GoToAreaScreen extends StatelessWidget {
  const GoToAreaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locationValueNotifier = ValueNotifier<String>("");
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(10.h),
        child: Column(
          children: [
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomBackButton(),
                SizedBox(width: 18.w),
                Text(
                  "Go To Area",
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
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: AppColors.orange_50,
                  border: Border.all(color: AppColors.orange_200),
                  borderRadius: BorderRadius.circular(8.px),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text("Get orders to your\nhome or anywhere you\nwant to go"),
                        Spacer(),
                        Assets.images.loveLocation.image(),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: AppColors.purple_500, size: 12.px),
                        SizedBox(width: 1.w),
                        Text(
                          "Know more",
                          style: TextStyle(
                            color: AppColors.purple_500,
                            fontSize: 10.px,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                "Select destinations (switch on up to 1 area)",
                style: TextStyle(fontSize: 14.px, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 1.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border.all(color: AppColors.grey_50, width: 2),
                  borderRadius: BorderRadius.circular(8.px),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(color: AppColors.green_500, shape: BoxShape.circle),
                      padding: EdgeInsets.all(1.0.w),
                      child: Icon(Icons.home_outlined),
                    ),
                    SizedBox(width: 2.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "Home Location",
                          style: TextStyle(fontSize: 14.px, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          "155-161 East Pkwy, Lightsview SA 5085",
                          style: TextStyle(color: AppColors.grey_300, fontSize: 12.px),
                        ),
                      ],
                    ),
                    Spacer(),
                    Column(
                      children: [
                        ValueListenableBuilder(
                          valueListenable: locationValueNotifier,
                          builder: (context, value, child) {
                            final isActive = locationValueNotifier.value == "home";
                            return CupertinoSwitch(
                              value: isActive,
                              onChanged: (val) {
                                if (val) {
                                  locationValueNotifier.value = "home";
                                } else {
                                  locationValueNotifier.value = "";
                                }
                              },
                              activeTrackColor: AppColors.green_500,
                              thumbColor: isActive ? AppColors.grey_900 : AppColors.grey_300,
                            );
                          },
                        ),
                        SizedBox(height: 3.h),
                        Row(
                          children: [
                            Icon(Icons.edit_rounded, color: AppColors.grey_200, size: 10.px),
                            SizedBox(width: 1.w),
                            Text(
                              "Edit",
                              style: TextStyle(
                                color: AppColors.grey_200,
                                fontSize: 12.px,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border.all(color: AppColors.grey_50, width: 2),
                  borderRadius: BorderRadius.circular(8.px),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(color: AppColors.green_500, shape: BoxShape.circle),
                      padding: EdgeInsets.all(1.0.w),
                      child: Icon(Icons.work_outline_rounded),
                    ),
                    SizedBox(width: 2.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "Work Location",
                          style: TextStyle(fontSize: 14.px, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          "T12A, 299 Toorak Road South Yarra\nVIC-3141",
                          style: TextStyle(color: AppColors.grey_300, fontSize: 12.px),
                        ),
                      ],
                    ),
                    Spacer(),
                    Column(
                      children: [
                        ValueListenableBuilder(
                          valueListenable: locationValueNotifier,
                          builder: (context, value, child) {
                            final isActive = locationValueNotifier.value == "work";
                            return CupertinoSwitch(
                              value: isActive,
                              onChanged: (val) {
                                if (val) {
                                  locationValueNotifier.value = "work";
                                } else {
                                  locationValueNotifier.value = "";
                                }
                              },
                              activeTrackColor: AppColors.green_500,
                              thumbColor: isActive ? AppColors.grey_900 : AppColors.grey_300,
                            );
                          },
                        ),
                        SizedBox(height: 3.h),
                        Row(
                          children: [
                            Icon(Icons.edit_rounded, color: AppColors.grey_200, size: 10.px),
                            SizedBox(width: 1.w),
                            Text(
                              "Edit",
                              style: TextStyle(
                                color: AppColors.grey_200,
                                fontSize: 12.px,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              Divider(color: AppColors.grey_50, thickness: 3),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Text(
                    "Work Radius",
                    style: TextStyle(fontSize: 14.px, fontWeight: FontWeight.w500),
                  ),
                  Spacer(),
                  Icon(Icons.info_outline_rounded, color: AppColors.purple_500, size: 12.px),
                ],
              ),
              SizedBox(height: 1.h),
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: AppColors.grey_50, width: 1),
                          borderRadius: BorderRadius.circular(50.px),
                        ),
                        child: Center(child: Text("5 KMS")),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: AppColors.grey_50, width: 1),
                          borderRadius: BorderRadius.circular(50.px),
                        ),
                        child: Center(child: Text("10 KMS")),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: AppColors.grey_50, width: 1),
                          borderRadius: BorderRadius.circular(50.px),
                        ),
                        child: Center(child: Text("15 KMS")),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: AppColors.grey_50, width: 1),
                          borderRadius: BorderRadius.circular(50.px),
                        ),
                        child: Center(child: Text("60 KMS")),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: AppColors.grey_50, width: 1),
                          borderRadius: BorderRadius.circular(50.px),
                        ),
                        child: Center(child: Text("Others")),
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                          decoration: BoxDecoration(
                            color: AppColors.grey_50,
                            borderRadius: BorderRadius.circular(50.px),
                          ),
                          child: Text(
                            "Enter Radius value per km.",
                            style: TextStyle(color: AppColors.grey_300),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              Divider(color: AppColors.grey_50, thickness: 1),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(color: AppColors.green_500, shape: BoxShape.circle),
                    padding: EdgeInsets.all(1.0.w),
                    child: Icon(Icons.pin_drop_outlined),
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    "Set location on map",
                    style: TextStyle(fontSize: 14.px, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              Divider(color: AppColors.grey_50, thickness: 1),
              SizedBox(height: 1.h),
              CustomButton(title: "Add new area"),
              SizedBox(height: 5.h),
            ],
          ),
        ),
      ),
    );
  }
}
