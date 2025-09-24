import 'package:quicoo_driver_app/core/api/api_requests.dart';
import 'package:core/core.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/i_services_api.dart';
import 'package:quicoo_driver_app/features/auth/models/services_model.dart';

class ServicesApi extends IServicesApi {
  @override
  Future<ApiResponse<ServicesModel>> fetchServices() async {
    return await APIService.instance.request(
      ApiRequest.services,
      DioMethod.get,
      fromJson: (data) {
        return ServicesModel.fromJson(data);
      },
    );
  }
}
