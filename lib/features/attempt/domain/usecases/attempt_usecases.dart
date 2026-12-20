import 'dart:io';
import '../../../../core/usecase/usecase.dart';
import '../entities/attempt.dart';
import '../repositories/attempt_repository.dart';

class SubmitAttemptParams {
  const SubmitAttemptParams({required this.userVideoId, required this.sentenceId, required this.audio, required this.durationMs});
  final String userVideoId;
  final String sentenceId;
  final File audio;
  final int durationMs;
}

class SubmitAttemptUseCase extends UseCase<String, SubmitAttemptParams> {
  const SubmitAttemptUseCase(this._repo);
  final AttemptRepository _repo;
  @override
  Future<String> call(SubmitAttemptParams p) => _repo.submit(
        userVideoId: p.userVideoId,
        sentenceId: p.sentenceId,
        audio: p.audio,
        durationMs: p.durationMs,
      );
}

class GetAttemptUseCase extends UseCase<Attempt, String> {
  const GetAttemptUseCase(this._repo);
  final AttemptRepository _repo;
  @override
  Future<Attempt> call(String attemptId) => _repo.getAttempt(attemptId);
}
