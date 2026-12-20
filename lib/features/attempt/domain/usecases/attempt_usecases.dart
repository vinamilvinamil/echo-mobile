import 'dart:io';
import '../../../../core/usecase/usecase.dart';
import '../entities/attempt.dart';
import '../repositories/attempt_repository.dart';

class SubmitAttemptParams {
  const SubmitAttemptParams(
      {required this.userVideoId,
      required this.sentenceId,
      required this.audio,
      required this.durationMs});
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

class SubmitMobileAttemptParams {
  const SubmitMobileAttemptParams({
    required this.userVideoId,
    required this.sentenceId,
    required this.recognizedText,
    required this.attempt,
  });

  final String userVideoId;
  final String sentenceId;
  final String recognizedText;
  final Attempt attempt;
}

class SubmitMobileAttemptUseCase
    extends UseCase<String, SubmitMobileAttemptParams> {
  const SubmitMobileAttemptUseCase(this._repo);

  final AttemptRepository _repo;

  @override
  Future<String> call(SubmitMobileAttemptParams input) =>
      _repo.submitMobileScore(
        userVideoId: input.userVideoId,
        sentenceId: input.sentenceId,
        recognizedText: input.recognizedText,
        attempt: input.attempt,
      );
}

class GetAttemptUseCase extends UseCase<Attempt, String> {
  const GetAttemptUseCase(this._repo);
  final AttemptRepository _repo;
  @override
  Future<Attempt> call(String attemptId) => _repo.getAttempt(attemptId);
}
