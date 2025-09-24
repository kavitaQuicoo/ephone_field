class StripePaymentMethod {
  final String id;
  final String type;
  final String brand;
  final String last4;
  final int expMonth;
  final int expYear;

  StripePaymentMethod({
    required this.id,
    required this.type,
    required this.brand,
    required this.last4,
    required this.expMonth,
    required this.expYear,
  });

  factory StripePaymentMethod.fromJson(Map<String, dynamic> json) {
    final card = json['card'] ?? {};
    return StripePaymentMethod(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      brand: card['brand'] ?? '',
      last4: card['last4'] ?? '',
      expMonth: card['exp_month'] ?? 0,
      expYear: card['exp_year'] ?? 0,
    );
  }
}
