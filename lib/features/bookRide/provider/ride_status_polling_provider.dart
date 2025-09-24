import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import '../models/ride_status_modal.dart';
import '../provider/ride_status_provider.dart';

final rideStatusPollingProvider = Provider<Function>((ref) {
  Timer? _timer;
  String? _rideGuid;

  Future<void> startPolling(String rideGuid) async {
    _rideGuid = rideGuid;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        final authStorage = GetIt.I<IAuthLocalStorageService>();
        var token = authStorage.getAccessToken();
        final dio = Dio();
        dio.options.headers['Authorization'] =
            'Bearer $token'; // Replace with your token
        final response = await dio.get(
          '${APIService.instance.baseUrl}/ride/status/$rideGuid',
        );
      
        if (response.data != null) {

          final rideStatusModel = RideStatusModel.fromJson(response.data);

      

          ref.read(rideStatusProvider.notifier).state = rideStatusModel;
        }
      } catch (e) {
        // Optionally handle error
      }
    });
  }

  // Stops polling
  void stopPolling() {
    _timer?.cancel();
  }

  ref.onDispose(() {
    _timer?.cancel();
  });

  return ({required String rideGuid, required bool start}) {
    if (start) {
      startPolling(rideGuid);
    } else {
      stopPolling();
    }
  };
});
  //   });
  // }


 