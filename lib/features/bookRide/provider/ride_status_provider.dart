import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ride_status_modal.dart';

// Keep only the provider definition, remove all duplicated functions
final latesPic = StateProvider<String?>((ref) => null);

final rideStatusProvider = StateProvider<RideStatusModel?>((ref) => null);





