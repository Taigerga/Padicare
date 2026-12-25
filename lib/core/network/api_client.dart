import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthSessionStore {
  AuthSessionStore(this._prefs);
  final SharedPreferences _prefs;
  static const _access = 'auth_access_token';
  static const _refresh = 'auth_refresh_token';
  static const _email = 'auth_email';
  static const _name = 'auth_name';
  static const _role = 'auth_role';

  String? get accessToken => _prefs.getString(_access);
  String? get refreshToken => _prefs.getString(_refresh);

  Map<String, dynamic>? _jwtPayload(String? token) {
    if (token == null || token.isEmpty) return null;
    final parts = token.split('.');
    if (parts.length < 2) return null;
    try {
      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final json = jsonDecode(decoded);
      return json is Map<String, dynamic> ? json : null;
    } catch (_) {
      return null;
    }
  }

  bool get isLoggedIn => accessToken?.isNotEmpty ?? false;

  String? get email =>
      _prefs.getString(_email) ?? _jwtPayload(accessToken)?['email'] as String?;

  String? get name => _prefs.getString(_name);

  String? get role =>
      _prefs.getString(_role) ?? _jwtPayload(accessToken)?['role'] as String?;

  Future<void> save({
    required String accessToken,
    required String refreshToken,
    String? email,
    String? name,
    String? role,
  }) async {
    await _prefs.setString(_access, accessToken);
    await _prefs.setString(_refresh, refreshToken);
    if (email != null) await _prefs.setString(_email, email);
    if (name != null && name.isNotEmpty) {
      await _prefs.setString(_name, name);
    } else {
      await _prefs.remove(_name);
    }
    if (role != null) await _prefs.setString(_role, role);
  }

  Future<void> clear() async {
    await _prefs.remove(_access);
    await _prefs.remove(_refresh);
    await _prefs.remove(_email);
    await _prefs.remove(_name);
    await _prefs.remove(_role);
  }
}

class ApiClient {
  ApiClient({required this.baseUrl, required this.session});
  final String baseUrl;
  final AuthSessionStore session;

  Uri _uri(String path) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$base$path');
  }

  Map<String, String> _headers({bool auth = false, String? accessToken}) => {
    'Content-Type': 'application/json',
    if (auth && (accessToken ?? session.accessToken) != null)
      'Authorization': 'Bearer ${accessToken ?? session.accessToken}',
  };

  Map<String, dynamic> _decodeBody(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {'message': decoded.toString()};
    } catch (_) {
      return {'message': body.isEmpty ? 'Respons server tidak valid.' : body};
    }
  }

  String _errorMessage(Map<String, dynamic> data, String fallback) {
    final message = data['message'];
    if (message is List) return message.join(', ');
    if (message is String && message.isNotEmpty) return message;
    return fallback;
  }

  bool _isUnauthorized(int statusCode, Map<String, dynamic> data) {
    if (statusCode == 401) return true;
    final msg = _errorMessage(data, '').toLowerCase();
    return statusCode == 403 && msg.contains('unauthorized');
  }

  Future<bool> _tryRefreshToken() async {
    final refreshToken = session.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return false;
    try {
      final res = await http.post(
        _uri('/auth/refresh'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken}),
      );
      final data = _decodeBody(res.body);
      if (res.statusCode >= 400) return false;
      final payload = data['data'] as Map<String, dynamic>?;
      final access = payload?['accessToken'] as String?;
      final refresh = payload?['refreshToken'] as String?;
      if (access == null || refresh == null) return false;
      final user = payload?['user'] as Map<String, dynamic>?;
      await session.save(
        accessToken: access,
        refreshToken: refresh,
        email: user?['email'] as String? ?? session.email,
        name: user?['name'] as String? ?? session.name,
        role: user?['role'] as String? ?? session.role,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    bool auth = false,
    bool retried = false,
  }) async {
    final res = await http.post(
      _uri(path),
      headers: _headers(auth: auth),
      body: jsonEncode(body),
    );
    final data = _decodeBody(res.body);
    if (_isUnauthorized(res.statusCode, data) && auth && !retried) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        return post(path, body, auth: auth, retried: true);
      }
      await session.clear();
      throw Exception('Sesi login kedaluwarsa. Silakan login ulang.');
    }
    if (res.statusCode >= 400) {
      throw Exception(_errorMessage(data, 'Request gagal (${res.statusCode})'));
    }
    return data;
  }

  Future<Map<String, dynamic>> get(
    String path, {
    bool auth = false,
    bool retried = false,
  }) async {
    final res = await http.get(_uri(path), headers: _headers(auth: auth));
    final data = _decodeBody(res.body);
    if (_isUnauthorized(res.statusCode, data) && auth && !retried) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        return get(path, auth: auth, retried: true);
      }
      await session.clear();
      throw Exception('Sesi login kedaluwarsa. Silakan login ulang.');
    }
    if (res.statusCode >= 400) {
      throw Exception(_errorMessage(data, 'Request gagal (${res.statusCode})'));
    }
    return data;
  }

  Future<Map<String, dynamic>> uploadFile(
    String path, {
    required File file,
    String field = 'file',
    bool auth = false,
    bool retried = false,
  }) async {
    final req = http.MultipartRequest('POST', _uri(path));
    if (auth && session.accessToken != null) {
      req.headers['Authorization'] = 'Bearer ${session.accessToken}';
    }
    req.files.add(await http.MultipartFile.fromPath(field, file.path));
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    final data = _decodeBody(res.body);
    if (_isUnauthorized(res.statusCode, data) && auth && !retried) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        return uploadFile(
          path,
          file: file,
          field: field,
          auth: auth,
          retried: true,
        );
      }
      await session.clear();
      throw Exception('Sesi login kedaluwarsa. Silakan login ulang.');
    }
    if (res.statusCode >= 400) {
      throw Exception(_errorMessage(data, 'Upload gagal (${res.statusCode})'));
    }
    return data;
  }
}
