import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

class CustomBackButton extends StatelessWidget {
  final VoidCallback onBack;
  const CustomBackButton({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 3.w),
        InkWell(
          onTap: () {
            onBack();
          },
          child: Container(
            decoration: BoxDecoration(color: AppColors.white),
            child: Container(
              width: 45.px,
              height: 45.px,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white,
                border: Border.all(color: AppColors.grey_100),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                size: 30.px,
                color: AppColors.grey_400,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
