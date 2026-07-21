import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'auth_storage_service.dart';

class ApiClient {
  const ApiClient();

  Uri _uri(String path) {
    final base = ApiConfig.baseUrl.trim();

    if (base.isEmpty) {
      throw const ApiClientException(
        'No s’ha pogut connectar amb Joc Lector. Comprova la connexió i torna-ho a provar.',
      );
    }

    final normalizedBase = base.endsWith('/')
        ? base.substring(0, base.length - 1)
        : base;
    final normalizedPath = path.startsWith('/') ? path : '/$path';

    return Uri.parse('$normalizedBase$normalizedPath');
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic> body = const {},
    bool autenticat = false,
  }) async {
    final headers = await _headers(autenticat: autenticat);
    final response = await http.post(
      _uri(path),
      headers: headers,
      body: jsonEncode(body),
    );

    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    bool autenticat = true,
  }) async {
    final headers = await _headers(autenticat: autenticat);
    headers['Cache-Control'] = 'no-cache, no-store';
    headers['Pragma'] = 'no-cache';
    final uri = _uri(path);
    _logRequest(uri, headers);
    final response = await http.get(uri, headers: headers);

    return _decodeResponse(response);
  }

  Future<Map<String, String>> _headers({required bool autenticat}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (autenticat) {
      final token = await AuthStorageService.carregarToken();

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  void _logRequest(Uri uri, Map<String, String> headers) {
    final authorization = headers['Authorization'] ?? '';
    final token = authorization.startsWith('Bearer ')
        ? authorization.substring(7)
        : '';
    final hint = token.length > 6 ? token.substring(token.length - 6) : token;
    debugPrint(
      '[api] GET $uri auth=${hint.isEmpty ? 'session' : 'token:...$hint'}',
    );
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final rawBody = response.body.trim();
    Map<String, dynamic> decoded;

    try {
      decoded = rawBody.isEmpty ? <String, dynamic>{} : jsonDecode(rawBody);
    } catch (_) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        throw ApiClientException(
          'No s’ha pogut completar l’operació. Torna-ho a provar.',
          statusCode: response.statusCode,
        );
      }

      decoded = <String, dynamic>{};
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      var message =
          'No s’ha pogut connectar amb Joc Lector. Comprova la connexió i torna-ho a provar.';

      if (decoded['message'] is String) {
        message = decoded['message'] as String;
      }

      if (decoded['error'] is Map) {
        final error = Map<String, dynamic>.from(decoded['error'] as Map);
        if (error['message'] is String) {
          message = error['message'] as String;
        }
      }

      throw ApiClientException(message, statusCode: response.statusCode);
    }

    return decoded;
  }
}

class ApiClientException implements Exception {
  const ApiClientException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
