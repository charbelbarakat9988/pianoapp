import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_store.dart';

class Api {
  static const defaultBaseUrl = 'http://localhost:8081';

  final AuthStore authStore;
  final String baseUrl;

  Api(this.authStore, {String? baseUrl})
      : baseUrl = baseUrl ?? Api.defaultBaseUrl;

  Future<Map<String, dynamic>> post(String path, Map body) async {
    final token = await authStore.getToken();

    final res = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    return _handleResponse(res);
  }

  Future<Map<String, dynamic>> get(String path) async {
    final token = await authStore.getToken();

    final res = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: {
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    return _handleResponse(res);
  }

  Map<String, dynamic> _handleResponse(http.Response res) {
    final text = res.body;

    print("API ${res.request?.method} ${res.request?.url} -> ${res.statusCode}");

    if (res.statusCode == 401) {
      // ✅ token invalid or missing
      throw Exception("Unauthorized. Please login to access quizzes.");
    }

    if (res.statusCode >= 400) {
      try {
        final dataErr = jsonDecode(text);
        throw Exception(dataErr['error'] ?? 'Request failed');
      } catch (_) {
        throw Exception('Request failed (${res.statusCode})');
      }
    }

    final data = jsonDecode(text);
    return Map<String, dynamic>.from(data);
  }
}
