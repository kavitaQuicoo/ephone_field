import 'package:core/core.dart';
import 'package:quicoo_driver_app/core/api/api_requests.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/models/country_data_model.dart';



abstract class IFetchCountryApi {
  /// Fetch the list of countries from API
  Future<ApiResponse<CountryDataModel>> fetchCountries();
}


class FetchCountryApi implements IFetchCountryApi {
  @override
  Future<ApiResponse<CountryDataModel>> fetchCountries() async {
    try {
      return await APIService.instance.request(
        ApiRequest.countries,
        DioMethod.get,
        fromJson: (data) => CountryDataModel.fromJson(data),
      );
    } catch (e) {
      return ApiResponse.failure(msg: e.toString());
    }
  }
}
