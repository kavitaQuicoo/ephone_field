import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectPaymentMethodState {
  final String icon;
  final String label;
  final String method;

  const SelectPaymentMethodState({
    this.icon = "assets/svg/card.svg",
    this.label = "select payment",
    this.method = "",
  });

  SelectPaymentMethodState copyWith({
    String? icon,
    String? label,
    String? method,
  }) {
    return SelectPaymentMethodState(
      icon: icon ?? this.icon,
      label: label ?? this.label,
      method: method ?? this.method,
    );
  }
}

class SelectPaymentMethodNotifier extends StateNotifier<SelectPaymentMethodState> {
  SelectPaymentMethodNotifier() : super(const SelectPaymentMethodState());

  void setPaymentMethod({required String icon, required String label, required String method}) {
    state = state.copyWith(icon: icon, label: label, method: method);
  }
}

final selectPaymentMethodProvider = StateNotifierProvider<SelectPaymentMethodNotifier, SelectPaymentMethodState>(
  (ref) => SelectPaymentMethodNotifier(),
);
