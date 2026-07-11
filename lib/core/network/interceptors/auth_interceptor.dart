import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:sa3dny/core/utils/token_storage.dart';

class AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await TokenStorage.getToken();
    debugPrint(' Path: ${options.path}');
    debugPrint(' Sending Token: ${token != null ? ' Found' : ' NULL'}');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return handler.next(options);
  }
}
