import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class AuthValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class _SecureAuthValueStore implements AuthValueStore {
  _SecureAuthValueStore(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

abstract interface class AuthApiClient {
  Future<String?> login(String id, String password);
  Future<String?> currentUser(String token);
  Future<void> logout(String token);
  Future<String?> changePassword(
    String token,
    String currentPassword,
    String newPassword,
  );
}

class AuthApiException implements Exception {
  const AuthApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class HttpAuthApiClient implements AuthApiClient {
  HttpAuthApiClient({HttpClient? client, String? baseUrl})
    : _client = client ?? HttpClient(),
      _baseUrl = (baseUrl ?? const String.fromEnvironment(
        'AUTH_API_BASE_URL',
        defaultValue: 'http://10.0.2.2:8765',
      )).replaceAll(RegExp(r'/$'), '');

  final HttpClient _client;
  final String _baseUrl;

  @override
  Future<String?> login(String id, String password) async {
    final result = await _request(
      'POST',
      '/api/login',
      body: {'id': id, 'password': password},
    );
    if (result.statusCode == HttpStatus.ok) {
      return result.json['token'] as String?;
    }
    if (result.statusCode == HttpStatus.badRequest ||
        result.statusCode == HttpStatus.unauthorized) {
      throw AuthApiException(
        result.json['error'] as String? ??
            'Server menolak login (HTTP ${result.statusCode}).',
      );
    }
    throw AuthApiException(
      'Server login memberi respons HTTP ${result.statusCode}.',
    );
  }

  @override
  Future<String?> currentUser(String token) async {
    final result = await _request('GET', '/api/me', token: token);
    return result.statusCode == HttpStatus.ok
        ? result.json['id'] as String?
        : null;
  }

  @override
  Future<void> logout(String token) async {
    await _request('POST', '/api/logout', token: token);
  }

  @override
  Future<String?> changePassword(
    String token,
    String currentPassword,
    String newPassword,
  ) async {
    final result = await _request(
      'POST',
      '/api/change-password',
      token: token,
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
    if (result.statusCode == HttpStatus.ok) return null;
    return result.json['error'] as String? ?? 'Kata sandi gagal diperbarui.';
  }

  Future<_ApiResponse> _request(
    String method,
    String path, {
    String? token,
    Map<String, String>? body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final request = await _client.openUrl(method, uri).timeout(
      const Duration(seconds: 10),
    );
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (body != null) {
      final encodedBody = jsonEncode(body);
      request.headers.contentType = ContentType.json;
      // The stdlib backend reads Content-Length. Set it explicitly so the
      // request is not sent with chunked transfer encoding and rejected 400.
      request.contentLength = utf8.encode(encodedBody).length;
      request.write(encodedBody);
    }
    final response = await request.close().timeout(const Duration(seconds: 10));
    final text = await response.transform(utf8.decoder).join();
    Map<String, dynamic> json = const {};
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) json = decoded;
    } on FormatException {
      // Treat invalid server responses as an unavailable login response.
    }
    return _ApiResponse(response.statusCode, json);
  }
}

class _ApiResponse {
  const _ApiResponse(this.statusCode, this.json);

  final int statusCode;
  final Map<String, dynamic> json;
}

class LocalAuthService {
  LocalAuthService({AuthValueStore? store, AuthApiClient? api})
    : _store = store ?? _SecureAuthValueStore(const FlutterSecureStorage()),
      _api = api ?? HttpAuthApiClient();

  static const _tokenKey = 'saring_api_session_token';

  final AuthValueStore _store;
  final AuthApiClient _api;

  Future<String?> restoreSession() async {
    final token = await _store.read(_tokenKey);
    if (token == null) return null;
    try {
      final id = await _api.currentUser(token);
      if (id != null) return id;
    } on SocketException {
      // Keep the token so the user can retry when the API is reachable.
      rethrow;
    }
    await _store.delete(_tokenKey);
    return null;
  }

  Future<String?> signIn({required String id, required String password}) async {
    final token = await _api.login(id.trim(), password);
    if (token == null) return null;
    await _store.write(_tokenKey, token);
    return await _api.currentUser(token) ?? id.trim();
  }

  Future<void> signOut() async {
    final token = await _store.read(_tokenKey);
    if (token == null) return;
    try {
      await _api.logout(token);
    } finally {
      await _store.delete(_tokenKey);
    }
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await _store.read(_tokenKey);
    if (token == null) return 'Sesi sudah berakhir. Silakan masuk kembali.';
    final error = await _api.changePassword(
      token,
      currentPassword,
      newPassword,
    );
    if (error == null) await _store.delete(_tokenKey);
    return error;
  }
}
