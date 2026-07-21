import 'package:api_client/api_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_models/shared_models.dart';

class AuthRepository {
  AuthRepository({required ApiClient apiClient, FlutterSecureStorage? storage})
    : _apiClient = apiClient,
      _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'sanctum_access_token';
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage;

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<AuthSession> login({
    required String email,
    required String password,
    String deviceName = 'customer_app',
  }) async {
    final response = await _apiClient.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
        'device_name': deviceName,
      },
    );
    final session = AuthSession.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
    await _storage.write(key: _tokenKey, value: session.accessToken);
    return session;
  }

  Future<User> me() async {
    final response = await _apiClient.get('/auth/me');
    return User.fromJson(
      Map<String, dynamic>.from((response['data'] as Map)['user'] as Map),
    );
  }

  Future<void> logout() async {
    try {
      await _apiClient.post('/auth/logout');
    } finally {
      await _storage.delete(key: _tokenKey);
    }
  }
}
