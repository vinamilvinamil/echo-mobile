import '../../../../core/network/api_client.dart';

class HomeRemoteDataSource {
  HomeRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> fetchHome() async =>
      await _client.request('GET', '/v1/home') as Map<String, dynamic>;
}
