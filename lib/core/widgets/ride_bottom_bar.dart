import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';

class RideBottomBar extends StatelessWidget {
  final String profileType;
  final String rideTime;
  final VoidCallback onProfileTap;
  final VoidCallback onRideTimeTap;
  final VoidCallback onConfirmTap;
  final String confirmButtonText;

  const RideBottomBar({
    super.key,
    required this.profileType,
    required this.rideTime,
    required this.onProfileTap,
    required this.onRideTimeTap,
    required this.onConfirmTap,
    this.confirmButtonText = "Confirm & Book",
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [AppStyles.defaultShadow],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 1, color: Colors.grey.shade300),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: OptionButton(
                    icon: AppSvgs.forMe,
                    label: profileType,
                    arrowDirection: OptionArrowDirection.down,
                    onPressed: onProfileTap,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: OptionButton(
                    icon: AppSvgs.rideNow,
                    label: rideTime,
                    arrowDirection: OptionArrowDirection.down,
                    onPressed: onRideTimeTap,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton(
              onPressed: onConfirmTap,
              style: AppStyles.primaryButton,
              child: Text(confirmButtonText, style: AppStyles.buttonText),
            ),
          ),
        ],
      ),
    );
  }
}
