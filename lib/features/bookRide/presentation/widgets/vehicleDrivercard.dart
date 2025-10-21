import 'dart:math';

import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/driver_info_card.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/vehicle_card.dart';

class VehicleAndDriverCard extends StatelessWidget {
  final VehicleCard vehicleCard;
  final DriverInfoCard driverInfoCard;
  final String vehicleImage; // ✅ added car image path

  const VehicleAndDriverCard({
    super.key,
    required this.vehicleCard,
    required this.driverInfoCard,
    required this.vehicleImage,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none, // allow image overflow
      children: [
        // Main container (card)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          margin: const EdgeInsets.only(top: 20), // space for floating car
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFF999999), width: 1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              vehicleCard,
              const SizedBox(height: 2),
              const Divider(color: Color(0xFFE9E9E9), thickness: 2),
              driverInfoCard,
            ],
          ),
        ),

        // Floating car image with 45° rotation
        Positioned(
          top: -5,
          right: 20,
          child: Image.asset(
            vehicleImage,
            height: 180,
            width: 150,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }
}
