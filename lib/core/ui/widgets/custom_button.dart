import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

class CustomButton extends StatelessWidget {
  final String title;
  final bool enabled;
  final bool inverted;
  final TextStyle? textStyle;
  final BoxDecoration? buttonDecoration;
  final double? borderRadius;
  final VoidCallback? onTap;
  const CustomButton({
    super.key,
    required this.title,
    this.inverted = false,
    this.buttonDecoration,
    this.textStyle,
    this.onTap,
    this.borderRadius,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final appBarColor = inverted ? AppColors.grey_500 : AppColors.green_500;
    final appTextColor = inverted ? AppColors.green_500 : AppColors.grey_500;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(44.px),
      child: Container(
        height: 6.h,
        width: 100.w,
        decoration:
            buttonDecoration ??
            BoxDecoration(
              color: enabled ? appBarColor : AppColors.grey_50,
              borderRadius: BorderRadius.circular(borderRadius?.px ?? 44.px),
            ),
        child: Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style:
                textStyle ??
                TextStyle(
                  fontSize: 22.px,
                  fontWeight: FontWeight.w500,
                  color: enabled ? appTextColor : AppColors.grey_200,
                ),
          ),
        ),
      ),
    );
  }
}
