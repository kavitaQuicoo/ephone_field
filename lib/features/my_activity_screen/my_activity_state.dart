import 'package:core/core.dart';
import 'package:intl/intl.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/i_trip_details_api.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';

class MyActivityState extends StateContainer {
  final ITripDetailsApi tripDetailsApi;
  MyActivityState(this.tripDetailsApi);

  List<EarningModel>? earnings;
  
  // Add pagination state tracking
  int currentPage = 1;
  bool hasMoreData = true;
  bool isLoadingMore = false;
  static const int pageSize = 10;

  double get totalFareAmount {
    if (earnings == null || earnings!.isEmpty) return 0.0;

    return earnings!
        .map((e) => e.totalFare)
        .fold(0.0, (prev, curr) => prev + curr);
  }

  Future<ApiResponse<void>> getEarnings({bool reset = true}) async {
    if (reset) {
      currentPage = 1;
      earnings = null;
      hasMoreData = true;
    }
    
    final f = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final t = DateFormat('yyyy-MM-dd').format(DateTime.now());
    var result = await tripDetailsApi.fetchEarnings(f, t, pageNo: currentPage, pageSize: pageSize);
    
    if (result.isSuccess) {
      if (reset) {
        earnings = result.data!;
      } else {
        earnings = [...?earnings, ...result.data!];
      }
      
      // Update pagination state
      hasMoreData = result.data!.length >= pageSize;
      if (hasMoreData) {
        currentPage++;
      }
      
      notifyListeners();
    }
    return result;
  }

  Future<ApiResponse<void>> getEarningsWithFilter({
    DateTime? fromDate,
    DateTime? toDate,
    String? status,
    String? type,
    bool reset = true,
  }) async {
    if (reset) {
      currentPage = 1;
      earnings = null;
      hasMoreData = true;
    }
    
    isLoadingMore = !reset;
    
    var result = await tripDetailsApi.fetchEarningsWithFilter(
      fromDate: fromDate,
      toDate: toDate,
      status: status,
      pageNo: currentPage,
      pageSize: pageSize,
    );
    
    if (result.isSuccess) {
      if (reset) {
        earnings = result.data!;
      } else {
        earnings = [...?earnings, ...result.data!];
      }
      
      // Update pagination state
      hasMoreData = result.data!.length >= pageSize;
      if (hasMoreData) {
        currentPage++;
      }
      
      isLoadingMore = false;
      notifyListeners();
    }
    return result;
  }
  
  // Method to load more items
  Future<ApiResponse<void>> loadMoreEarnings({
    DateTime? fromDate,
    DateTime? toDate,
    String? status,
    String? type,
  }) async {
    if (!hasMoreData || isLoadingMore) return ApiResponse.success(null);
    
    return getEarningsWithFilter(
      fromDate: fromDate,
      toDate: toDate,
      status: status,
      type: type,
      reset: false,
    );
  }
}
