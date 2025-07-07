import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

class CustomBottomNavBar extends StatefulWidget {
  const CustomBottomNavBar({super.key});

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100.w,
      height: 9.h,
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppColors.grey_600,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.px),
          topRight: Radius.circular(20.px),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(
                Icons.home_outlined,
                color: AppColors.green_500,
                size: 30.px,
              ),
              Text(
                "Home",
                style: TextStyle(color: AppColors.green_500, fontSize: 12.px),
              ),
            ],
          ),
          Column(
            children: [
              Icon(
                Icons.pie_chart_outline_outlined,
                color: AppColors.grey_200,
                size: 30.px,
              ),
              Text(
                "Activity",
                style: TextStyle(color: AppColors.grey_200, fontSize: 12.px),
              ),
            ],
          ),

          Column(
            children: [
              Icon(
                Icons.wallet_outlined,
                color: AppColors.grey_200,
                size: 30.px,
              ),
              Text(
                "Wallet",
                style: TextStyle(color: AppColors.grey_200, fontSize: 12.px),
              ),
            ],
          ),
          Column(
            children: [
              Icon(
                Icons.person_outline_outlined,
                color: AppColors.grey_200,
                size: 30.px,
              ),
              Text(
                "Profile",
                style: TextStyle(color: AppColors.grey_200, fontSize: 12.px),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
