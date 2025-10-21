import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';

class RideDetailsCard extends StatelessWidget {
  final String fare;
  final String profileType;
  final String paymentMethod;
  final Widget locationStepper; // pass any custom LocationStepper widget

  const RideDetailsCard({
    super.key,
    required this.fare,
    required this.profileType,
    required this.paymentMethod,
    required this.locationStepper,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xff9999999)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fare
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Fare',
                style: TextStyle(
                  fontFamily: 'Font/Family/Title',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  height: 1.4,
                  color: Colors.black,
                ),
              ),
              Text(
                fare,
                style: const TextStyle(
                  fontFamily: 'Font/Family/Title',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  height: 1.4,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          const Divider(thickness: 2, color: Color(0xFFE9E9E9)),
          

          // Location stepper
          locationStepper,

          const Divider(thickness: 2, color: Color(0xFFE9E9E9)),

          // Payment and profile options
          Row(
            children: [
              Expanded(
                child: OptionButton2(
                  icon: AppSvgs.forMe,
                  label: profileType,
                  onPressed: (){},
                  showDividerRight: false,
                ),
              ),
              // Center divider
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                height: 40,
                width: 2,
                color: Colors.grey.shade300,
              ),
              Expanded(
                child: OptionButton2(
                  icon:  AppSvgs.visa,
                  label: paymentMethod,
                  onPressed: (){},
                  showDividerRight: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
