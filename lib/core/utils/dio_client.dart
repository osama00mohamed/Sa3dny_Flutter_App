import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_constants.dart';
import 'token_storage.dart';

class DioClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        // ✅ بنسيب الـ Content-Type للـ Dio يحدده عشان الـ FormData يشتغل
        "Accept": "application/json", 
        "ngrok-skip-browser-warning": "true", 
      },
    ),
  );

  static bool _isInitialized = false;

  static void init() {
    if (_isInitialized) return;

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // 1. سحب التوكن من التخزين
        final token = await TokenStorage.getToken();
        
        // 2. طباعة للـ Debugging (هتظهر لك في الـ Console)
        debugPrint("🚀 Path: ${options.path}");
        debugPrint("🔑 Sending Token: ${token != null ? '✅ Found' : '❌ NULL'}");
        
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
          // لو عايز تشوف التوكن كامل في الـ Console عشان تختبره يدوياً:
          // debugPrint("🎫 Token: $token");
        }
        
        return handler.next(options);
      },
      onResponse: (response, handler) {
        debugPrint("✅ Response [${response.statusCode}] from: ${response.requestOptions.path}");
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        // طباعة تفصيلية للـ 401 عشان نعرف السبب
        debugPrint("❌ Dio Error Status: ${e.response?.statusCode}");
        debugPrint("❌ Request Path: ${e.requestOptions.path}");
        debugPrint("❌ Error Response Data: ${e.response?.data}");
        
        return handler.next(e);
      },
    ));
    
    _isInitialized = true;
  }
}