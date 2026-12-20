import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);
  final ApiClient _client;

  Future<({UserModel user, String access, String refresh})> login(String email, String password) async {
    final r = await _client.request('POST', '/v1/auth/login',
        isPublic: true, body: {'email': email, 'password': password});
    return _session(r as Map<String, dynamic>);
  }

  Future<({UserModel user, String access, String refresh})> register(
      String email, String password, String name) async {
    final r = await _client.request('POST', '/v1/auth/register',
        isPublic: true, body: {'email': email, 'password': password, 'display_name': name});
    return _session(r as Map<String, dynamic>);
  }

  Future<void> logout(String refresh) =>
      _client.request('POST', '/v1/auth/logout', isPublic: true, body: {'refresh_token': refresh});

  Future<UserModel> me() async => UserModel.fromJson(await _client.request('GET', '/v1/me') as Map<String, dynamic>);

  Future<UserModel> updateMe(Map<String, dynamic> patch) async =>
      UserModel.fromJson(await _client.request('PATCH', '/v1/me', body: patch) as Map<String, dynamic>);

  ({UserModel user, String access, String refresh}) _session(Map<String, dynamic> r) => (
        user: UserModel.fromJson(r['user'] as Map<String, dynamic>),
        access: r['access_token'] as String,
        refresh: r['refresh_token'] as String,
      );
}
