import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

class CustomButton extends StatelessWidget {
  final String title;
  final bool enabled;
  final VoidCallback? onTap;
  const CustomButton({
    super.key,
    required this.title,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(44.px),
      child: Container(
        height: 6.h,
        width: 100.w,
        decoration: BoxDecoration(
          color: enabled ? AppColors.green_500 : AppColors.grey_50,
          borderRadius: BorderRadius.circular(44.px),
        ),
        child: Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22.px,
              fontWeight: FontWeight.w500,
              color: enabled ? AppColors.grey_500 : AppColors.grey_200,
            ),
          ),
        ),
      ),
    );
  }
}
