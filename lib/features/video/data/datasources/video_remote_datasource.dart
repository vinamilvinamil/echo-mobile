import '../../../../core/network/api_client.dart';

class VideoRemoteDataSource {
  VideoRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> addToLibrary(String url) async =>
      await _client.request('POST', '/v1/user-videos', body: {'url': url}) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getJob(String jobId) async =>
      await _client.request('GET', '/v1/jobs/$jobId') as Map<String, dynamic>;

  Future<void> retryJob(String jobId) => _client.request('POST', '/v1/jobs/$jobId/retry');

  Future<Map<String, dynamic>> addManualTranscript(String userVideoId, String content) async =>
      await _client.request('POST', '/v1/user-videos/$userVideoId/transcript', body: {'content': content}) as Map<String, dynamic>;
}
