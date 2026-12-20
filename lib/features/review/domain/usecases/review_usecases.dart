import '../../../../core/usecase/usecase.dart';
import '../entities/review.dart';
import '../repositories/review_repository.dart';

class StartReviewUseCase extends UseCase<ReviewSession, ({String mode, String? categoryId})> {
  const StartReviewUseCase(this._repo);
  final ReviewRepository _repo;
  @override
  Future<ReviewSession> call(({String mode, String? categoryId}) p) =>
      _repo.start(mode: p.mode, categoryId: p.categoryId);
}

class SaveReviewResultUseCase extends UseCase<ReviewResult, ({String sessionId, String itemId, String? rating, String? typed, String clientId})> {
  const SaveReviewResultUseCase(this._repo);
  final ReviewRepository _repo;
  @override
  Future<ReviewResult> call(({String sessionId, String itemId, String? rating, String? typed, String clientId}) p) =>
      _repo.saveResult(
        sessionId: p.sessionId,
        itemId: p.itemId,
        rating: p.rating,
        typedAnswer: p.typed,
        clientResultId: p.clientId,
      );
}

class GetHintUseCase extends UseCase<String, ({String sessionId, String itemId, int level})> {
  const GetHintUseCase(this._repo);
  final ReviewRepository _repo;
  @override
  Future<String> call(({String sessionId, String itemId, int level}) p) =>
      _repo.hint(sessionId: p.sessionId, itemId: p.itemId, level: p.level);
}

class FinishReviewUseCase extends UseCase<ReviewSummary, String> {
  const FinishReviewUseCase(this._repo);
  final ReviewRepository _repo;
  @override
  Future<ReviewSummary> call(String sessionId) => _repo.finish(sessionId);
}
