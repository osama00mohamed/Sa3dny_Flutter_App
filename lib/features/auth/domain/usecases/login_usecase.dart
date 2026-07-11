import 'package:sa3dny/core/network/api_result.dart';
import 'package:sa3dny/features/auth/domain/entities/user_entity.dart';
import 'package:sa3dny/features/auth/domain/repos/auth_repository.dart';

class LoginUsecase {
  final AuthRepository _repo;
  const LoginUsecase(this._repo);

  Future<ApiResult<UserEntity>> call({
    required String email,
    required String password,
  }) =>
      _repo.login(email: email, password: password);
}
