import '../../../../core/network/api_client.dart';

class PracticeRemoteDataSource {
  PracticeRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> userVideo(String id) async =>
      await _client.request('GET', '/v1/user-videos/$id') as Map<String, dynamic>;

  Future<Map<String, dynamic>> sentences(String id) async =>
      await _client.request('GET', '/v1/user-videos/$id/sentences', query: {'from_idx': 0, 'limit': 100})
          as Map<String, dynamic>;

  Future<void> patchProgress(String id, {required int lastIdx, required int progressPct}) =>
      _client.request('PATCH', '/v1/user-videos/$id/progress',
          body: {'last_idx': lastIdx, 'progress_pct': progressPct});
}
