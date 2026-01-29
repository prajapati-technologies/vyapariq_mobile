import 'dart:convert';

import 'package:http/http.dart' as http;

import '../app_config.dart';
import 'auth_store.dart';

class ApiClient {
  ApiClient({required this.auth});

  final AuthStore auth;

  Map<String, String> _headers({bool jsonBody = true}) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };

    if (jsonBody) {
      headers['Content-Type'] = 'application/json';
    }

    final token = auth.token;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final res = await http.post(
      AppConfig.apiUri(path),
      headers: _headers(),
      body: jsonEncode(body ?? <String, dynamic>{}),
    );

    return _decodeJson(res);
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    final res = await http.get(
      AppConfig.apiUri(path),
      headers: _headers(jsonBody: false),
    );

    return _decodeJson(res);
  }

  Future<void> logout() async {
    // Best-effort: if it fails, we still clear local token.
    await http.post(
      AppConfig.apiUri('/api/auth/logout'),
      headers: _headers(),
      body: jsonEncode(<String, dynamic>{}),
    );
  }

  Map<String, dynamic> _decodeJson(http.Response res) {
    final status = res.statusCode;
    final raw = res.body;
    dynamic decoded;
    try {
      decoded = raw.isEmpty ? <String, dynamic>{} : jsonDecode(raw);
    } catch (_) {
      throw ApiException(
        statusCode: status,
        message: 'Invalid JSON response',
        rawBody: raw,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw ApiException(
        statusCode: status,
        message: 'Unexpected response shape',
        rawBody: raw,
      );
    }

    if (status >= 200 && status < 300) return decoded;

    throw ApiException(
      statusCode: status,
      message: decoded['message']?.toString() ?? 'Request failed',
      rawBody: raw,
    );
  }
}

class ApiException implements Exception {
  ApiException({
    required this.statusCode,
    required this.message,
    required this.rawBody,
  });

  final int statusCode;
  final String message;
  final String rawBody;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

