import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

class ApiException implements Exception {
  ApiException(this.status, this.code);
  final int status;
  final String code;
  @override
  String toString() => 'ApiException($status, $code)';
}

/// HTTP client for the Nalira API. Base URL comes from --dart-define=API_URL
/// and defaults to the same origin that served the web build.
class Api {
  Api({String? baseUrl, http.Client? client})
      : baseUrl = (baseUrl ??
                const String.fromEnvironment('API_URL', defaultValue: ''))
            .replaceAll(RegExp(r'/$'), ''),
        _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? token;

  String get _effectiveBase {
    if (baseUrl.isNotEmpty) return baseUrl;
    final origin = Uri.base.origin;
    return origin == 'null' ? 'http://localhost:8787' : origin;
  }

  Map<String, String> get _headers => {
        'content-type': 'application/json',
        if (token != null) 'authorization': 'Bearer $token',
      };

  Json _decode(http.Response res) {
    final body =
        res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body) as Json;
    if (res.statusCode >= 400) {
      throw ApiException(res.statusCode, (body['error'] as String?) ?? 'erro');
    }
    return body;
  }

  Future<Json> get(String path) async => _decode(
      await _client.get(Uri.parse('$_effectiveBase$path'), headers: _headers));

  /// Raw text body (OPML export).
  Future<String> getRaw(String path) async {
    final res = await _client.get(
        Uri.parse('$_effectiveBase$path'), headers: _headers);
    if (res.statusCode >= 400) throw ApiException(res.statusCode, 'erro');
    return res.body;
  }

  Future<Json> post(String path, [Json body = const {}]) async => _decode(
      await _client.post(Uri.parse('$_effectiveBase$path'),
          headers: _headers, body: jsonEncode(body)));

  Future<Json> patch(String path, Json body) async => _decode(await _client
      .patch(Uri.parse('$_effectiveBase$path'),
          headers: _headers, body: jsonEncode(body)));

  Future<Json> put(String path, Json body) async => _decode(await _client
      .put(Uri.parse('$_effectiveBase$path'),
          headers: _headers, body: jsonEncode(body)));

  Future<Json> delete(String path, [Json body = const {}]) async =>
      _decode(await _client.delete(Uri.parse('$_effectiveBase$path'),
          headers: _headers, body: jsonEncode(body)));

  Future<({User user, String token})> register(
      String name, String email, String password, String locale) async {
    final res = await post('/api/auth/register', {
      'name': name, 'email': email, 'password': password, 'locale': locale,
    });
    token = res['token'] as String;
    return (user: User.fromJson(res['user'] as Json), token: token!);
  }

  Future<({User user, String token})> login(String email, String password) async {
    final res = await post('/api/auth/login', {'email': email, 'password': password});
    token = res['token'] as String;
    return (user: User.fromJson(res['user'] as Json), token: token!);
  }

  Future<void> forgot(String email) => post('/api/auth/forgot', {'email': email});

  Future<void> reset(String resetToken, String password) =>
      post('/api/auth/reset', {'token': resetToken, 'password': password});

  Future<void> logout() async {
    try {
      await post('/api/auth/logout');
    } on Exception {
      // Local sign-out still proceeds when the server is unreachable.
    }
    token = null;
  }
}
