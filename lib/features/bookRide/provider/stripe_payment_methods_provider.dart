import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:quicoo_driver_app/features/bookRide/models/stripe_payment_method_model.dart';

final stripePaymentMethodsProvider = FutureProvider<List<StripePaymentMethod>>((ref) async {
  final authStorage = GetIt.I<IAuthLocalStorageService>();
  var accessToken = authStorage.getAccessToken();

  final url = Uri.parse('${APIService.instance.baseUrl}/users/stripe/paymentmethods');
  final response = await http.get(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken',
    },
  );

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    if (data['responseCode'] == 200 && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => StripePaymentMethod.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }
  return [];
});
