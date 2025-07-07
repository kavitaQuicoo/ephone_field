import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 3.w),
        InkWell(
          onTap: () {
            context.pop();
          },
          child: Row(
            children: [
              Icon(
                Icons.arrow_back_ios_rounded,
                size: 18.px,
                color: AppColors.grey_200,
              ),
              Text(
                "Back",
                style: TextStyle(fontSize: 13.px, color: AppColors.grey_200),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
