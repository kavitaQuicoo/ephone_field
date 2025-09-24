import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/services/ride_options_bottom_sheet.dart';

class RideOptionsService {
  static void showTimeOptions(BuildContext context, WidgetRef ref) {
    RideOptionsBottomSheet.showRideTimeOptions(context, ref);
  }

  static void showRiderOptions(BuildContext context, WidgetRef ref) {
    RideOptionsBottomSheet.showRiderOptions(context, ref);
  }
}