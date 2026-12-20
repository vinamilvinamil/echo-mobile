import '../../domain/entities/review.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/review_remote_datasource.dart';
import '../models/review_model.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  ReviewRepositoryImpl(this._remote);
  final ReviewRemoteDataSource _remote;

  @override
  Future<ReviewSession> start({required String mode, String? categoryId}) async =>
      ReviewModel.session(await _remote.start(mode, categoryId));

  @override
  Future<ReviewResult> saveResult({
    required String sessionId,
    required String itemId,
    String? rating,
    String? typedAnswer,
    int hintsUsed = 0,
    required String clientResultId,
  }) async =>
      ReviewModel.result(await _remote.saveResult(sessionId, {
        'item_id': itemId,
        if (rating != null) 'rating': rating,
        if (typedAnswer != null) 'typed_answer': typedAnswer,
        'hints_used': hintsUsed,
        'client_result_id': clientResultId,
      }));

  @override
  Future<String> hint({required String sessionId, required String itemId, required int level}) async =>
      (await _remote.hint(sessionId, itemId, level))['hint'] as String;

  @override
  Future<ReviewSummary> finish(String sessionId) async =>
      ReviewModel.summary(await _remote.finish(sessionId));
}
