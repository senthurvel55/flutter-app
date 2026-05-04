import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:strinkit/core/utils/storage_service.dart';

class AuthHelper {

  static Future<String?> getToken() async {
    return await StorageService.getToken();
  }

  static Future<Map<String, dynamic>?> decodedToken() async {
    final token = await getToken();

    if (token == null || JwtDecoder.isExpired(token)) return null;

    return JwtDecoder.decode(token);
  }

  static Future<String?> getUserName() async {
    final data = await decodedToken();
    return data?['name'];
  }

  static Future<int?> getUserId() async {
    final data = await decodedToken();
    return data?['loggedInUserId'];
  }

  static Future<String?> getRole() async {
    final data = await decodedToken();
    return data?['role'];
  }
}

