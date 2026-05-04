import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static final FlutterSecureStorage _storage = FlutterSecureStorage();

  // Save token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: "auth_token", value: token);
  }

  // Read token
  static Future<String?> getToken() async {
    return await _storage.read(key: "auth_token");
  }

  // Delete token
  static Future<void> deleteToken() async {
    await _storage.delete(key: "auth_token");
  }

  // Clear all storage (optional)
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
