import 'package:core/core.dart';
import 'package:quicoo_driver_app/models/country_data_model.dart';

abstract class IFetchCountryApi {
  Future<ApiResponse<CountryDataModel>> fetchCountries();
}
