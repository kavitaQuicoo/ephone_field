import 'package:core/core.dart';
import 'package:quicoo_driver_app/features/auth/models/services_model.dart';

abstract class IServicesApi {
  Future<ApiResponse<ServicesModel>> fetchServices();
}
