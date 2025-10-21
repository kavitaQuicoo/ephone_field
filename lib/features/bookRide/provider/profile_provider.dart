import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'dart:convert';

/// -------- Profile Provider (for fetching user profile) --------
final profileProvider =
    StateNotifierProvider<ProfileNotifier, AsyncValue<Map<String, dynamic>>>(
  (ref) => ProfileNotifier(),
);

class ProfileNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  ProfileNotifier() : super(const AsyncValue.loading());

  Future<void> fetchProfile(String accessToken) async {
    state = const AsyncValue.loading();
    try {
      APIService.instance.setAccessToken(accessToken);
      final response = await APIService.instance.request<Map<String, dynamic>>(
        '/users/profile',
        DioMethod.get,
      );
      if (response.responseCode == 0 && response.data != null) {
        state = AsyncValue.data(response.data!);
      } else {
        state = AsyncValue.error(response.message ?? "Failed to load", StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
    }
  }
}

/// -------- Provider for updating payment option --------
final paymentUpdateProvider =
    StateNotifierProvider<PaymentUpdateNotifier, AsyncValue<String>>(
  (ref) => PaymentUpdateNotifier(ref),
);

class PaymentUpdateNotifier extends StateNotifier<AsyncValue<String>> {
  final Ref ref;
  PaymentUpdateNotifier(this.ref) : super(const AsyncValue.data(""));

  Future<void> updatePaymentOption({
    required String paymentMethod,
    String? stripePaymentMethodId,
    String? stripePaymentMethodType,
    String? userGuid,
    String? paymentLast4,
    String? paymentBrand,
  }) async {
    state = const AsyncValue.loading();
    try {
      
      final param = {
        "userGuid": userGuid,
        "paymentMethod": paymentMethod,
        if (stripePaymentMethodId != null) "stripePaymentMethodId": stripePaymentMethodId,
        if (stripePaymentMethodType != null) "stripePaymentMethodType": stripePaymentMethodType,
        if (paymentLast4 != null) "paymentLast4": paymentLast4,
        if (paymentBrand != null) "paymentBrand": paymentBrand,
      };
      final response = await APIService.instance.request<Map<String, dynamic>>(
        '/users/profile?includeSetupIntent=Yes',
        DioMethod.put,
        param: param,
      );
      if (response.responseCode == 0) {
        state = const AsyncValue.data("Payment method updated successfully");
      } else {
        state = AsyncValue.error(response.message ?? "Update failed", StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
    }
  }
}
