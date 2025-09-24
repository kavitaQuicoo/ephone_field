import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';

class RideVehicleDetails extends StatelessWidget {
  final String vehicleType;
  final String distance;
  final String price;
  final String imageAsset;
  final VoidCallback? onManagePressed;

  const RideVehicleDetails({
    super.key,
    required this.vehicleType,
    required this.distance,
    required this.price,
    required this.imageAsset,
    this.onManagePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(imageAsset, height: 50, width: 60),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(vehicleType, style: AppStyles.bodyText1),
              Text(distance, style: AppStyles.bodyText2),
            ],
          ),
        ),
        Text(price, style: AppStyles.heading2),
     
      ],
    );
  }
}
