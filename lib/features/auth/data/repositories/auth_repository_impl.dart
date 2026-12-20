import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._tokens);
  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;

  @override
  Future<bool> hasSession() async => (await _tokens.readAccess()) != null;

  @override
  Future<User> login({required String email, required String password}) async {
    final s = await _remote.login(email, password);
    await _tokens.save(access: s.access, refresh: s.refresh);
    return s.user;
  }

  @override
  Future<User> register({required String email, required String password, required String displayName}) async {
    final s = await _remote.register(email, password, displayName);
    await _tokens.save(access: s.access, refresh: s.refresh);
    return s.user;
  }

  @override
  Future<User> me() => _remote.me();

  @override
  Future<User> updateMe(Map<String, dynamic> patch) => _remote.updateMe(patch);

  @override
  Future<void> logout() async {
    final refresh = await _tokens.readRefresh();
    if (refresh != null) {
      try {
        await _remote.logout(refresh);
      } catch (_) {
        // Lỗi mạng khi đăng xuất không chặn việc xóa token trên máy.
      }
    }
    await _tokens.clear();
  }
}
