import 'package:flutter/material.dart';

class VehicleCard extends StatelessWidget {
  final String vehicleModel;
    final String vehicleType;

  final String vehicleRegNumber;
  final String makeName;
  final String vehicleColor;
  final String vehicleTypeImage;

  const VehicleCard({
    super.key,
    required this.vehicleType,
    required this.vehicleModel,
    required this.vehicleRegNumber,
    required this.makeName,
    required this.vehicleColor,
    required this.vehicleTypeImage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
                              const SizedBox(height: 10),

        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(width: 1, color: const Color(0XFF000000)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                vehicleType,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ),
            const Spacer(),
            // Image.asset(
            //   vehicleTypeImage,
            //   height: 89,
            //   width: 133,
            //   fit: BoxFit.cover,
            // ),
          ],
        ),
                      const SizedBox(height: 20),

        Text(
          vehicleRegNumber??"kkk",
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$makeName • $vehicleModel • $vehicleColor',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
