import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:sa3dny/core/utils/api_constants.dart';
import 'package:sa3dny/core/utils/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';

class AuthService {
  // ✅ Register Customer
  Future<Map<String, dynamic>> registerCustomer({
    required String name,
    required String phone,
    required String locationName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final Response res = await DioClient.dio.post(
        ApiConstants.registerCustomer,
        data: {
          "name": name,
          "phone": phone,
          "locationName": locationName,
          "email": email,
          "password": password,
          "confirmPassword": confirmPassword,
        },
      );

      // تمرير الـ userId القادم من السيرفر (تأكد من المسمى في الـ JSON: id أو userId)
      await TokenStorage.saveUserData(
        token: res.data["token"],
        role: res.data["role"],
        name: res.data["name"],
        email: res.data["email"],
        userId: res.data["id"] ?? res.data["userId"], 
      );

      return res.data;
    } on DioException catch (e) {
      debugPrint('=== REGISTER ERROR ===');
      debugPrint('Status: ${e.response?.statusCode}');
      debugPrint('Data: ${e.response?.data}');
      debugPrint('Message: ${e.message}');
      rethrow;
    }
  }

  // ✅ Login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final Response res = await DioClient.dio.post(
        ApiConstants.login,
        data: {
          "email": email,
          "password": password,
        },
      );

      // تمرير الـ userId القادم من السيرفر عند تسجيل الدخول
      await TokenStorage.saveUserData(
        token: res.data["token"],
        role: res.data["role"],
        name: res.data["name"],
        email: res.data["email"],
        userId: res.data["id"] ?? res.data["userId"], // التأكد من جلب الـ ID
      );

      return res.data;
    } on DioException catch (e) {
      debugPrint('=== LOGIN ERROR ===');
      debugPrint('Status: ${e.response?.statusCode}');
      debugPrint('Data: ${e.response?.data}');
      debugPrint('Message: ${e.message}');
      rethrow;
    }
  }

  // ✅ Logout
  Future<void> logout() async {
    await TokenStorage.clear();
  }
}