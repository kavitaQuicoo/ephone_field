import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class APIService {
  APIService._singleton();
  static final APIService instance = APIService._singleton();
  String get baseUrl {
    if (kDebugMode) {
      return 'https://demo.quicoo.com';
    }
    return 'https://demo.quicoo.com';
  }

  Future<Response> request(
    String endpoint,
    DioMethod method, {
    Map<String, dynamic>? param,
    String? contentType,
    formData,
  }) async {
    final dio = Dio(BaseOptions(baseUrl: baseUrl));
    switch (method) {
      case DioMethod.post:
        return dio.post(endpoint, data: param ?? formData);
      case DioMethod.get:
        return dio.get(endpoint, queryParameters: param);
      case DioMethod.put:
        return dio.put(endpoint, data: param ?? formData);
      case DioMethod.delete:
        return dio.delete(endpoint, data: param ?? formData);
    }
  }
}

enum DioMethod { post, get, put, delete }
