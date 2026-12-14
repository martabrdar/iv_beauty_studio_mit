import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';

/// Greška koju vraća API ili mreža; poruka je spremna za prikaz korisniku.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Tanak omotač oko `http` paketa.
/// Automatski dodaje JWT token u zaglavlje (kao fetchBaseQuery na vebu).
class ApiClient {
  /// Token prijavljenog korisnika; postavlja ga AuthProvider.
  static String? token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<dynamic> get(String path) {
    return _send(() => http.get(_uri(path), headers: _headers));
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) {
    return _send(() => http.post(_uri(path), headers: _headers, body: jsonEncode(body)));
  }

  Future<dynamic> put(String path, [Map<String, dynamic> body = const {}]) {
    return _send(() => http.put(_uri(path), headers: _headers, body: jsonEncode(body)));
  }

  Future<dynamic> delete(String path) {
    return _send(() => http.delete(_uri(path), headers: _headers));
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(ApiConfig.timeout);
      final body = response.body.isEmpty ? null : jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return body;
      }

      final message = body is Map && body['message'] != null
          ? body['message'].toString()
          : 'Greška na serveru (${response.statusCode}).';
      throw ApiException(message, statusCode: response.statusCode);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Nije moguće povezati se sa serverom.');
    }
  }
}
