import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/usecase/usecase.dart';
import '../../../di/providers.dart';
import '../domain/entities/user.dart';

/// Trạng thái phiên đăng nhập. Router đọc trạng thái này để quyết định màn hình.
class SessionState extends Equatable {
  const SessionState({this.status = SessionStatus.unknown, this.user});
  final SessionStatus status;
  final User? user;

  @override
  List<Object?> get props => [status, user];
}

enum SessionStatus { unknown, authenticated, unauthenticated }

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState();

  /// Gọi một lần khi app khởi động để biết đã có token trên máy hay chưa.
  Future<void> restore() async {
    final has = await ref.read(hasSessionUseCaseProvider)(const NoParams());
    state = SessionState(status: has ? SessionStatus.authenticated : SessionStatus.unauthenticated);
  }

  void signIn(User user) => state = SessionState(status: SessionStatus.authenticated, user: user);

  void expire() => state = const SessionState(status: SessionStatus.unauthenticated);

  Future<void> logout() async {
    await ref.read(logoutUseCaseProvider)(const NoParams());
    state = const SessionState(status: SessionStatus.unauthenticated);
  }
}
