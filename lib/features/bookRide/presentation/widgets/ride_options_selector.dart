import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/services/ride_options_service.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_options_row.dart';

class RideOptionsSelector extends ConsumerWidget {
  final bool showRideTime;
  final bool showRiderType;

  const RideOptionsSelector({
    super.key,
    this.showRideTime = true,
    this.showRiderType = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RideOptionsRow(
      onRideTimePressed: showRideTime ? () => RideOptionsService.showTimeOptions(context, ref) : null,
      onRiderTypePressed: showRiderType ? () => RideOptionsService.showRiderOptions(context, ref) : null,
    );
  }
}