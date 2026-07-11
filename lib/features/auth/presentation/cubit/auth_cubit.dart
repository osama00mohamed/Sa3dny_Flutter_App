import 'package:flutter/foundation.dart';
import 'package:sa3dny/core/network/api_result.dart';
import 'package:sa3dny/features/auth/domain/usecases/login_usecase.dart';
import 'package:sa3dny/features/auth/domain/usecases/register_usecase.dart';
import 'package:sa3dny/features/auth/presentation/cubit/auth_state.dart';

/// Lightweight state management using ValueNotifier (no bloc dependency needed).
/// Swap to flutter_bloc Cubit if preferred — the state classes are compatible.
class AuthCubit extends ChangeNotifier {
  final LoginUsecase    _loginUsecase;
  final RegisterUsecase _registerUsecase;

  AuthCubit(this._loginUsecase, this._registerUsecase);

  AuthState _state = const AuthInitial();
  AuthState get state => _state;

  void _emit(AuthState s) {
    _state = s;
    notifyListeners();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _emit(const AuthLoading());
    final result = await _loginUsecase(email: email, password: password);
    switch (result) {
      case Success(:final data):
        _emit(AuthSuccess(data));
      case Failure(:final message, :final statusCode):
        _emit(AuthFailure(message, statusCode: statusCode));
    }
  }

  Future<void> register({
    required String name,
    required String phone,
    required String locationName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    _emit(const AuthLoading());
    final result = await _registerUsecase(
      name:            name,
      phone:           phone,
      locationName:    locationName,
      email:           email,
      password:        password,
      confirmPassword: confirmPassword,
    );
    switch (result) {
      case Success(:final data):
        _emit(AuthSuccess(data));
      case Failure(:final message, :final statusCode):
        _emit(AuthFailure(message, statusCode: statusCode));
    }
  }

  void reset() => _emit(const AuthInitial());
}
