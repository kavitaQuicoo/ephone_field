// ==================== STATE MODEL ====================
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle_request.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle_request.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';

// ==================== STATE MODEL ====================
class UpdateEstimateState {
  final bool isLoading;
  final String? error;

  // Main estimate fields
  final String? estimateGuid;
  final String? vehicleType;
  final String? distance;
  final String? estimatedDuration;

  // Fare breakdown
  final BaseCharges? baseCharges;
  final List<DistanceRateSlab>? distanceRateSlabs;
  final UsageCharges? usageCharges;
  final FareRules? fareRules;
  final PlatformFees? platformFees;
  final Surge? surge;
  final Taxes? taxes;
  final Commission? commission;
  final Summary? summary;

  UpdateEstimateState({
    this.isLoading = false,
    this.error,
    this.estimateGuid,
    this.vehicleType,
    this.distance,
    this.estimatedDuration,
    this.baseCharges,
    this.distanceRateSlabs,
    this.usageCharges,
    this.fareRules,
    this.platformFees,
    this.surge,
    this.taxes,
    this.commission,
    this.summary,
  });

  factory UpdateEstimateState.fromJson(Map<String, dynamic> json) {
    final fareBreakdown = json['fareBreakdown'] as Map<String, dynamic>?;
    return UpdateEstimateState(
      estimateGuid: json['estimateGuid'],
      vehicleType: json['vehicleType'],
      distance: json['distance'],
      estimatedDuration: json['estimatedDuration'],
      baseCharges: fareBreakdown?['baseCharges'] != null
          ? BaseCharges.fromJson(fareBreakdown!['baseCharges'])
          : null,
      distanceRateSlabs: (fareBreakdown?['distanceRateSlabs'] as List<dynamic>?)
          ?.map((e) => DistanceRateSlab.fromJson(e))
          .toList(),
      usageCharges: fareBreakdown?['usageCharges'] != null
          ? UsageCharges.fromJson(fareBreakdown!['usageCharges'])
          : null,
      fareRules: fareBreakdown?['fareRules'] != null
          ? FareRules.fromJson(fareBreakdown!['fareRules'])
          : null,
      platformFees: fareBreakdown?['platformFees'] != null
          ? PlatformFees.fromJson(fareBreakdown!['platformFees'])
          : null,
      surge: fareBreakdown?['surge'] != null
          ? Surge.fromJson(fareBreakdown!['surge'])
          : null,
      taxes: fareBreakdown?['taxes'] != null
          ? Taxes.fromJson(fareBreakdown!['taxes'])
          : null,
      commission: fareBreakdown?['commission'] != null
          ? Commission.fromJson(fareBreakdown!['commission'])
          : null,
      summary: fareBreakdown?['summary'] != null
          ? Summary.fromJson(fareBreakdown!['summary'])
          : null,
    );
  }
}

// ==================== FARE BREAKDOWN CLASSES ====================
class BaseCharges {
  final double? baseFare;
  final double? minFare;
  BaseCharges({this.baseFare, this.minFare});
  factory BaseCharges.fromJson(Map<String, dynamic> json) => BaseCharges(
        baseFare: json['baseFare']?.toDouble(),
        minFare: json['minFare']?.toDouble(),
      );
}

class DistanceRateSlab {
  final String range;
  final double rate;
  DistanceRateSlab({required this.range, required this.rate});
  factory DistanceRateSlab.fromJson(Map<String, dynamic> json) => DistanceRateSlab(
        range: json['range'],
        rate: json['rate']?.toDouble(),
      );
}

class UsageCharges {
  final double? distanceFare;
  final double? timeFare;
  final double? waitingFee;
  final double? fuelSurcharge;
  final double? tollCharges;

  UsageCharges({
    this.distanceFare,
    this.timeFare,
    this.waitingFee,
    this.fuelSurcharge,
    this.tollCharges,
  });

  factory UsageCharges.fromJson(Map<String, dynamic> json) => UsageCharges(
        distanceFare: json['distanceFare']?.toDouble(),
        timeFare: json['timeFare']?.toDouble(),
        waitingFee: json['waitingFee']?.toDouble(),
        fuelSurcharge: json['fuelSurcharge']?.toDouble(),
        tollCharges: json['tollCharges']?.toDouble(),
      );
}

class FareRules {
  final double? timeRatePerMin;
  final double? fuelRatePerKm;
  final double? waitingRatePerMin;
  final int? waitingFreeMins;
  final double? maxWaitingFee;

  FareRules({
    this.timeRatePerMin,
    this.fuelRatePerKm,
    this.waitingRatePerMin,
    this.waitingFreeMins,
    this.maxWaitingFee,
  });

  factory FareRules.fromJson(Map<String, dynamic> json) => FareRules(
        timeRatePerMin: json['timeRatePerMin']?.toDouble(),
        fuelRatePerKm: json['fuelRatePerKm']?.toDouble(),
        waitingRatePerMin: json['waitingRatePerMin']?.toDouble(),
        waitingFreeMins: json['waitingFreeMins'],
        maxWaitingFee: json['maxWaitingFee']?.toDouble(),
      );
}

class PlatformFees {
  final double? bookingFee;
  final double? handlingFee;
  final double? serviceFee;

  PlatformFees({this.bookingFee, this.handlingFee, this.serviceFee});

  factory PlatformFees.fromJson(Map<String, dynamic> json) => PlatformFees(
        bookingFee: json['bookingFee']?.toDouble(),
        handlingFee: json['handlingFee']?.toDouble(),
        serviceFee: json['serviceFee']?.toDouble(),
      );
}

class Surge {
  final double? surgeMultiplier;
  final double? surgeCharge;

  Surge({this.surgeMultiplier, this.surgeCharge});

  factory Surge.fromJson(Map<String, dynamic> json) => Surge(
        surgeMultiplier: json['surgeMultiplier']?.toDouble(),
        surgeCharge: json['surgeCharge']?.toDouble(),
      );
}

class Taxes {
  final double? govtLevy;
  final Levy? levy;
  final double? gstRate;
  final double? gstBase;
  final double? gstAmount;
  final double? preGstComponents;

  Taxes({this.govtLevy, this.levy, this.gstRate, this.gstBase, this.gstAmount, this.preGstComponents});

  factory Taxes.fromJson(Map<String, dynamic> json) => Taxes(
        govtLevy: json['govtLevy']?.toDouble(),
        levy: json['levy'] != null ? Levy.fromJson(json['levy']) : null,
        gstRate: json['gstRate']?.toDouble(),
        gstBase: json['gstBase']?.toDouble(),
        gstAmount: json['gstAmount']?.toDouble(),
        preGstComponents: json['preGstComponents']?.toDouble(),
      );
}

class Levy {
  final double? amount;
  final String? gstIncluded;
  final double? exclGst;
  final double? gstPortion;

  Levy({this.amount, this.gstIncluded, this.exclGst, this.gstPortion});

  factory Levy.fromJson(Map<String, dynamic> json) => Levy(
        amount: json['amount']?.toDouble(),
        gstIncluded: json['gstIncluded'],
        exclGst: json['exclGst']?.toDouble(),
        gstPortion: json['gstPortion']?.toDouble(),
      );
}

class Commission {
  final double? commissionBase;
  final double? driverRate;
  final double? platformRate;
  final double? driverEarning;
  final double? platformFee;
  final Government? government;

  Commission({
    this.commissionBase,
    this.driverRate,
    this.platformRate,
    this.driverEarning,
    this.platformFee,
    this.government,
  });

  factory Commission.fromJson(Map<String, dynamic> json) => Commission(
        commissionBase: json['commissionBase']?.toDouble(),
        driverRate: json['driverRate']?.toDouble(),
        platformRate: json['platformRate']?.toDouble(),
        driverEarning: json['driverEarning']?.toDouble(),
        platformFee: json['platformFee']?.toDouble(),
        government: json['government'] != null ? Government.fromJson(json['government']) : null,
      );
}

class Government {
  final double? tolls;
  final double? levy;
  final double? gst;
  final double? totalGovt;

  Government({this.tolls, this.levy, this.gst, this.totalGovt});

  factory Government.fromJson(Map<String, dynamic> json) => Government(
        tolls: json['tolls']?.toDouble(),
        levy: json['levy']?.toDouble(),
        gst: json['gst']?.toDouble(),
        totalGovt: json['totalGovt']?.toDouble(),
      );
}

class Summary {
  final double? totalFare;
  final double? payableAmount;

  Summary({this.totalFare, this.payableAmount});

  factory Summary.fromJson(Map<String, dynamic> json) => Summary(
        totalFare: json['totalFare']?.toDouble(),
        payableAmount: json['payableAmount']?.toDouble(),
      );
}

// ==================== STATE NOTIFIER ====================

class UpdateEstimateNotifier extends StateNotifier<UpdateEstimateState> {
  late final Dio _dio;
  final _authStorage = GetIt.I<IAuthLocalStorageService>();

  UpdateEstimateNotifier() : super(UpdateEstimateState()) {
    final accessToken = _authStorage.getAccessToken();
    _dio = Dio(BaseOptions(
      baseUrl: 'https://api-staging.quicoo.com',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (accessToken != null) 'Authorization': 'Bearer $accessToken',
      },
    ));
  }

  Future<UpdateEstimateState> updateEstimate({
    required String estimateGuid,
    required String countryCode,
    required String stateCode,
    required List<CoordinateInfo> coordinates,
    required String vehicleGuid,
  }) async {
    try {
      state = UpdateEstimateState(isLoading: true);
      
      final response = await _dio.put(
        '/ride/estimate',
        data: {
          'estimateGuid': estimateGuid,
          'countryCode': countryCode,
          'stateCode': stateCode,
          'coordinates': coordinates,
          'vehicleGuid': vehicleGuid,
        },
      );

      debugPrint('📱 API Response: ${response.data}');

      final responseData = response.data as Map<String, dynamic>;
      final responseCode = responseData['responseCode'];

      if (responseCode == 0 || responseCode == 200) {
        if (responseData['data'] == null) {
          state = UpdateEstimateState(error: 'Invalid response data');
          return state;
        }

        try {
          final estimateData = responseData['data'] as Map<String, dynamic>;
          debugPrint('🎯 Estimate Data: $estimateData');
          
          state = UpdateEstimateState.fromJson(estimateData);
          return state;
        } catch (parseError) {
          debugPrint('💥 Parse error: $parseError');
          state = UpdateEstimateState(error: 'Failed to parse response data');
          return state;
        }
      } else {
        state = UpdateEstimateState(error: responseData['message'] ?? 'Update failed');
        return state;
      }
    } on DioException catch (e) {
      debugPrint('🌐 Network Error: ${e.message}');
      debugPrint('Response: ${e.response?.data}');
      state = UpdateEstimateState(error: e.response?.data?['message'] ?? 'Network error');
      return state;
    } catch (e) {
      debugPrint('💥 Update error: $e');
      state = UpdateEstimateState(error: 'Update failed: $e');
      return state;
    }
  }
}

// ==================== PROVIDERS ====================
final updateEstimateProvider =
    StateNotifierProvider<UpdateEstimateNotifier, UpdateEstimateState>(
        (ref) => UpdateEstimateNotifier());

final updateEstimateFutureProvider =
    FutureProvider.autoDispose.family<void, EstimateRequestUpdate>(
        (ref, vehicleRequest) async {
  final notifier = ref.read(updateEstimateProvider.notifier);
  await notifier.updateEstimate(
    estimateGuid: vehicleRequest.estimateGuid,
    countryCode: vehicleRequest.countryCode,
    stateCode: vehicleRequest.stateCode,
    coordinates: vehicleRequest.coordinates,
    vehicleGuid: vehicleRequest.vehicleGuid,
  );
});