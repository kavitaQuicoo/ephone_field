import 'package:quicoo_driver_app/core/api/api_requests.dart';
import 'package:core/core.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/state/country_app_state/i_fetch_country_api.dart';

import 'package:quicoo_driver_app/models/country_data_model.dart';


class UtilityApi extends IUtilityApi implements IFetchCountryApi {


  @override
  Future<ApiResponse<CountryDataModel>> fetchCountries() async {

    return await APIService.instance.request(
      ApiRequest.countries,
      DioMethod.get,
      fromJson: (data) {
       
        return CountryDataModel.fromJson(data);
      },
    );
  }
}

abstract class IUtilityApi {
  Future<ApiResponse<CountryDataModel>> fetchCountries();
}
