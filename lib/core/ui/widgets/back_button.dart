import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

class CustomBackButton extends StatelessWidget {
  final Color? fontColor;
  const CustomBackButton({super.key, this.fontColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 3.w),
        InkWell(
          onTap: () {
            if (Navigator.of(context).canPop()) {
              context.pop();
            } else {
              SystemNavigator.pop();
            }
          },
          child: Row(
            children: [
              Icon(
                Icons.arrow_back_ios_rounded,
                size: 18.px,
                color: fontColor ?? AppColors.grey_200,
              ),
              Text(
                "Back",
                style: TextStyle(
                  fontSize: 13.px,
                  color: fontColor ?? AppColors.grey_200,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
