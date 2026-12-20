import 'dart:io';
import 'package:uuid/uuid.dart';
import '../../domain/entities/attempt.dart';
import '../../domain/repositories/attempt_repository.dart';
import '../datasources/attempt_remote_datasource.dart';
import '../models/attempt_model.dart';

class AttemptRepositoryImpl implements AttemptRepository {
  AttemptRepositoryImpl(this._remote);
  final AttemptRemoteDataSource _remote;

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
      await _remote.uploadFile(ticket['upload_url'] as String, audio, contentType);
    } catch (_) {
      // Storage thật chưa được cấu hình ở backend (đang là URL giả lập). Vẫn tạo lần ghi để test luồng chấm điểm.
    }
    final r = await _remote.create(
      clientAttemptId: Uuid().v4(), // gửi lại cùng id thì backend trả bản ghi cũ, không tạo trùng
      sentenceId: sentenceId,
      userVideoId: userVideoId,
      audioPath: ticket['audio_path'] as String,
      durationMs: durationMs,
    );
    return r['attempt_id'] as String;
  }

  @override
  Future<Attempt> getAttempt(String attemptId) async =>
      AttemptModel.fromJson(await _remote.get(attemptId));
}
