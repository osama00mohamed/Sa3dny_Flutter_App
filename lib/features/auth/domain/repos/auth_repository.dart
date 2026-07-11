import 'package:sa3dny/core/network/api_result.dart';
import 'package:sa3dny/features/auth/domain/entities/user_entity.dart';

abstract interface class AuthRepository {
  Future<ApiResult<UserEntity>> login({
    required String email,
    required String password,
  });

  Future<ApiResult<UserEntity>> registerCustomer({
    required String name,
    required String phone,
    required String locationName,
    required String email,
    required String password,
    required String confirmPassword,
  });

  Future<void> logout();
}
