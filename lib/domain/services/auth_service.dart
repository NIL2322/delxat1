import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const String _adminPassword = '123456';
  static const String _isLoggedInKey = 'isLoggedIn';

  final FlutterSecureStorage _storage;

  // 确保参数名称正确
  AuthService({required FlutterSecureStorage storage}) : _storage = storage;

  Future<bool> login(String password) async {
    if (password == _adminPassword) {
      await _storage.write(key: _isLoggedInKey, value: 'true');
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    await _storage.delete(key: _isLoggedInKey);
  }

  Future<bool> isLoggedIn() async {
    final value = await _storage.read(key: _isLoggedInKey);
    return value == 'true';
  }
}