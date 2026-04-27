import 'package:dio/dio.dart';
import 'api_constants.dart';
import 'token_storage.dart';

class DioClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        "Content-Type": "application/json",
        "ngrok-skip-browser-warning": "true", 
      },
    ),
  );

  static void init() {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await TokenStorage.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        // يمكنك إضافة معالجة عامة للأخطاء هنا (مثل تحويل المستخدم لصفحة Login في حال انتهاء التوكن)
        return handler.next(error);
      },
    ));
  }
}