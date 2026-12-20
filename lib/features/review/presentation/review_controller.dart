import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../di/providers.dart';
import '../domain/entities/review.dart';

/// Ba chế độ ôn: flip (lật thẻ), type (gõ từ), listen_type (nghe rồi gõ).
enum ReviewPhase { loading, answering, revealed, finished, error }

class ReviewState {
  const ReviewState({
    this.phase = ReviewPhase.loading,
    this.mode = 'flip',
    this.session,
    this.index = 0,
    this.result,
    this.hint,
    this.error,
  });
  final ReviewPhase phase;
  final String mode;
  final ReviewSession? session;
  final int index;
  final ReviewResult? result;
  final String? hint;
  final String? error;

  ReviewCard? get card => session == null || session!.cards.isEmpty ? null : session!.cards[index];
  int get total => session?.cards.length ?? 0;
  ReviewState copyWith({
    ReviewPhase? phase,
    ReviewSession? session,
    int? index,
    ReviewResult? result,
    String? hint,
    String? error,
    bool clearResult = false,
    bool clearHint = false,
  }) =>
      ReviewState(
        phase: phase ?? this.phase,
        mode: mode,
        session: session ?? this.session,
        index: index ?? this.index,
        result: clearResult ? null : (result ?? this.result),
        hint: clearHint ? null : (hint ?? this.hint),
        error: error,
      );
}

final reviewControllerProvider =
    NotifierProvider.autoDispose<ReviewController, ReviewState>(ReviewController.new);

class ReviewController extends AutoDisposeNotifier<ReviewState> {
  // Đếm đánh giá ở phía client để hiển thị nhanh; tổng kết chính thức lấy từ /finish.
  final _uuid = Uuid();

  @override
  ReviewState build() => const ReviewState();

  Future<void> start({required String mode, String? categoryId}) async {
    state = ReviewState(mode: mode);
    try {
      final s = await ref.read(startReviewUseCaseProvider)((mode: mode, categoryId: categoryId));
      if (s.cards.isEmpty) {
        state = ReviewState(mode: mode, phase: ReviewPhase.error, error: 'Chưa có từ để ôn');
        return;
      }
      state = ReviewState(mode: mode, phase: ReviewPhase.answering, session: s);
    } catch (e) {
      state = ReviewState(mode: mode, phase: ReviewPhase.error, error: '$e');
    }
  }

  /// Chế độ lật thẻ: lật để xem đáp án, rồi tự chấm (rating).
  void reveal() {
    if (state.phase == ReviewPhase.answering) state = state.copyWith(phase: ReviewPhase.revealed);
  }

  Future<void> rate(String rating) => _save(rating: rating);

  /// Chế độ gõ từ và nghe rồi gõ: chấm theo nội dung gõ vào.
  Future<void> submitTyped(String text) => _save(typed: text);

  Future<void> hint() async {
    final s = state.session;
    final c = state.card;
    if (s == null || c == null) return;
    final level = state.hint == null ? 1 : 2;
    final h = await ref.read(getHintUseCaseProvider)((sessionId: s.sessionId, itemId: c.itemId, level: level));
    state = state.copyWith(hint: h);
  }

  Future<void> _save({String? rating, String? typed}) async {
    final s = state.session;
    final c = state.card;
    if (s == null || c == null) return;
    final r = await ref.read(saveReviewResultUseCaseProvider)((
      sessionId: s.sessionId,
      itemId: c.itemId,
      rating: rating,
      typed: typed,
      clientId: _uuid.v4(),
    ));
    state = state.copyWith(phase: ReviewPhase.revealed, result: r);
  }

  /// Sang thẻ tiếp theo; thẻ cuối thì kết thúc và trả về tổng kết.
  Future<ReviewSummary?> next() async {
    final s = state.session;
    if (s == null) return null;
    if (state.index + 1 < s.cards.length) {
      state = state.copyWith(phase: ReviewPhase.answering, index: state.index + 1, clearResult: true, clearHint: true);
      return null;
    }
    final summary = await ref.read(finishReviewUseCaseProvider)(s.sessionId);
    state = state.copyWith(phase: ReviewPhase.finished);
    return summary;
  }
}
