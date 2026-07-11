import 'package:dio/dio.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/network/interceptors/auth_interceptor.dart';
import 'package:sa3dny/core/network/interceptors/logging_interceptor.dart';
import 'package:sa3dny/core/network/interceptors/refresh_token_interceptor.dart';

class DioClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
    ),
  );

  static bool _isInitialized = false;

  static void init() {
    if (_isInitialized) return;
    dio.interceptors.addAll([
      AuthInterceptor(),
      LoggingInterceptor(),
      RefreshTokenInterceptor(),
    ]);
    _isInitialized = true;
  }
}
