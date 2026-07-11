import 'package:sa3dny/features/auth/domain/entities/user_entity.dart';

sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthSuccess extends AuthState {
  final UserEntity user;
  const AuthSuccess(this.user);
}

final class AuthFailure extends AuthState {
  final String message;
  final int? statusCode;
  const AuthFailure(this.message, {this.statusCode});
}
