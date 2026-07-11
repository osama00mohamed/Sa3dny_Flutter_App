import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint(
      ' Response [${response.statusCode}] from: ${response.requestOptions.path}',
    );
    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint(' Dio Error Status: ${err.response?.statusCode}');
    debugPrint(' Request Path: ${err.requestOptions.path}');
    debugPrint(' Error Response Data: ${err.response?.data}');
    return handler.next(err);
  }
}
