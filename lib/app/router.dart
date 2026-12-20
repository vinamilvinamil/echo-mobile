import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/attempt/domain/entities/attempt.dart';
import '../features/attempt/presentation/compare_page.dart';
import '../features/attempt/presentation/recording_issues_page.dart';
import '../features/attempt/presentation/recording_page.dart';
import '../features/attempt/presentation/score_page.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/onboarding_page.dart';
import '../features/auth/presentation/profile_page.dart';
import '../features/auth/presentation/session_notifier.dart';
import '../features/auth/presentation/signin_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/library/presentation/library_page.dart';
import '../features/practice/presentation/practice_page.dart';
import '../features/progress/presentation/progress_page.dart';
import '../features/review/presentation/listen_type_page.dart';
import '../features/review/presentation/review_done_page.dart';
import '../features/review/presentation/review_mode_page.dart';
import '../features/review/presentation/review_page.dart';
import '../features/review/presentation/type_review_page.dart';
import '../features/video/presentation/add_link_page.dart';
import '../features/video/presentation/processing_page.dart';
import '../features/video/presentation/subtitles_page.dart';
import '../features/vocabulary/presentation/vocabulary_page.dart';

const _publicRoutes = {'/onboarding', '/login', '/signin'};

/// Router đọc trạng thái phiên. Khi phiên đổi, refreshListenable buộc kiểm tra lại.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(sessionProvider, (_, __) => refresh.value++);

  int intQ(GoRouterState s, String k, [int d = 0]) =>
      int.tryParse(s.uri.queryParameters[k] ?? '') ?? d;

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final status = ref.read(sessionProvider).status;
      if (status == SessionStatus.unknown) return null;
      final authed = status == SessionStatus.authenticated;
      final isPublic = _publicRoutes.contains(state.matchedLocation);
      if (!authed && !isPublic) return '/onboarding';
      if (authed && isPublic) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/signin', builder: (_, __) => const SignInPage()),
      GoRoute(path: '/home', builder: (_, __) => const HomePage()),
      GoRoute(path: '/library', builder: (_, __) => const LibraryPage()),
      GoRoute(path: '/progress', builder: (_, __) => const ProgressPage()),
      GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
      GoRoute(path: '/add-link', builder: (_, __) => const AddLinkPage()),
      GoRoute(
        path: '/subtitles/:uvId',
        builder: (_, s) => SubtitlesPage(
            uvId: s.pathParameters['uvId']!,
            jobId: s.uri.queryParameters['job']),
      ),
      GoRoute(
        path: '/processing/:uvId/:jobId',
        builder: (_, s) => ProcessingPage(
            uvId: s.pathParameters['uvId']!, jobId: s.pathParameters['jobId']!),
      ),
      GoRoute(
        path: '/practice/:uvId',
        builder: (_, s) => PracticePage(
            uvId: s.pathParameters['uvId']!,
            initialIndex: int.tryParse(s.uri.queryParameters['idx'] ?? '')),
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
            youtubeVideoId: e['youtubeId'] as String,
            sentenceStartMs: e['startMs'] as int,
            sentenceEndMs: e['endMs'] as int,
          );
        },
      ),
      GoRoute(
        path: '/recording-issues',
        builder: (_, s) => RecordingIssuesPage(
            uvId: s.uri.queryParameters['uv'] ?? '',
            idx: intQ(s, 'idx'),
            total: intQ(s, 'total')),
      ),
      GoRoute(
        path: '/compare/:attemptId',
        builder: (_, s) => ComparePage(
          attemptId: s.pathParameters['attemptId']!,
          uvId: s.uri.queryParameters['uv'] ?? '',
          idx: intQ(s, 'idx'),
          total: intQ(s, 'total'),
          localAttempt: s.extra is Attempt ? s.extra as Attempt : null,
        ),
      ),
      GoRoute(
        path: '/score/:attemptId',
        builder: (_, s) => ScorePage(
          attemptId: s.pathParameters['attemptId']!,
          uvId: s.uri.queryParameters['uv'] ?? '',
          idx: intQ(s, 'idx'),
          total: intQ(s, 'total'),
          localAttempt: s.extra is Attempt ? s.extra as Attempt : null,
        ),
      ),
      GoRoute(path: '/vocabulary', builder: (_, __) => const VocabularyPage()),
      GoRoute(
          path: '/review-mode',
          builder: (_, s) => ReviewModePage(categoryId: s.extra as String?)),
      GoRoute(
          path: '/review/flip',
          builder: (_, s) => ReviewPage(categoryId: s.extra as String?)),
      GoRoute(
          path: '/review/type',
          builder: (_, s) => TypeReviewPage(categoryId: s.extra as String?)),
      GoRoute(
          path: '/review/listen',
          builder: (_, s) => ListenTypePage(categoryId: s.extra as String?)),
      GoRoute(
          path: '/review-done',
          builder: (_, s) =>
              ReviewDonePage(summary: s.extra as Map<String, dynamic>)),
    ],
  );
});
