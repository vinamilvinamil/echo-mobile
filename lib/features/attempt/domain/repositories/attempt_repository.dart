import 'dart:io';
import '../entities/attempt.dart';

abstract interface class AttemptRepository {
  /// Gửi file ghi âm lên storage và tạo lần ghi. Trả về attemptId để theo dõi điểm.
  Future<String> submit({
    required String userVideoId,
    required String sentenceId,
    required File audio,
    required int durationMs,
  });
  Future<Attempt> getAttempt(String attemptId);
}
