import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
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
  final FontWeight fontWeight;
  const CustomButton({
    super.key,
    required this.title,
    this.inverted = false,
    this.buttonDecoration,
    this.textStyle,
    this.onTap,
    this.borderRadius,
    this.enabled = true,
    this.fontWeight = FontWeight.w500,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // height: 6.h,
      width: 100.w,

      child: Center(
        child: ElevatedButton(
          style: AppStyles.primaryButton,
          onPressed: enabled ? onTap : null,
          child: Text(title),
        ),
      ),
    );
  }
}
