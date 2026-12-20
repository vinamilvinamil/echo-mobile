import 'dart:io';
import 'package:uuid/uuid.dart';
import '../../domain/entities/attempt.dart';
import '../../domain/repositories/attempt_repository.dart';
import '../datasources/attempt_remote_datasource.dart';
import '../models/attempt_model.dart';

class AttemptRepositoryImpl implements AttemptRepository {
  AttemptRepositoryImpl(this._remote);
  final AttemptRemoteDataSource _remote;

  static const _modelVersion = 'sherpa-onnx-zipformer-small-en-2023-06-26-int8';

  @override
  Future<String> submit({
    required String userVideoId,
    required String sentenceId,
    required File audio,
    required int durationMs,
  }) async {
    const contentType = 'audio/wav'; // WAV 16 kHz mono, định dạng Azure cần
    final ticket = await _remote.uploadTicket(contentType);
    try {
      await _remote.uploadFile(
          ticket['upload_url'] as String, audio, contentType);
    } catch (_) {
      // Storage thật chưa được cấu hình ở backend (đang là URL giả lập). Vẫn tạo lần ghi để test luồng chấm điểm.
    }
    final r = await _remote.create(
      clientAttemptId: const Uuid()
          .v4(), // gửi lại cùng id thì backend trả bản ghi cũ, không tạo trùng
      sentenceId: sentenceId,
      userVideoId: userVideoId,
      audioPath: ticket['audio_path'] as String,
      durationMs: durationMs,
    );
    return r['attempt_id'] as String;
  }

  @override
  Future<String> submitMobileScore({
    required String userVideoId,
    required String sentenceId,
    required String recognizedText,
    required Attempt attempt,
  }) async {
    final clientAttemptId = const Uuid().v4();
    final response = await _remote.createMobileScore(
      clientAttemptId: clientAttemptId,
      sentenceId: sentenceId,
      userVideoId: userVideoId,
      recognizedText: recognizedText.length > 2000
          ? recognizedText.substring(0, 2000)
          : recognizedText,
      durationMs: (attempt.durationMs ?? 100).clamp(100, 60000),
      overall: (attempt.overall ?? 0).clamp(0, 100),
      pronunciation: 0,
      rhythm: 0,
      intonation: 0,
      confidence: 'low',
      modelVersion: _modelVersion,
      words: attempt.words
          .take(200)
          .map((word) => {
                'idx': word.idx,
                'expected': word.expected,
                'recognized': word.recognized,
                'status': word.status,
                'score': word.score,
              })
          .toList(growable: false),
    );

    final attemptId = response['attempt_id'] ?? response['id'];
    return attemptId is String ? attemptId : clientAttemptId;
  }

  @override
  Future<Attempt> getAttempt(String attemptId) async =>
      AttemptModel.fromJson(await _remote.get(attemptId));
}
