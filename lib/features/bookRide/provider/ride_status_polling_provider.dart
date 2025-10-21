
// });
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import '../models/ride_status_modal.dart';
import '../provider/ride_status_provider.dart';

final driverDetailProvider = StateProvider<Driver?>((ref) => null);

final rideStatusPollingProvider = Provider<Function>((ref) {
  Timer? _timer;
  String? _rideGuid;
  bool _isHistoryMode = false;

  /// Base polling logic (shared between active & history)
  Future<void> _startPolling({
    String? rideGuid,
    required bool isHistory,
  }) async {
    print(  'Request to start polling: rideGuid=$rideGuid, isHistory=$isHistory');
    // Prevent restarting same polling session
    if (_rideGuid == rideGuid &&
        _timer != null &&
        _timer!.isActive &&
        _isHistoryMode == isHistory) {
      debugPrint('Already polling for same ride / mode, skipping...');
      return;
    }

    // Validate rideGuid for active rides
    if (!isHistory && (rideGuid == null || rideGuid.isEmpty)) {
      debugPrint('Cannot start active ride polling without a valid GUID');
      return;
    }

    _rideGuid = rideGuid;
    _isHistoryMode = isHistory;
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        final authStorage = GetIt.I<IAuthLocalStorageService>();
        final token = authStorage.getAccessToken();
        final dio = Dio()..options.headers['Authorization'] = 'Bearer $token';

        late Response response;

        if (isHistory) {
          print("==rideGuid==${rideGuid}");
          // 🔁 HISTORY MODE: Get last/completed rides
          debugPrint('Polling (history mode)');
          response = await dio.get('${APIService.instance.baseUrl}/ride/status/');
        } else {
          // 🚗 ACTIVE RIDE MODE: Poll by GUID
          debugPrint('Polling active ride with GUID: $rideGuid');
          response = await dio.get('${APIService.instance.baseUrl}/ride/status/$rideGuid');
        }

        if (response.data != null && response.statusCode == 200) {
          try {
            final rideStatusModel = RideStatusModel.fromJson(response.data);

            if (rideStatusModel.data != null) {
              // ✅ Update ride status provider
              ref.read(rideStatusProvider.notifier).state = rideStatusModel;
              debugPrint('Ride status updated: ${rideStatusModel.data?.status}');

              // ✅ Update driver details if present
              if (rideStatusModel.data!.driver != null) {
                ref.read(driverDetailProvider.notifier).state =
                    rideStatusModel.data!.driver;
              }
            }
          } catch (parseError) {
            debugPrint('Error parsing ride status data: $parseError');
          }
        }
      } catch (e) {
        debugPrint('Error fetching ride status: $e');
      }
    });
  }

  /// 🚗 Start polling for active ride
  Future<void> startPollingForActiveRide(String rideGuid) async {
    await _startPolling(rideGuid: rideGuid, isHistory: false);
  }

  /// 📜 Start polling for ride history (no ride GUID required)
  Future<void> startPollingForHistory() async {
    await _startPolling(rideGuid: null, isHistory: true);
  }

  /// 🛑 Stop polling
  void stopPolling() {
    _timer?.cancel();
    _timer = null;
    debugPrint('Polling stopped.');
  }

  /// Cleanup when provider disposed
  ref.onDispose(() {
    _timer?.cancel();
    _timer = null;
  });

  /// Unified entry point
  return ({
    String? rideGuid,
    required bool start,
    bool isHistory = false,
  }) {
    if (start) {
      if (isHistory) {
        startPollingForHistory();
      } else if (rideGuid != null) {
        startPollingForActiveRide(rideGuid);
      }
    } else {
      stopPolling();
    }
  };
});

