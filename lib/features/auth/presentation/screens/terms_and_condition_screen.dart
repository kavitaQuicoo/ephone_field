import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:sizer/sizer.dart';

class TermsAndConditionScreen extends StatefulWidget {
  final String onBackPath;
  const TermsAndConditionScreen({super.key, required this.onBackPath});

  @override
  State<TermsAndConditionScreen> createState() =>
      _TermsAndConditionScreenState();
}

class _TermsAndConditionScreenState extends State<TermsAndConditionScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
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
                    onBack: () => context.goNamed(widget.onBackPath),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    "Terms and Conditions",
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
          child: Container(
            height: 80.h,
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: Column(
              children: [
                TabBar(
                  labelStyle: TextStyle(
                    color: AppColors.grey_500,
                    fontSize: 16.px,
                    fontWeight: FontWeight.w500,
                  ),
                  overlayColor: WidgetStatePropertyAll(AppColors.green_500),
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicatorColor: AppColors.green_500,
                  dividerColor: Colors.transparent,
                  tabs: [
                    Tab(text: "Rides"),
                    Tab(text: "Courier"),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
