// import 'dart:async';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../models/ride_status_modal.dart';
// import '../provider/ride_status_provider.dart';

// final driverDetailProvider = StateProvider<Driver?>((ref) => null);

// final rideStatusPollingProvider = Provider<Function>((ref) {
//   Timer? _timer;
//   String? _rideGuid;

//   // Static ride status JSON
//   final Map<String, dynamic> staticRideStatus = {
//     "responseCode": 0,
//     "message": "Success",
//     "data": {
//       "status": "Ongoing", // Change status for testing
//       "driver": {
//         "userGuid": "TEST_DRIVER_123",
//         "firstName": "John",
//         "lastName": "Doe",
//         "countryCode": "US",
//         "phoneNumber": "+1234567890",
//         "rating": "4.8",
//         "profilePic": "https://via.placeholder.com/150",
//       },
//       "vehicle": {
//         "vehicleModel": "Toyota Prius",
//         "vehicleYear": "2020",
//         "vehicleRegNumber": "ABC-1234",
//         "vehicleColor": "Red",
//         "makeName": "Toyota",
//       },
//     },
//   };

//   Future<void> startPolling(String rideGuid) async {
//     // Only start new polling if we're not already polling this ride
//     if (_rideGuid == rideGuid && _timer != null && _timer!.isActive) {
//       return;
//     }

//     _rideGuid = rideGuid;
//     _timer?.cancel();

//     _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
//       try {
//         // Instead of API call, just use static data
//         final rideStatusModel = RideStatusModel.fromJson(staticRideStatus);
//         ref.read(rideStatusProvider.notifier).state = rideStatusModel;

//         if (rideStatusModel.data!.driver != null) {
//           ref.read(driverDetailProvider.notifier).state =
//               rideStatusModel.data!.driver;
//         }
//       } catch (e) {
//         // Optionally handle error
//       }
//     });
//   }

//   void stopPolling() {
//     _timer?.cancel();
//     _timer = null;
//   }

//   ref.onDispose(() {
//     _timer?.cancel();
//     _timer = null;
//   });

//   return ({required String rideGuid, required bool start}) {
//     if (start) {
//       startPolling(rideGuid);
//     } else {
//       stopPolling();
//     }
//   };
// });
import 'dart:async';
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

  Future<void> startPolling(String rideGuid) async {
    // Only start new polling if we're not already polling this ride
    if (_rideGuid == rideGuid && _timer != null && _timer!.isActive) {
      return;
    }

    _rideGuid = rideGuid;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        final authStorage = GetIt.I<IAuthLocalStorageService>();
        var token = authStorage.getAccessToken();
        final dio = Dio();
        dio.options.headers['Authorization'] = 'Bearer $token';
        final response = await dio.get(
          '${APIService.instance.baseUrl}/ride/status/$rideGuid',
        );

        if (response.data != null) {
          final rideStatusModel = RideStatusModel.fromJson(response.data);
          ref.read(rideStatusProvider.notifier).state = rideStatusModel;
          if (rideStatusModel.data!.driver != null) {
            ref.read(driverDetailProvider.notifier).state =
                rideStatusModel.data!.driver;
          }
        }
      } catch (e) {
        // Optionally handle error
      }
    });
  }

  // Stops polling
  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  ref.onDispose(() {
    _timer?.cancel();
    _timer = null;
  });

  return ({required String rideGuid, required bool start}) {
    if (start) {
      startPolling(rideGuid);
    } else {
      stopPolling();
    }
  };
});
