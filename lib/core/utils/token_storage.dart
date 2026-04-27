import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _storage = FlutterSecureStorage();

  // المفاتيح الخاصة بتخزين البيانات
  static const _tokenKey = "auth_token";
  static const _roleKey = "user_role";
  static const _nameKey = "user_name";
  static const _emailKey = "user_email";
  static const _userIdKey = "user_id"; // المفتاح الجديد لجلب الـ ID

  /// دالة حفظ بيانات المستخدم عند تسجيل الدخول بنجاح
  static Future<void> saveUserData({
    required String token,
    required String role,
    required String name,
    required String email,
    required String userId, // أضفنا هذا المعامل لربط الطلبات بالمستخدم
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _roleKey, value: role);
    await _storage.write(key: _nameKey, value: name);
    await _storage.write(key: _emailKey, value: email);
    await _storage.write(key: _userIdKey, value: userId);
  }

  // دوال جلب البيانات (Getters)
  static Future<String?> getToken() async => _storage.read(key: _tokenKey);
  static Future<String?> getRole() async => _storage.read(key: _roleKey);
  static Future<String?> getName() async => _storage.read(key: _nameKey);
  static Future<String?> getEmail() async => _storage.read(key: _emailKey);
  
  /// الدالة المطلوبة لعمل الـ Request بنجاح في صفحة الـ Booking
  static Future<String?> getUserId() async => _storage.read(key: _userIdKey);

  /// التحقق من حالة تسجيل الدخول
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// مسح جميع البيانات عند تسجيل الخروج
  static Future<void> clear() async => _storage.deleteAll();
}