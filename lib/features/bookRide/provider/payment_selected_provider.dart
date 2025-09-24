import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectedPayment {
  final String label;
  final String id;
  final String type;

  SelectedPayment({required this.label, required this.id, required this.type});
}

final selectedPaymentProvider = StateProvider<SelectedPayment?>((ref) => null);
