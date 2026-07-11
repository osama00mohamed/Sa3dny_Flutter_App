import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:sa3dny/core/constants/api_constants.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/features/auth/data/models/auth_model.dart';

class AuthRemoteDatasource {
  // ── Register Customer ──────────────────────────────────────────────────────
  Future<AuthModel> registerCustomer({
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
          'name':            name,
          'phone':           phone,
          'locationName':    locationName,
          'email':           email,
          'password':        password,
          'confirmPassword': confirmPassword,
        },
      );
      final model = AuthModel.fromJson(res.data as Map<String, dynamic>);
      await _persistUser(model);
      return model;
    } on DioException catch (e) {
      debugPrint('=== REGISTER CUSTOMER ERROR ===');
      debugPrint('Status: ${e.response?.statusCode}');
      debugPrint('Data: ${e.response?.data}');
      rethrow;
    }
  }

  // ── Register Provider ──────────────────────────────────────────────────────
  Future<void> registerProvider({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String confirmPassword,
    required String nationalId,
    required String governorateName,
    required String locationName,
    required String serviceCategoryName,
    required String serviceName,
    required String nationalIdImageBase64,
    String? bio,
  }) async {
    try {
      final body = {
        'name':                  name,
        'phone':                 phone,
        'email':                 email,
        'password':              password,
        'confirmPassword':       confirmPassword,
        'nationalId':            nationalId,
        'governorateName':       governorateName,
        'locationName':          locationName,
        'serviceCategoryName':   serviceCategoryName,
        'serviceName':           serviceName,
        'nationalIdImageBase64': nationalIdImageBase64,
        if (bio != null && bio.isNotEmpty) 'bio': bio,
      };

      debugPrint('=== REGISTER PROVIDER REQUEST ===');
      debugPrint('URL: ${ApiConstants.registerProvider}');
      body.forEach((k, v) {
        if (k == 'nationalIdImageBase64') {
          debugPrint('$k: [base64 length: ${(v).length}]');
        } else {
          debugPrint('$k: $v');
        }
      });

      await DioClient.dio.post(ApiConstants.registerProvider, data: body);
      debugPrint(' Provider registered successfully — awaiting admin approval');
    } on DioException catch (e) {
      debugPrint('=== REGISTER PROVIDER ERROR ===');
      debugPrint('Status: ${e.response?.statusCode}');
      debugPrint('Data: ${e.response?.data}');
      debugPrint('Message: ${e.message}');
      rethrow;
    }
  }

  // ── Login ──────────────────────────────────────────────────────────────────
  Future<AuthModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final Response res = await DioClient.dio.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );
      debugPrint(' Full Server Response: ${res.data}');
      final model = AuthModel.fromJson(res.data as Map<String, dynamic>);
      await _persistUser(model);
      return model;
    } on DioException catch (e) {
      debugPrint('=== LOGIN ERROR ===');
      debugPrint('Status: ${e.response?.statusCode}');
      debugPrint('Data: ${e.response?.data}');
      rethrow;
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> logout() async => TokenStorage.clear();

  // ── Helpers ────────────────────────────────────────────────────────────────
  Future<void> _persistUser(AuthModel model) async {
    await TokenStorage.saveUserData(
      token:  model.token,
      role:   model.role,
      name:   model.name,
      email:  model.email,
      userId: model.id,
    );
    debugPrint(' Saved User ID: ${model.id}');
  }
}