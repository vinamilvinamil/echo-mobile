import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/error/app_exception.dart';
import '../../../di/providers.dart';
import '../domain/usecases/auth_usecases.dart';
import 'session_notifier.dart';

/// Trạng thái form đăng nhập/đăng ký: đang gửi, lỗi (nếu có).
class AuthFormState {
  const AuthFormState({this.submitting = false, this.error});
  final bool submitting;
  final String? error;
}

final authControllerProvider =
    NotifierProvider.autoDispose<AuthController, AuthFormState>(AuthController.new);

class AuthController extends AutoDisposeNotifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  Future<bool> login(String email, String password) async {
    state = const AuthFormState(submitting: true);
    try {
      final user = await ref.read(loginUseCaseProvider)(LoginParams(email, password));
      ref.read(sessionProvider.notifier).signIn(user);
      state = const AuthFormState();
      return true;
    } on AppException catch (e) {
      state = AuthFormState(error: e.message);
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    state = const AuthFormState(submitting: true);
    try {
      final user = await ref.read(registerUseCaseProvider)(RegisterParams(email, password, name));
      ref.read(sessionProvider.notifier).signIn(user);
      state = const AuthFormState();
      return true;
    } on AppException catch (e) {
      state = AuthFormState(error: e.message);
      return false;
    }
  }
}
