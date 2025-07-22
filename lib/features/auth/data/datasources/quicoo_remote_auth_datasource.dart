import 'package:quicoo_driver_app/core/api/api_requests.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/core/error/exceptions.dart';
import 'package:quicoo_driver_app/features/auth/data/models/country_list_model.dart';

abstract class QuicooRemoteAuthDataSource {
  Future<CountryListResponse> getCountryList();
}

class QuicooRemoteAuthDataSourceImpl implements QuicooRemoteAuthDataSource {
  @override
  Future<CountryListResponse> getCountryList() async {
    try {
      final response = await APIService.instance.request(
        ApiRequest.countriesList,
        DioMethod.get,
      );
      if (response.statusCode == 200) {
        final countryListModel = CountryListResponse.fromJson(response.data);
        return countryListModel;
      } else {
        throw ServerException();
      }
    } catch (e) {
      throw ServerException();
    }
  }
}
