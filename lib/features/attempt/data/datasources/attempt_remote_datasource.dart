import 'dart:io';
import '../../../../core/network/api_client.dart';

class AttemptRemoteDataSource {
  AttemptRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> uploadTicket(String contentType) async =>
      await _client.request('POST', '/v1/attempts/upload-url',
          body: {'content_type': contentType}) as Map<String, dynamic>;

  Future<void> uploadFile(String url, File file, String contentType) =>
      _client.putFile(url, file, contentType);

  Future<Map<String, dynamic>> create({
    required String clientAttemptId,
    required String sentenceId,
    required String userVideoId,
    required String audioPath,
    required int durationMs,
  }) async =>
      await _client.request('POST', '/v1/attempts', body: {
        'client_attempt_id': clientAttemptId,
        'sentence_id': sentenceId,
        'user_video_id': userVideoId,
        'audio_path': audioPath,
        'duration_ms': durationMs,
      }) as Map<String, dynamic>;

  Future<Map<String, dynamic>> createMobileScore({
    required String clientAttemptId,
    required String sentenceId,
    required String userVideoId,
    required String recognizedText,
    required int durationMs,
    required int overall,
    required int pronunciation,
    required int rhythm,
    required int intonation,
    required String confidence,
    required String modelVersion,
    required List<Map<String, dynamic>> words,
  }) async =>
      await _client.request('POST', '/v1/attempts/mobile-score', body: {
        'client_attempt_id': clientAttemptId,
        'sentence_id': sentenceId,
        'user_video_id': userVideoId,
        'recognized_text': recognizedText,
        'duration_ms': durationMs,
        'overall': overall,
        'pronunciation': pronunciation,
        'rhythm': rhythm,
        'intonation': intonation,
        'confidence': confidence,
        'model_version': modelVersion,
        'words': words,
      }) as Map<String, dynamic>;

  Future<Map<String, dynamic>> get(String id) async =>
      await _client.request('GET', '/v1/attempts/$id') as Map<String, dynamic>;
}
