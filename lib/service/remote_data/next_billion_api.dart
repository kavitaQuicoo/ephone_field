import 'dart:convert';

import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/flows/ride_acceptance_flow/model/step_info_model.dart';


abstract class INextBillionApi {
  /// Fetch navigation routes from NextBillion API
  /// 
  /// [origin] and [destination] must be in "lat,lng" format
  /// [waypoints] is an optional list of intermediate points
  /// [mode] can be 'car', 'bike', 'walk', etc. Default is 'car'
  Future<ApiResponse<StepInfoModel>> fetchNavigationRoutes({
    required String origin,
    required String destination,
    required List<String> waypoints,
    String mode,
  });
}


class NextBillionApi implements INextBillionApi {
  final Dio _dio = Dio();

  @override
  Future<ApiResponse<StepInfoModel>> fetchNavigationRoutes({
    required String origin,
    required String destination,
    required List<String> waypoints,
    String mode = 'car',
  }) async {
    final String waypointsParam = waypoints.isNotEmpty
        ? '&waypoints=${waypoints.join('|')}' // join with '|'
        : '';

    print("====waypointsParam.  $waypointsParam");

    final String url =
        'https://api.nextbillion.io/navigation/json'
        '?key=${AppConstants.nextBillionKey}'
        '&origin=$origin'
        '&destination=$destination'
        '&mode=$mode'
        '&option=flexible'
        '$waypointsParam'
        '&route_type=fastest'
        

    //'&geometry=geojson'
    ;
    print("===url: $url");
    try {
      final response = await _dio.get(url);
      //final PolylinePoints polylinePoints = PolylinePoints();
      if (response.statusCode == 200 || response.statusCode == 201) {
        //Iterable listJson = json.decode(response.body);
       
        var list =stepInfoModelFromJson(jsonEncode(response.data));

        return ApiResponse.success(list);
      } else {
        return ApiResponse.failure(msg: response.data['message']);
      }
    } on DioException catch (e) {
      final String serverMsg = e.response?.data['message'] ?? 'Network error';
      return ApiResponse.failure(msg: serverMsg);
    }
  }
}
