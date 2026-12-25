import '../../../core/network/api_client.dart';

class BackendAuthService {
  BackendAuthService(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    String? name,
  }) async {
    final res = await _client.post('/auth/register', {
      'email': email,
      'password': password,
      'name': name,
    });
    return res['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await _client.post('/auth/login', {
      'email': email,
      'password': password,
    });
    return res['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> me() async {
    final res = await _client.get('/auth/me', auth: true);
    return res['data'] as Map<String, dynamic>;
  }

  Future<void> logout({required String refreshToken}) async {
    await _client.post('/auth/logout', {'refreshToken': refreshToken});
  }
}
