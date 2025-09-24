import 'package:core/core.dart';
import 'package:quicoo_driver_app/state/country_app_state/i_fetch_country_api.dart';
import 'package:quicoo_driver_app/models/country_data_model.dart';

class CountryAppState extends StateContainer {
  final IFetchCountryApi fetchCountryApi;

  CountryAppState(this.fetchCountryApi);

  List<Country>? _countries;
  List<Country>? get countries => _countries;

  Future<ApiResponse<void>> fetchCountries() async {
    var result = await fetchCountryApi.fetchCountries();
    if (result.isSuccess) {
      _countries = result.data!.countries;
      notifyListeners();
    }
    return result;
  }
}
