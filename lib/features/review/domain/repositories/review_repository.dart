import '../entities/review.dart';

abstract interface class ReviewRepository {
  Future<ReviewSession> start({required String mode, String? categoryId});
  Future<ReviewResult> saveResult({
    required String sessionId,
    required String itemId,
    String? rating,
    String? typedAnswer,
    int hintsUsed = 0,
    required String clientResultId,
  });
  Future<String> hint({required String sessionId, required String itemId, required int level});
  Future<ReviewSummary> finish(String sessionId);
}
