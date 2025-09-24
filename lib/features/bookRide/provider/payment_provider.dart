import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 🔹 Stripe Payment Method State
class PaymentMethodState {
  final String selectedMethod;
  final String stripePaymentMethodId;
  final String stripePaymentMethodType;

  const PaymentMethodState({
    this.selectedMethod = '',
    this.stripePaymentMethodId = '',
    this.stripePaymentMethodType = '',
  });

  PaymentMethodState copyWith({
    String? selectedMethod,
    String? stripePaymentMethodId,
    String? stripePaymentMethodType,
  }) {
    return PaymentMethodState(
      selectedMethod: selectedMethod ?? this.selectedMethod,
      stripePaymentMethodId: stripePaymentMethodId ?? this.stripePaymentMethodId,
      stripePaymentMethodType:
          stripePaymentMethodType ?? this.stripePaymentMethodType,
    );
  }
}

/// 🔹 StateNotifier (Riverpod)
class PaymentMethodNotifier extends StateNotifier<PaymentMethodState> {
  PaymentMethodNotifier() : super(const PaymentMethodState());

  void selectMethod(String method, String id, String type) {
    state = state.copyWith(
      selectedMethod: method,
      stripePaymentMethodId: id,
      stripePaymentMethodType: type,
    );
  }
}

/// 🔹 Provider
final paymentMethodProvider =
    StateNotifierProvider<PaymentMethodNotifier, PaymentMethodState>(
  (ref) => PaymentMethodNotifier(),
);

/// 🔹 UI Screen
