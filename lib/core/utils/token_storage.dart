import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _storage = FlutterSecureStorage();

  static const _tokenKey                = "auth_token";
  static const _roleKey                 = "user_role";
  static const _nameKey                 = "user_name";
  static const _emailKey                = "user_email";
  static const _userIdKey               = "user_id";
  static const _pendingProviderEmailKey = "pending_provider_email"; 

  static Future<void> saveUserData({
    required String token,
    required String role,
    required String name,
    required String email,
    required String userId,
  }) async {
    await _storage.write(key: _tokenKey,  value: token);
    await _storage.write(key: _roleKey,   value: role);
    await _storage.write(key: _nameKey,   value: name);
    await _storage.write(key: _emailKey,  value: email);
    await _storage.write(key: _userIdKey, value: userId);
  }

  static Future<String?> getToken()  async => _storage.read(key: _tokenKey);
  static Future<String?> getRole()   async => _storage.read(key: _roleKey);
  static Future<String?> getName()   async => _storage.read(key: _nameKey);
  static Future<String?> getEmail()  async => _storage.read(key: _emailKey);
  static Future<String?> getUserId() async => _storage.read(key: _userIdKey);


  static Future<void> savePendingProviderEmail(String email) async =>
      _storage.write(key: _pendingProviderEmailKey, value: email);

  static Future<String?> getPendingProviderEmail() async =>
      _storage.read(key: _pendingProviderEmailKey);

  static Future<void> clearPendingProviderEmail() async =>
      _storage.delete(key: _pendingProviderEmailKey);

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<void> clear() async => _storage.deleteAll();
}