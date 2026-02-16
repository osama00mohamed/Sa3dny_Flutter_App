import 'package:dio/dio.dart';
import 'package:sa3dny/core/utils/api_constants.dart';
import 'package:sa3dny/core/utils/dio_client.dart';


class AuthService {
  Future<String> register({
    required String fullName,
    required String phone,
    required String location,
    required String email,
    required String password,
    required String confirmPassword,
    required String role,
  }) async {
    final Response res = await DioClient.dio.post(
      ApiConstants.register,
      data: {
        "fullName": fullName,
        "phone": phone,
        "location": location,
        "email": email,
        "password": password,
        "confirmPassword": confirmPassword,
        "role": role, 
      },
    );

    return res.data.toString();
  }

  Future<String> login({
    required String email,
    required String password,
  }) async {
    final Response res = await DioClient.dio.post(
      ApiConstants.login,
      data: {
        "email": email,
        "password": password,
      },
    );

    final token = (res.data["token"] as String);
    return token;
  }
}
