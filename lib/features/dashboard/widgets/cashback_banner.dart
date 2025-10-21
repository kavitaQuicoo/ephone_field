import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:quicoo_driver_app/core/constants/app_images.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';

class CashbackBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailingIcon;

  const CashbackBanner({
    Key? key,
    this.title = "Get 5% Cashback*",
    this.subtitle = "on Comfort Rides",
    this.trailingIcon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SizedBox(width: 30,),
        Padding(
          padding: const EdgeInsets.only(bottom: 20.0),
          child: SizedBox(
            width: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppStyles.cashbackTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppStyles.cashbackTitle,
                ),
              ],
            ),
          ),
        ),
       Expanded(child: Padding(
          padding: const EdgeInsets.only(top: 40.0),
         child: Image.asset(AppImages.bannerPng,height: 89.23,color: Colors.black,),
       ))
      ],
    );
  }
}

