import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/profile_page.dart';
import '../features/auth/presentation/session_notifier.dart';
import '../features/home/presentation/home_page.dart';
import '../features/library/presentation/library_page.dart';
import '../features/attempt/presentation/recording_page.dart';
import '../features/attempt/presentation/score_page.dart';
import '../features/practice/presentation/practice_page.dart';
import '../features/progress/presentation/progress_page.dart';
import '../features/review/presentation/review_done_page.dart';
import '../features/review/presentation/review_mode_page.dart';
import '../features/review/presentation/review_page.dart';
import '../features/vocabulary/presentation/vocabulary_page.dart';
import '../features/video/presentation/add_link_page.dart';
import '../features/video/presentation/processing_page.dart';
import 'shell_page.dart';

/// Router chỉ đọc trạng thái phiên. Khi phiên đổi, refreshListenable buộc kiểm tra lại đường dẫn.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(sessionProvider, (_, __) => refresh.value++);

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final status = ref.read(sessionProvider).status;
      if (status == SessionStatus.unknown) return null;
      final authed = status == SessionStatus.authenticated;
      final onLogin = state.matchedLocation == '/login';
      if (!authed && !onLogin) return '/login';
      if (authed && onLogin) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellPage(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, __) => const HomePage())]),
          StatefulShellBranch(routes: [GoRoute(path: '/library', builder: (_, __) => const LibraryPage())]),
          StatefulShellBranch(routes: [GoRoute(path: '/progress', builder: (_, __) => const ProgressPage())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, __) => const ProfilePage())]),
        ],
      ),
      GoRoute(path: '/add-link', builder: (_, __) => const AddLinkPage()),
      GoRoute(
        path: '/processing/:uvId/:jobId',
        builder: (_, s) => ProcessingPage(uvId: s.pathParameters['uvId']!, jobId: s.pathParameters['jobId']!),
      ),
      GoRoute(
        path: '/practice/:uvId',
        builder: (_, s) => PracticePage(
          uvId: s.pathParameters['uvId']!,
          initialIndex: int.tryParse(s.uri.queryParameters['idx'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/record',
        builder: (_, s) {
          final e = s.extra as Map<String, dynamic>;
          return RecordingPage(
            userVideoId: e['uvId'] as String,
            sentenceId: e['sentenceId'] as String,
            sentenceText: e['text'] as String,
            idx: e['idx'] as int,
            total: e['total'] as int,
          );
        },
      ),
      GoRoute(
        path: '/score/:attemptId',
        builder: (_, s) => ScorePage(
          attemptId: s.pathParameters['attemptId']!,
          uvId: s.uri.queryParameters['uv'] ?? '',
          idx: int.tryParse(s.uri.queryParameters['idx'] ?? '') ?? 0,
          total: int.tryParse(s.uri.queryParameters['total'] ?? '') ?? 0,
        ),
      ),
      GoRoute(path: '/vocabulary', builder: (_, __) => const VocabularyPage()),
      GoRoute(
        path: '/review-mode',
        builder: (_, s) => ReviewModePage(categoryId: s.extra as String?),
      ),
      GoRoute(
        path: '/review',
        builder: (_, s) {
          final e = (s.extra as Map<String, dynamic>?) ?? const {};
          return ReviewPage(mode: (e['mode'] ?? 'flip') as String, categoryId: e['categoryId'] as String?);
        },
      ),
      GoRoute(
        path: '/review-done',
        builder: (_, s) => ReviewDonePage(summary: s.extra as Map<String, dynamic>),
      ),
    ],
  );
});
