import 'package:dashed_circular_progress_bar/dashed_circular_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/core/ui/widgets/custom_button.dart';
import 'package:sizer/sizer.dart';
import 'package:wheel_picker/wheel_picker.dart';

class TakeABreakScreen extends StatelessWidget {
  const TakeABreakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<double> _valueNotifier = ValueNotifier(0);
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
                SizedBox(width: 18.w),

                Text(
                  "Driving Hours",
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              width: 100.0.w,
              padding: EdgeInsets.symmetric(horizontal: 5.0.w, vertical: 2.h),
              decoration: BoxDecoration(color: AppColors.grey_500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  DashedCircularProgressBar.aspectRatio(
                    aspectRatio: 2, // width ÷ height
                    progress: 80,
                    valueNotifier: _valueNotifier,
                    startAngle: 270,
                    sweepAngle: 180,
                    circleCenterAlignment: Alignment.bottomCenter,
                    foregroundColor: AppColors.green_500,
                    backgroundColor: AppColors.white,
                    foregroundStrokeWidth: 5.px,
                    backgroundStrokeWidth: 5.px,
                    animation: true,
                    seekSize: 10.px,
                    seekColor: AppColors.green_500,

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '2hrs 30 mins',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 30.px,
                          ),
                        ),
                        SizedBox(height: 1.h),

                        Text(
                          'Driving time Available',
                          style: TextStyle(
                            color: AppColors.grey_200,
                            fontWeight: FontWeight.w500,
                            fontSize: 14.px,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 5.w,
                            vertical: 1.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.green_500,
                            borderRadius: BorderRadius.circular(50.px),
                          ),
                          child: Text(
                            "Active",
                            style: TextStyle(
                              color: AppColors.grey_500,
                              fontSize: 13.px,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Row(
                    children: [
                      Text(
                        "Total Driving Time",
                        style: TextStyle(
                          color: AppColors.grey_100,
                          fontWeight: FontWeight.w600,
                          fontSize: 16.px,
                        ),
                      ),
                      Spacer(),
                      Text(
                        "7hr 30min",
                        style: TextStyle(
                          color: AppColors.grey_50,
                          fontWeight: FontWeight.w500,
                          fontSize: 13.px,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Text(
                        "Offline Time Remaining",
                        style: TextStyle(
                          color: AppColors.grey_100,
                          fontWeight: FontWeight.w600,
                          fontSize: 16.px,
                        ),
                      ),
                      Spacer(),
                      Text(
                        "2hr 30min",
                        style: TextStyle(
                          color: AppColors.grey_50,
                          fontWeight: FontWeight.w500,
                          fontSize: 13.px,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Text(
                        "Break Time Remaining",
                        style: TextStyle(
                          color: AppColors.grey_100,
                          fontWeight: FontWeight.w600,
                          fontSize: 16.px,
                        ),
                      ),
                      Spacer(),
                      Text(
                        "30min",
                        style: TextStyle(
                          color: AppColors.grey_50,
                          fontWeight: FontWeight.w500,
                          fontSize: 13.px,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  CustomButton(
                    title: "Take a  Break Now",
                    onTap: () {
                      const breakHours = [
                        '05  Mins',
                        '10  Mins',
                        '15  Mins',
                        '20  Mins',
                        '25  Mins',
                        '30  Mins',
                        '35  Mins',
                        '40  Mins',
                        '45  Mins',
                        '50  Mins',
                        '55  Mins',
                        '60  Mins',
                      ];
                      ValueNotifier<String> selectedValue = ValueNotifier(
                        breakHours[1],
                      );
                      final wheelController = WheelPickerController(
                        itemCount: breakHours.length,
                        initialIndex: 1,
                      );
                      final textStyle = TextStyle(
                        fontSize: 16.px,
                        height: 1,
                        color: AppColors.grey_300,
                      );

                      showModalBottomSheet(
                        backgroundColor: AppColors.white,
                        context: context,
                        clipBehavior: Clip.hardEdge,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(10.px),
                          ),
                        ),
                        builder: (context) => Container(
                          padding: EdgeInsets.symmetric(
                            vertical: 2.h,
                            horizontal: 3.w,
                          ),
                          height: 45.h,
                          width: 100.w,
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  SizedBox(width: 17.0.w),
                                  Text(
                                    "What will be your duration?",
                                    style: TextStyle(
                                      fontSize: 19.px,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 10.0.w),
                                  InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                    },
                                    child: Container(
                                      padding: EdgeInsets.all(1.w),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.grey_50,
                                      ),
                                      child: Icon(
                                        Icons.close_rounded,
                                        color: AppColors.black,
                                        size: 20.px,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 5.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed: () => wheelController.shiftUp(),
                                    icon: Icon(
                                      Icons.arrow_circle_up_rounded,
                                      color: AppColors.grey_300,
                                      size: 44.px,
                                    ),
                                  ),
                                  SizedBox(width: 5.0.w),
                                  Container(
                                    width: 30.w,
                                    height: 18.h,

                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.grey_50,
                                          blurRadius: 10.0,
                                        ),
                                      ],
                                      borderRadius: BorderRadius.circular(
                                        10.px,
                                      ),
                                    ),
                                    child: ValueListenableBuilder(
                                      valueListenable: selectedValue,
                                      builder: (context, value, child) {
                                        return WheelPicker(
                                          looping: false,
                                          controller: wheelController,
                                          enableTap: true,
                                          builder: (context, index) =>
                                              Container(
                                                decoration: BoxDecoration(
                                                  color:
                                                      value == breakHours[index]
                                                      ? AppColors.green_500
                                                      : AppColors.white,
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    breakHours[index],
                                                    style:
                                                        value !=
                                                            breakHours[index]
                                                        ? textStyle
                                                        : textStyle.copyWith(
                                                            color:
                                                                AppColors.black,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                  ),
                                                ),
                                              ),
                                          onIndexChanged:
                                              (index, interactionType) =>
                                                  selectedValue.value =
                                                      breakHours[index],
                                          style: WheelPickerStyle(
                                            itemExtent: 5.h, // Text height
                                            squeeze: 0.8,
                                            diameterRatio: 5,
                                            surroundingOpacity: 1,
                                            magnification: 1,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  SizedBox(width: 5.0.w),
                                  IconButton(
                                    onPressed: () =>
                                        wheelController.shiftDown(),
                                    icon: Icon(
                                      Icons.arrow_circle_down_rounded,
                                      color: AppColors.grey_300,
                                      size: 44.px,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 5.h),
                              CustomButton(
                                onTap: () => showModalBottomSheet(
                                  backgroundColor: AppColors.white,
                                  context: context,
                                  clipBehavior: Clip.hardEdge,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(10.px),
                                    ),
                                  ),
                                  builder: (context) => Container(
                                    height: 40.h,
                                    width: 100.0.w,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 2.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          "Are you sure you want to\ntake a break?",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 19.px,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(height: 1.h),
                                        Text.rich(
                                          TextSpan(
                                            text: 'Know more on our ',
                                            style: TextStyle(
                                              fontSize: 12.px,
                                              color: AppColors.grey_300,
                                            ),
                                            children: [
                                              TextSpan(
                                                text: 'Fatigue Policy',
                                                style: TextStyle(
                                                  color: AppColors.purple_500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Divider(
                                          thickness: 2,
                                          color: AppColors.grey_50,
                                        ),
                                        SizedBox(height: 4.h),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 3.w,
                                          ),
                                          child: CustomButton(
                                            title: "Yes, take a break",
                                            inverted: true,

                                            onTap: () {
                                              int count = 0;
                                              Navigator.of(
                                                context,
                                              ).popUntil((_) => count++ >= 2);
                                            },
                                          ),
                                        ),
                                        SizedBox(height: 3.h),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 3.w,
                                          ),
                                          child: CustomButton(
                                            title: "No, don’t take a break",
                                            textStyle: TextStyle(
                                              fontSize: 22.px,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.grey_100,
                                            ),
                                            buttonDecoration: BoxDecoration(
                                              color: AppColors.white,
                                              border: Border.all(
                                                color: AppColors.grey_50,
                                                width: 1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(44.px),
                                            ),
                                            onTap: () {
                                              int count = 0;
                                              Navigator.of(
                                                context,
                                              ).popUntil((_) => count++ >= 2);
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                title: "Start Your Break Now",
                                inverted: true,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 1.h),
                  Text.rich(
                    TextSpan(
                      text: 'Click on the button to',
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                        color: AppColors.grey_300,
                      ),

                      children: <InlineSpan>[
                        TextSpan(
                          text: ' Start Break',
                          style: TextStyle(
                            fontSize: 12.px,
                            fontWeight: FontWeight.w500,
                            color: AppColors.grey_50,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.0.w),
              child: Text(
                "Quicoo Rest and Drive Policy",
                style: TextStyle(
                  fontSize: 16.px,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
            ),
            SizedBox(height: 1.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.0.w),
              child: Text.rich(
                TextSpan(
                  text:
                      'Quicoo prioritizes driver safety and compliance with the Australian National Fatigue Management Guidelines.\n',
                  style: TextStyle(fontSize: 13.px, color: AppColors.black),
                  children: [
                    TextSpan(
                      text: 'Short Breaks: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          'Take a 15-minute break after driving for up to 5.5 hours.\n',
                    ),
                    TextSpan(
                      text: 'Extended Rest Breaks: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          'Take a 30-minute rest after 8 hours of driving, divided into 15-minute blocks.\n',
                    ),
                    TextSpan(
                      text: 'Daily Driving Limit: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          'Limit driving to a maximum of 12 hours per day to avoid fatigue.\n',
                    ),
                    TextSpan(
                      text: 'Mandatory Rest Period: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          'Take a 8-hour continuous rest after completing 12 hours of driving in a day.\n',
                    ),
                    TextSpan(
                      text: 'Real-Time Tracking: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          'The Quicoo app tracks driving and rest hours, providing timely alerts for breaks.\n',
                    ),
                    TextSpan(
                      text: 'Compliance and Safety: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text:
                          'Follow these guidelines to prevent fatigue, ensure safety, and avoid penalties.',
                    ),
                  ],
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
