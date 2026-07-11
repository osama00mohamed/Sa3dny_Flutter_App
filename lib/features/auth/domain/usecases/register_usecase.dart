import 'package:sa3dny/core/network/api_result.dart';
import 'package:sa3dny/features/auth/domain/entities/user_entity.dart';
import 'package:sa3dny/features/auth/domain/repos/auth_repository.dart';

class RegisterUsecase {
  final AuthRepository _repo;
  const RegisterUsecase(this._repo);

  Future<ApiResult<UserEntity>> call({
    required String name,
    required String phone,
    required String locationName,
    required String email,
    required String password,
    required String confirmPassword,
  }) =>
      _repo.registerCustomer(
        name:            name,
        phone:           phone,
        locationName:    locationName,
        email:           email,
        password:        password,
        confirmPassword: confirmPassword,
      );
}
