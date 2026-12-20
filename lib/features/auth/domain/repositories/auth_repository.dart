import '../entities/user.dart';

abstract interface class AuthRepository {
  Future<bool> hasSession();
  Future<User> login({required String email, required String password});
  Future<User> register({required String email, required String password, required String displayName});
  Future<User> me();
  Future<User> updateMe(Map<String, dynamic> patch);
  Future<void> logout();
}
