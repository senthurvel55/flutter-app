import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:strinkit/core/utils/auth_helper.dart';

class ApiClient {
  static const String baseUrl = "https://app.electromotors.in/api";
  static final storage = FlutterSecureStorage();

  /// Common API request with loader
  static Future<dynamic> request({
    required BuildContext context, // required for loader UI
    required String endpoint,
    required String method,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool auth = false, // if true → token auto attach
    bool showLoader = true, // global loading control
  }) async {
    final url = Uri.parse("$baseUrl$endpoint");

    String? token = auth ? await AuthHelper.getToken() : null;


    final defaultHeaders = {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
      ...?headers,
    };

    http.Response response;

    try {
      if (showLoader) _showLoader(context);

      switch (method.toUpperCase()) {
        case "GET":
          response = await http.get(url, headers: defaultHeaders);
          break;
        case "POST":
          response = await http.post(
            url,
            headers: defaultHeaders,
            body: jsonEncode(body),
          );
          break;
        case "PUT":
          response = await http.put(
            url,
            headers: defaultHeaders,
            body: jsonEncode(body),
          );
          break;
        case "PATCH":
          response = await http.patch(
            url,
            headers: defaultHeaders,
            body: jsonEncode(body),
          );
          break;
        case "DELETE":
          response = await http.delete(url, headers: defaultHeaders);
          break;
        default:
          throw Exception("❌ Invalid request method: $method");
      }

      return _handleResponse(response);
    } catch (e) {
      rethrow;
    } finally {
      if (showLoader) _hideLoader();
    }
  }

  /// Response handler
  static dynamic _handleResponse(http.Response res) {
    try {
        return jsonDecode(res.body);
    } catch (e) {
      return {"status": "FAILURE", "message": "Invalid server response"};
    }
  }

  /// 🔄 Loader Overlay
  static OverlayEntry? _loader;

  static void _showLoader(BuildContext context) {
    if (_loader != null) return;

    _loader = OverlayEntry(
      builder: (_) => Container(
        color: Colors.black38,
        child: const Center(child: CircularProgressIndicator()),
      ),
    );

    Overlay.of(context).insert(_loader!);
  }

  static void _hideLoader() {
    _loader?.remove();
    _loader = null;
  }
}
