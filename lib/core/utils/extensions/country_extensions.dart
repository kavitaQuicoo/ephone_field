import 'package:ephone_field/src/enums/country.dart';

extension CountryExt on Country {
  String get code => name.split('.').last;
  String get displayName => name.split('.').last;
}

extension CountryListExt on List<Country> {
  Country findByCode(String code) {
    return firstWhere(
      (c) => c.code.toUpperCase() == code.toUpperCase(),
      orElse: () => first,
    );
  }
}