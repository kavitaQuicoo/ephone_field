import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:quicoo_driver_app/core/error/server_exception.dart';

class APIService {
  APIService._singleton() {
    _dio = Dio(BaseOptions(baseUrl: baseUrl));
  }

  static final APIService instance = APIService._singleton();

  late final Dio _dio;

  String get baseUrl {
    if (kDebugMode) {
      return 'https://api-staging.quicoo.com';
    }
    return 'https://api-staging.quicoo.com';
  }

  /// Set or update the Authorization header for all requests
  void setAccessToken(String? accessToken) {
    if (accessToken != null && accessToken.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $accessToken';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  Future<ApiResponse<T>> request<T>(
    String endpoint,
    DioMethod method, {
    Map<String, dynamic>? param,
    String? contentType,
    formData,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    final fullUrl = _dio.options.baseUrl + endpoint;
    print("➡️ Request: $method $fullUrl");
    try {
      late Response response;

      switch (method) {
        case DioMethod.post:
          response = await _dio.post(endpoint, data: param ?? formData);
          break;
        case DioMethod.get:
          response = await _dio.get(endpoint, queryParameters: param);
          break;
        case DioMethod.put:
          response = await _dio.put(endpoint, data: param ?? formData);
          break;
        case DioMethod.delete:
          response = await _dio.delete(endpoint, data: param ?? formData);
          break;
      }
      // print("  ⬅️ Response [$fullUrl]: ${response.data}");
      // print("=====status code: ${response.statusCode}");
      final int responseCode = response.data['responseCode'] ?? 200;
      final String serverMsg = response.data['message'] ?? '';
      final String type = _errorMessages[responseCode] ?? '';
      final Map<String, dynamic> data = response.data['data'];

      if (responseCode == 0 ||
          response.statusCode == 200 && responseCode == 200 ||
          (responseCode >= 700 && responseCode < 800)) {
        return ApiResponse<T>(
          responseCode: responseCode,
          message: serverMsg,
          data: fromJson == null ? null : fromJson(data),
        );
      } else {
        return ApiResponse<T>(
          responseCode: responseCode,
          message: serverMsg,
          //data: fromJson == null ? null : fromJson(data),
        );
        //throw ServerException(code: code, type: type, serverMessage: serverMsg);
      }
    } on DioException catch (e) {
      final int code = e.response?.statusCode ?? 0;
      final String serverMsg = e.response?.data['message'] ?? 'Network error';
      final String type = _errorMessages[code] ?? serverMsg;

      throw ServerException(code: code, type: type);
    }
  }

  Future<bool> validateToken(String token) async {
    try {
      final response = await _dio.get(
        'https://api-staging.quicoo.com/users/profile',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Map of custom API error codes to human-readable messages
  static const Map<int, String> _errorMessages = {
    601: "Validation Error",
    602: "Incorrect OTP",
    603: "OTP Already Verified",
    604: "Duplicate Email",
    605: "Duplicate Mobile",
    606: "Email Already Verified",
    607: "Mobile Already Verified",
    608: "Not Found",
    609: "Unauthorized Action",
    610: "Forbidden Access",
    611: "Too Many Attempts",
    612: "Inactive Account",
    613: "Blocked User",
    614: "Suspended User",
    615: "Auth Token Expired",
    616: "Operation Not Allowed",
    617: "Dependency Missing",
    618: "Payment Required",
    619: "Feature Disabled",
  };
}

enum DioMethod { post, get, put, delete }
