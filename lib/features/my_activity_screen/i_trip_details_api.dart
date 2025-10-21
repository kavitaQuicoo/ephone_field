import 'package:core/core.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';

abstract class ITripDetailsApi {
  Future<ApiResponse<List<EarningModel>>> fetchEarnings(String from, String to, {int pageNo = 1, int pageSize = 10});

  Future<ApiResponse<List<EarningModel>>> fetchEarningsWithFilter({
    DateTime? fromDate,
    DateTime? toDate,
    String? status,
    int pageNo = 1,
    int pageSize = 10,
  });
}
