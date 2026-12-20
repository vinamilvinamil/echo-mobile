import '../../../../core/network/api_client.dart';

class ProgressRemoteDataSource {
  ProgressRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> summary(int rangeDays) async =>
      await _client.request('GET', '/v1/progress/summary', query: {'range': rangeDays}) as Map<String, dynamic>;
}
