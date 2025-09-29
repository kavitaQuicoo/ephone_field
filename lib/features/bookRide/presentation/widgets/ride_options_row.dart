import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/toggle_actionbtn.dart';

class RideOptionsRow extends ConsumerWidget {
  final VoidCallback? onRideTimePressed;
  final VoidCallback? onRiderTypePressed;
  final bool showFirst;
  final bool showSecond;

  const RideOptionsRow({
    super.key,
    this.onRideTimePressed,
    this.onRiderTypePressed,
    this.showFirst = true,
    this.showSecond = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rideOptions = ref.watch(rideOptionsProvider);
    
    return Row(
      children: [
        if (showFirst)
          OptionButton(
            icon: AppSvgs.rideNow,
            label: rideOptions.selectedRideTime,
            isSelected: true,
            arrowDirection: OptionArrowDirection.down,
            onPressed: onRideTimePressed ?? () {},
          ),
        if (showFirst && showSecond)
         
        if (showSecond)
          OptionButton(
           icon: AppSvgs.forMe,
            label: rideOptions.selectedRiderType,
            arrowDirection: OptionArrowDirection.down,
            // onPressed: onRiderTypePressed ?? () {},
              onPressed:(){},
          ),
      ],
    );
  }
}