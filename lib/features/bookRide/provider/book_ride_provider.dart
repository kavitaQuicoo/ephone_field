import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/bookRide/models/ride_status_modal.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_provider.dart';
import '../models/booking_respones_modal.dart';

class BookRideState {
  final bool isLoading;
  final String? error;
  final BookingResponseModel? data;
  final String? rideGuid;
  final String? otp;

  BookRideState({
    this.isLoading = false,
    this.error,
    this.data,
    this.rideGuid,
    this.otp,
  });

  BookRideState copyWith({
    bool? isLoading,
    String? error,
    BookingResponseModel? data,
    String? rideGuid,
    String? otp,
  }) {
    return BookRideState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      data: data ?? this.data,
      rideGuid: rideGuid ?? this.rideGuid,
      otp: otp ?? this.otp,
    );
  }
}

class BookRideNotifier extends StateNotifier<BookRideState> {
  final Ref ref;
  
  BookRideNotifier(this.ref) : super(BookRideState());

  Future<void> bookRide({
    required String estimateGuid,
    String? scheduledAt,
    String? scheduledTimezone,
    required String notes,
    required BuildContext context,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final param = {
        "estimateGuid": estimateGuid.toString().toLowerCase(),
        "scheduledAt": scheduledAt ?? "",
        "notes": "",
      };
      debugPrint("BookRide API Request param: ${jsonEncode(param)}");
      final authStorage = GetIt.I<IAuthLocalStorageService>();
      var accessToken = authStorage.getAccessToken();

      final dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $accessToken';
      final response = await dio.post(
        '${APIService.instance.baseUrl}/ride/estimate/book',
        data: param,
      );

      debugPrint(
        "BookRide API Response: code=${response.statusCode}, data=${response.data}",
      );

      if (response.statusCode == 200) {
        if (response.data['responseCode'] == 610) {
          state = BookRideState(
            isLoading: false,
            error: response.data['message'] ?? "No data found",
          );
          return;
        } else {
          final bookingResponse = bookingResponseModelFromJson(
            jsonEncode(response.data),
          );
          final rideGuid = response.data['data']['rideGuid']?.toString();
          final otp = response.data['data']['otp']?.toString();

          // Create initial ride status data for active ride tracking
          final initialRideData = RideStatusModel(
            responseCode: 200,
            message: "Ride booked successfully",
            data: RideData(
              rideGuid: rideGuid ?? '',
              status: 'Requested', // Initial status
              otp: otp ?? '',
              totalFare: 0.0, // Will be updated from polling
              currency: 'USD',
              coordinates: [], // Will be populated from selected locations
              driver: null, // Will be assigned later
              vehicle: null, // Will be assigned later
            ),
          );

          // Store initial ride data in ride status provider for active tracking
          ref.read(rideStatusProvider.notifier).state = initialRideData;
          
          debugPrint("Initial ride data stored with GUID: $rideGuid, Status: Requested");

          // Navigate to finding screen for active ride tracking (isHistory: false)
          context.push(
            AppRoutes.rideFindingScreen.withLeadingSlash(),
            extra: rideGuid, // Pass rideGuid directly
          );
          
          state = BookRideState(
            isLoading: false,
            data: bookingResponse,
            rideGuid: rideGuid,
            otp: otp,
          );
        }
      } else {
        state = BookRideState(
          isLoading: false,
          error: response.statusMessage ?? 'Unknown error',
        );
      }
    } catch (e) {
      debugPrint("BookRide API Exception: $e");
      state = BookRideState(isLoading: false, error: e.toString());
    }
  }

  // Future<void> bookRide({
  //     required String estimateGuid,
  //     String? scheduledAt,
  //     String? scheduledTimezone,
  //     required String notes,
  //     required BuildContext context,
  //   }) async {
  //     state = state.copyWith(isLoading: true, error: null);

  //     try {
  //       final param = {
  //         "estimateGuid": estimateGuid.toString().toLowerCase(),
  //         "scheduledAt": scheduledAt ?? "",
  //         "notes": "",
  //       };
  //       debugPrint("BookRide API Request param: ${jsonEncode(param)}");
  //       final authStorage = GetIt.I<IAuthLocalStorageService>();
  //       var accessToken = authStorage.getAccessToken();
  //       var d = {
  //         "responseCode": 200,
  //         "message":
  //             "Ride booked. Additional authentication required to confirm payment.",
  //         "data": {
  //           "rideGuid": "399b65f1ecfc537f9084e12cd0c9bc24",
  //           "otp": 5170,
  //           "paymentIntentId": "pi_3S8J30IQBHnerF9y0drZB6CE",
  //           "paymentIntentStatus": "requires_action",
  //           "paymentClientSecret":
  //               "pi_3S8J30IQBHnerF9y0drZB6CE_secret_rIvNpLwFxLNO8cVfP2q5n0Wur",
  //         },
  //       };
  //       var d2 = jsonDecode(jsonEncode(d));

  //       // final dio = Dio();
  //       // dio.options.headers['Authorization'] = 'Bearer $accessToken';
  //       // final response = await dio.post(
  //       //   '${APIService.instance.baseUrl}/ride/estimate/book',
  //       //   data: param,
  //       // );

  //       debugPrint("BookRide API Response: code=, data=$d2");
  //       final bookingResponse = bookingResponseModelFromJson(jsonEncode(d));
  //       print("=====bookingResponse: $bookingResponse");
  //       context.push(
  //         AppRoutes.rideFindingScreen.withLeadingSlash(),
  //         extra: bookingResponse,
  //       );

  //       state = BookRideState(isLoading: false, data: bookingResponse);
  //       // if (response.statusCode == 200) {
  //       //   final bookingResponse = bookingResponseModelFromJson(
  //       //     jsonEncode(response.data),
  //       //   );
  //       //   print("=====bookingResponse: $bookingResponse");
  //       //   context.push(
  //       //     AppRoutes.rideFindingScreen.withLeadingSlash(),
  //       //     extra:response.data['data'],
  //       //   );

  //       //   state = BookRideState(isLoading: false, data: bookingResponse);
  //       // } else {
  //       //   state = BookRideState(
  //       //     isLoading: false,
  //       //     error: response.statusMessage ?? 'Unknown error',
  //       //   );
  //       // }
  //     } catch (e) {
  //       debugPrint("BookRide API Exception: $e");
  //       state = BookRideState(isLoading: false, error: e.toString());
  //     }
}

final bookRideProvider = StateNotifierProvider<BookRideNotifier, BookRideState>(
  (ref) {
    return BookRideNotifier(ref);
  },
);
