import 'package:core/core.dart';
import 'package:intl/intl.dart';
import 'package:quicoo_driver_app/features/earning_screen/models/earnings_data_model.dart';
import 'package:quicoo_driver_app/features/earning_screen/models/i_report_api.dart';


class EarningScreenState extends StateContainer {
  final IReportApi reportApi;

  EarningScreenState(this.reportApi);

  EarningsDataModel? report;

  Future<ApiResponse<EarningsDataModel>> getEarningReport(
    DateTime from,
    DateTime to,
  ) async {
    final f = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final t = DateFormat('yyyy-MM-dd').format(DateTime.now());
    var result = await reportApi.fetchReport(f, t);
    if (result.isSuccess) {
      report = result.data;
    }
    return result;
  }
}
