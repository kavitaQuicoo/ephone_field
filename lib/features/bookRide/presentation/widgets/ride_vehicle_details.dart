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
          child: Text(
            vehicleType,
            style: const TextStyle(
              fontFamily: 'SF UI Display',
              fontWeight: FontWeight.w600, // SemiBold = 600
              fontStyle: FontStyle.normal, // Semibold ke liye normal rakhenge
              fontSize: 14,
              height: 1.0, // line-height: 100%
              letterSpacing: 0.0,
              color: Color(0xFF212121),
            ),
          ),
        ),
        Text(
          price,
          style: const TextStyle(
            fontFamily: 'SF UI Display',
            fontWeight: FontWeight.w700, // Bold (700)
            fontStyle: FontStyle.normal, // Bold ke liye normal rakhna hota hai
            fontSize: 18,
            height: 1.0, // 100% line-height
            letterSpacing: 0.0,
            color: Color(0xFF212121),
          ),
        ),
      ],
    );
  }
}
