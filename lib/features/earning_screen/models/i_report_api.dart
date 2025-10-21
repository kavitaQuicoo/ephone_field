

import 'package:core/core.dart';
import 'package:quicoo_driver_app/features/earning_screen/models/earnings_data_model.dart';

abstract class IReportApi {
  Future<ApiResponse<EarningsDataModel>> fetchReport(String from, String to);
}
