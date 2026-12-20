import '../../../../core/usecase/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  const LoginParams(this.email, this.password);
  final String email;
  final String password;
}

class LoginUseCase extends UseCase<User, LoginParams> {
  const LoginUseCase(this._repo);
  final AuthRepository _repo;
  @override
  Future<User> call(LoginParams p) => _repo.login(email: p.email, password: p.password);
}

class RegisterParams {
  const RegisterParams(this.email, this.password, this.displayName);
  final String email;
  final String password;
  final String displayName;
}

class RegisterUseCase extends UseCase<User, RegisterParams> {
  const RegisterUseCase(this._repo);
  final AuthRepository _repo;
  @override
  Future<User> call(RegisterParams p) =>
      _repo.register(email: p.email, password: p.password, displayName: p.displayName);
}

class LogoutUseCase extends UseCase<void, NoParams> {
  const LogoutUseCase(this._repo);
  final AuthRepository _repo;
  @override
  Future<void> call(NoParams _) => _repo.logout();
}

class HasSessionUseCase extends UseCase<bool, NoParams> {
  const HasSessionUseCase(this._repo);
  final AuthRepository _repo;
  @override
  Future<bool> call(NoParams _) => _repo.hasSession();
}
