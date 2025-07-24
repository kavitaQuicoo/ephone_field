import 'package:equatable/equatable.dart';
import 'package:quicoo_driver_app/features/auth/data/models/country_list_model.dart';

class CountryListResponseEntity extends Equatable {
  final bool status;
  final List<CountryAPI>? data;
  final String? message;
  final Errors? errors;
  final String? ecode;

  const CountryListResponseEntity({
    required this.status,
    required this.data,
    required this.message,
    required this.errors,
    required this.ecode,
  });
  @override
  List<Object?> get props => [status, data, message, errors, ecode];
}
