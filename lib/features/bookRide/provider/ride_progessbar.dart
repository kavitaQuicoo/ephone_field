import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final rideProgressProvider =
    StateProvider<double>((ref) => 0.0); // progress value 0.0 - 1.0

class RideProgressController {
  Timer? _timer;

  void startProgress(WidgetRef ref, int etaMinutes) {
    int totalSeconds = etaMinutes * 60;
    int elapsed = 0;

    _timer?.cancel(); // restart safe
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      elapsed++;
      double progress = (elapsed / totalSeconds).clamp(0.0, 1.0);
      ref.read(rideProgressProvider.notifier).state = progress;

      if (elapsed >= totalSeconds) {
        timer.cancel();
      }
    });
  }

  void stop() {
    _timer?.cancel();
  }
}
