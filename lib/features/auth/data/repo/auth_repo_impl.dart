import 'package:dio/dio.dart';
import 'package:sa3dny/core/network/api_result.dart';
import 'package:sa3dny/features/auth/data/datasource/auth_remote_datasource.dart';
import 'package:sa3dny/features/auth/domain/entities/user_entity.dart';
import 'package:sa3dny/features/auth/domain/repos/auth_repository.dart';

class AuthRepoImpl implements AuthRepository {
  final AuthRemoteDatasource _datasource;

  const AuthRepoImpl(this._datasource);

  @override
  Future<ApiResult<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _datasource.login(email: email, password: password);
      return Success(user);
    } on DioException catch (e) {
      final msg = e.response?.data?['message']?.toString() ??
          'Login failed. Please try again.';
      return Failure(msg, statusCode: e.response?.statusCode);
    } catch (_) {
      return const Failure('Unexpected error. Please try again.');
    }
  }

  @override
  Future<ApiResult<UserEntity>> registerCustomer({
    required String name,
    required String phone,
    required String locationName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final user = await _datasource.registerCustomer(
        name:            name,
        phone:           phone,
        locationName:    locationName,
        email:           email,
        password:        password,
        confirmPassword: confirmPassword,
      );
      return Success(user);
    } on DioException catch (e) {
      final msg = e.response?.data?['message']?.toString() ??
          'Registration failed. Please try again.';
      return Failure(msg, statusCode: e.response?.statusCode);
    } catch (_) {
      return const Failure('Unexpected error. Please try again.');
    }
  }

  @override
  Future<void> logout() => _datasource.logout();
}
