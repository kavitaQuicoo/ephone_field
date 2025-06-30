import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/features/onboarding/data/mock_data.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class DocumentListItemWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final TextStyle? titleStyle;
  final DocumentStatus documentStatus;
  final TextStyle? subtitleStyle;
  final void Function() onTap;
  const DocumentListItemWidget({
    super.key,
    required this.title,
    required this.documentStatus,
    required this.onTap,
    this.subtitle,
    this.titleStyle,

    this.subtitleStyle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        onTap();
      },
      subtitle: (subtitle != null)
          ? Text(
              subtitle ?? "",
              style:
                  subtitleStyle ??
                  TextStyle(
                    color: documentStatus == DocumentStatus.inReview
                        ? AppColors.green_600
                        : AppColors.grey_300,
                    fontSize: 12.px,
                    fontWeight: FontWeight.w400,
                  ),
            )
          : null,
      title: Text(
        title,

        style:
            titleStyle ??
            TextStyle(
              color: AppColors.grey_500,
              fontSize: 16.px,
              fontWeight: FontWeight.w700,
            ),
      ),
      leading: Stack(
        alignment: Alignment.center,
        children: [Assets.svg.bg.svg(), Assets.svg.document1.svg()],
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: AppColors.grey_200,
        size: 4.h,
      ),
    );
  }
}
