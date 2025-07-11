import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/custom_button.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class AddAReportScreen extends StatelessWidget {
  const AddAReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 35.h,
      color: AppColors.white,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 3.w, right: 3.w, top: 2.h),

            child: Row(
              children: [
                SizedBox(width: 30.w),
                Text(
                  "Add a Report",
                  style: TextStyle(
                    color: AppColors.black,
                    fontSize: 20.px,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: EdgeInsets.all(1.w),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.grey_50),
                    child: Icon(Icons.close_rounded, color: AppColors.black, size: 20.px),
                  ),
                ),
              ],
            ),
          ),
          Divider(color: AppColors.grey_50, thickness: 1),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        InkWell(
                          onTap: () {
                            showAddAReportBottomSheet(
                              context,
                              image: Container(
                                padding: EdgeInsets.all(2.w),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Assets.svg.carCrash.svg(width: 38.px, height: 38.px),
                              ),
                              title: "Crash",
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: Assets.svg.carCrash.svg(width: 38.px, height: 38.px),
                          ),
                        ),
                        Text(
                          "Crash",
                          style: TextStyle(
                            color: AppColors.grey_500,
                            fontSize: 14.px,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () {
                        showAddAReportBottomSheet(
                          context,
                          image: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: Assets.svg.slowdown.svg(width: 38.px, height: 38.px),
                          ),
                          title: "Slowdown",
                        );
                      },

                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: Assets.svg.slowdown.svg(width: 38.px, height: 38.px),
                          ),
                          Text(
                            "Slowdown",
                            style: TextStyle(
                              color: AppColors.grey_500,
                              fontSize: 14.px,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        showAddAReportBottomSheet(
                          context,
                          image: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: AppColors.redOrange,
                              shape: BoxShape.circle,
                            ),
                            child: Assets.svg.breakdown.svg(width: 38.px, height: 38.px),
                          ),
                          title: "Breakdown",
                        );
                      },

                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: AppColors.redOrange,
                              shape: BoxShape.circle,
                            ),
                            child: Assets.svg.breakdown.svg(width: 38.px, height: 38.px),
                          ),
                          Text(
                            "Breakdown",
                            style: TextStyle(
                              color: AppColors.grey_500,
                              fontSize: 14.px,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 3.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        showAddAReportBottomSheet(
                          context,
                          image: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: AppColors.redOrange,
                              shape: BoxShape.circle,
                            ),
                            child: Assets.svg.construction.svg(width: 38.px, height: 38.px),
                          ),
                          title: "Construction",
                        );
                      },

                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: AppColors.redOrange,
                              shape: BoxShape.circle,
                            ),
                            child: Assets.svg.construction.svg(width: 38.px, height: 38.px),
                          ),
                          Text(
                            "Construction",
                            style: TextStyle(
                              color: AppColors.grey_500,
                              fontSize: 14.px,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        showAddAReportBottomSheet(
                          context,
                          image: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: AppColors.redOrange,
                              shape: BoxShape.circle,
                            ),

                            child: Assets.svg.laneClosure.svg(width: 38.px, height: 38.px),
                          ),
                          title: "Lane Closure",
                        );
                      },

                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: AppColors.redOrange,
                              shape: BoxShape.circle,
                            ),

                            child: Assets.svg.laneClosure.svg(width: 38.px, height: 38.px),
                          ),
                          Text(
                            "Lane Closure",
                            style: TextStyle(
                              color: AppColors.grey_500,
                              fontSize: 14.px,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        showAddAReportBottomSheet(
                          context,
                          image: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: AppColors.purple_500,
                              shape: BoxShape.circle,
                            ),
                            child: Assets.svg.speedTrap.svg(width: 38.px, height: 38.px),
                          ),
                          title: "Speed Trap",
                        );
                      },

                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: AppColors.purple_500,
                              shape: BoxShape.circle,
                            ),
                            child: Assets.svg.speedTrap.svg(width: 38.px, height: 38.px),
                          ),
                          Text(
                            "Speed Trap",
                            style: TextStyle(
                              color: AppColors.grey_500,
                              fontSize: 14.px,
                              fontWeight: FontWeight.w600,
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
        ],
      ),
    );
  }
}

void showAddAReportBottomSheet(
  BuildContext context, {
  required Widget image,
  required String title,
}) {
  showModalBottomSheet(
    context: context,
    clipBehavior: Clip.hardEdge,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(10.px))),
    isDismissible: false,
    backgroundColor: Colors.white,
    builder: (context) => Container(
      padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
      height: 35.h,
      child: Column(
        children: [
          Row(
            children: [
              Spacer(),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  padding: EdgeInsets.all(1.w),
                  decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.grey_50),
                  child: Icon(Icons.close_rounded, color: AppColors.black, size: 20.px),
                ),
              ),
            ],
          ),
          image,
          SizedBox(height: 2.h),
          Text(
            "Adding $title to the map",
            style: TextStyle(color: AppColors.black, fontSize: 14.px, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 2.h),
          SizedBox(
            width: 90.w,
            height: 5.h,
            child: CustomButton(title: "Add"),
          ),
        ],
      ),
    ),
  );
}
