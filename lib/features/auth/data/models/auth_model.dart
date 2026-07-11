import 'package:sa3dny/features/auth/domain/entities/user_entity.dart';

class AuthModel extends UserEntity {
  const AuthModel({
    required super.id,
    required super.name,
    required super.email,
    required super.role,
    required super.token,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    return AuthModel(
      id:    (json['id'] ?? json['userId'] ?? json['uId'] ?? '').toString(),
      name:  json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role:  json['role']?.toString() ?? '',
      token: json['token']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id':    id,
        'name':  name,
        'email': email,
        'role':  role,
        'token': token,
      };
}
