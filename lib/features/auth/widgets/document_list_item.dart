import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/features/onboarding/data/mock_data.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class DocumentListItemWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final TextStyle? titleStyle;
  DocumentStatus? documentStatus;
  final TextStyle? subtitleStyle;

  ///final bool isUploaded;
  final void Function() onTap;
  DocumentListItemWidget({
    super.key,
    required this.title,
    this.documentStatus,
    required this.onTap,
    this.subtitle,
    this.titleStyle,
    //this.isUploaded = false,
    this.subtitleStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: documentStatus != null
          ? BoxDecoration(
              color: documentStatus == DocumentStatus.rejected
                  ? AppColors.orange_500.withAlpha(20)
                  : AppColors.green_500.withAlpha(20),
              border: Border.all(
                color: documentStatus == DocumentStatus.rejected
                    ? AppColors.orange_500
                    : AppColors.green_500,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(8),
            )
          : null,
      child: ListTile(
        onTap: () {
          onTap();
        },
        subtitle: (subtitle != null)
            ? Text(
                subtitle ?? "",
                style:
                    subtitleStyle ??
                    TextStyle(
                      color: AppColors.grey_300,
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
        leading: documentStatus != null
            ? Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: documentStatus == DocumentStatus.rejected
                      ? AppColors.orange_500
                      : AppColors.green_500,
                  border: Border.all(color: Color(0xFF4D4D4D)),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.check, size: 20, color: Colors.black),
              )
            : Stack(
                alignment: Alignment.center,
                children: [Assets.svg.bg.svg(), Assets.svg.document1.svg()],
              ),
        trailing: documentStatus != null
            ? SizedBox()
            : Icon(
                Icons.chevron_right_rounded,
                color: AppColors.grey_200,
                size: 4.h,
              ),
      ),
    );
  }
}
