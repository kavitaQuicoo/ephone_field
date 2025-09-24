import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

class ContributionExpandableItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final Image image;
  //final String tag;
  final Widget? info;
  final bool isSelected;
  const ContributionExpandableItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
    this.info,
    // required this.tag,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100.w,
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? AppColors.purple_500 : AppColors.grey_50,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(10.px),
        color: AppColors.white,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,

        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Container(
              //   width: 70.px,
              //   height: 15.px,
              //   decoration: BoxDecoration(
              //     color: AppColors.purple_50,
              //     borderRadius: BorderRadius.circular(30.px),
              //   ),
              //   child: Center(
              //     child: Text(
              //       tag,
              //       style: TextStyle(
              //         color: AppColors.purple_500,
              //         fontSize: 10.px,
              //         fontWeight: FontWeight.w700,
              //       ),
              //     ),
              //   ),
              // ),
              SizedBox(height: 1.h),
              Text(
                title,
                style: TextStyle(
                  color: AppColors.grey_500,
                  fontSize: 14.px,
                  fontWeight: FontWeight.w500,
                ),
              ),

              Text(
                subtitle,
                style: TextStyle(
                  color: AppColors.orange_500,
                  fontSize: 12.px,
                  fontWeight: FontWeight.w500,
                ),
              ),

              if (info != null) ...[SizedBox(height: 1.h), info!],
            ],
          ),
          Spacer(),
          image,
        ],
      ),
    );
  }
}
