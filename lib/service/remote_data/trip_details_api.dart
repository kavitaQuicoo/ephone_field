import 'package:core/core.dart';
import 'package:quicoo_driver_app/core/api/api_requests.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/i_trip_details_api.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';
import 'package:intl/intl.dart';

final List<EarningModel> mockEarnings = [

];


class TripDetailsApi extends ITripDetailsApi {
  // final List<EarningModel> mockBookings = [
  //   EarningModel(
  //     locationName: "Adelaide Park, Queensland, Australia",
  //     bookingTitle: "Booking ID: 7111700709",
  //     bookingId: "10772434",
  //     date: "03 Aug",
  //     time: "11:00",
  //     amount: "\$65.35",
  //     startMarkerColor: "#FC4121",
  //     endMarkerColor: "#CCFB61",
  //     pathColor: "#212121",
  //     coordinates: [
  //       CoordinateModel(
  //         latitude: -37.811946,
  //         longitude: 144.9426297,
  //         label: 'lalghati',
  //         address: 'air port road',
  //         distanceKm: 2.6,
  //       ),

  //       // CoordinateModel(
  //       //   latLng: LatLng(-37.811946, 144.9426297 - 0.003),
  //       //   label: 'stop1',
  //       //   address: '',
  //       //   distanceKm: 9.7,
  //       // ),
  //       CoordinateModel(
  //         latitude: -37.811946 - 0.003,
  //         longitude: 144.9426297 - 0.004,
  //         label: 'manbhavan tekri',
  //         address: 'data colony',
  //         distanceKm: 9.7,
  //       ),
  //     ],
  //   ),
  //   EarningModel(
  //     locationName: "Sydney, New South Wales, Australia",
  //     bookingTitle: "Booking ID: 7111700710",
  //     bookingId: "10772435",
  //     date: "05 Aug",
  //     time: "14:30",
  //     amount: "\$72.00",
  //     startMarkerColor: "#FF6B00",
  //     endMarkerColor: "#90EE90",
  //     pathColor: "#333333",
  //     coordinates: [
  //       CoordinateModel(
  //         latitude: -37.811946 - 0.003,
  //         longitude: 144.9426297 - 0.004,
  //         label: 'lalghati',
  //         address: 'air port road',
  //         distanceKm: 2.6,
  //       ),

  //       // CoordinateModel(
  //       //   latLng: LatLng(-37.811946, 144.9426297 - 0.003),
  //       //   label: 'stop1',
  //       //   address: '',
  //       //   distanceKm: 9.7,
  //       // ),
  //       CoordinateModel(
  //         latitude: -37.811946 - 0.003,
  //         longitude: 144.9426297 - 0.004,
  //         label: 'manbhavan tekri',
  //         address: 'data colony',
  //         distanceKm: 9.7,
  //       ),
  //     ],
  //   ),
  //   EarningModel(
  //     locationName: "Melbourne, Victoria, Australia",
  //     bookingTitle: "Booking ID: 7111700711",
  //     bookingId: "10772436",
  //     date: "07 Aug",
  //     time: "09:15",
  //     amount: "\$49.99",
  //     startMarkerColor: "#D32F2F",
  //     endMarkerColor: "#AED581",
  //     pathColor: "#444444",
  //     coordinates: [
  //       CoordinateModel(
  //         latitude: -37.811946 - 0.003,
  //         longitude: 144.9426297 - 0.004,
  //         label: 'lalghati',
  //         address: 'air port road',
  //         distanceKm: 2.6,
  //       ),

  //       // CoordinateModel(
  //       //   latLng: LatLng(-37.811946, 144.9426297 - 0.003),
  //       //   label: 'stop1',
  //       //   address: '',
  //       //   distanceKm: 9.7,
  //       // ),
  //       CoordinateModel(
  //         latitude: -37.811946 - 0.003,
  //         longitude: 144.9426297 - 0.004,
  //         label: 'manbhavan tekri',
  //         address: 'data colony',
  //         distanceKm: 9.7,
  //       ),
  //     ],
  //   ),
  //   EarningModel(
  //     locationName: "Brisbane, Queensland, Australia",
  //     bookingTitle: "Booking ID: 7111700712",
  //     bookingId: "10772437",
  //     date: "10 Aug",
  //     time: "16:45",
  //     amount: "\$89.25",
  //     startMarkerColor: "#FFA500",
  //     endMarkerColor: "#00FF00",
  //     pathColor: "#555555",
  //     coordinates: [
  //       CoordinateModel(
  //         latitude: -37.811946 - 0.003,
  //         longitude: 144.9426297 - 0.004,
  //         label: 'lalghati',
  //         address: 'air port road',
  //         distanceKm: 2.6,
  //       ),

  //       // CoordinateModel(
  //       //   latLng: LatLng(-37.811946, 144.9426297 - 0.003),
  //       //   label: 'stop1',
  //       //   address: '',
  //       //   distanceKm: 9.7,
  //       // ),
  //       CoordinateModel(
  //         latitude: -37.811946 - 0.003,
  //         longitude: 144.9426297 - 0.004,
  //         label: 'manbhavan tekri',
  //         address: 'data colony',
  //         distanceKm: 9.7,
  //       ),
  //     ],
  //   ),
  //   EarningModel(
  //     locationName: "Perth, Western Australia",
  //     bookingTitle: "Booking ID: 7111700713",
  //     bookingId: "10772438",
  //     date: "12 Aug",
  //     time: "13:00",
  //     amount: "\$55.50",
  //     startMarkerColor: "#FF8C00",
  //     endMarkerColor: "#ADFF2F",
  //     pathColor: "#666666",
  //     coordinates: [
  //       CoordinateModel(
  //         latitude: -37.811946 - 0.003,
  //         longitude: 144.9426297 - 0.004,
  //         label: 'lalghati',
  //         address: 'air port road',
  //         distanceKm: 2.6,
  //       ),

  //       // CoordinateModel(
  //       //   latLng: LatLng(-37.811946, 144.9426297 - 0.003),
  //       //   label: 'stop1',
  //       //   address: '',
  //       //   distanceKm: 9.7,
  //       // ),
  //       CoordinateModel(
  //         latitude: -37.811946 - 0.003,
  //         longitude: 144.9426297 - 0.004,
  //         label: 'manbhavan tekri',
  //         address: 'data colony',
  //         distanceKm: 9.7,
  //       ),
  //     ],
  //   ),
  // ];

  @override
  Future<ApiResponse<List<EarningModel>>> fetchEarnings(String from, String to, {int pageNo = 1, int pageSize = 10}) async {
    // await Future.delayed(Duration(seconds: 2));
    // return ApiResponse.success(mockBookings);

    return await APIService.instance.request(
      ApiRequest.activity(from, to, pageNo: pageNo, pageSize: pageSize),
      DioMethod.get,
      fromJson: (data) {
        var k = data['rides'];
       
        return (k as List).map((item) => EarningModel.fromJson(item)).toList();
      },
    );
  }

  @override
  Future<ApiResponse<List<EarningModel>>> fetchEarningsWithFilter({
    DateTime? fromDate,
    DateTime? toDate,
    String? status,
    int pageNo = 1,
    int pageSize = 10,
  }) async {
    String from = '';
    String to = '';
    
    if (fromDate != null) {
      from = DateFormat('yyyy-MM-dd').format(fromDate);
    }
    if (toDate != null) {
      to = DateFormat('yyyy-MM-dd').format(toDate);
    }
    
    print("===API Call with from: $from, to: $to, status: $status, pageNo: $pageNo, pageSize: $pageSize");
    
    return await APIService.instance.request(
      ApiRequest.activity(from, to, pageNo: pageNo, pageSize: pageSize),
      DioMethod.get,
      fromJson: (data) {
        var k = data['rides'];
       
        var allRides = (k as List).map((item) => EarningModel.fromJson(item)).toList();
        
        // Filter by status if provided
        if (status != null && status.isNotEmpty) {
          allRides = allRides.where((ride) => 
            ride.status.toLowerCase() == status.toLowerCase()
          ).toList();
        }
        
        return allRides;
      },
    );
  }

  // @override
// Future<ApiResponse<List<EarningModel>>> fetchEarnings(from, to,
//     {bool useMock = false}) async {
//   // if (useMock) {
//   //   // Return dummy data for testing
//   //   await Future.delayed(const Duration(seconds: 1)); // simulate network delay
//   //   return ApiResponse.success(mockEarnings);
//   // }

//   // Real API request
//   return await APIService.instance.request(
//     ApiRequest.activity(from, to),
//     DioMethod.get,
//     fromJson: (data) {
//       print("=activity===data $data==");
//       var k = data['rides'];
//       print("====k $k==");
//       return (k as List).map((item) => EarningModel.fromJson(item)).toList();
//     },
//   );
// }

}
