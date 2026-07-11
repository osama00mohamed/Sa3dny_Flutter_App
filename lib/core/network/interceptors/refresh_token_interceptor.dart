import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';


class RefreshTokenInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      debugPrint(' 401 Unauthorised — token may have expired.');
      
    }
    return handler.next(err);
  }
}
