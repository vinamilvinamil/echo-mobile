import '../../../../core/network/api_client.dart';

class LibraryRemoteDataSource {
  LibraryRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> fetch({required int limit, required int offset}) async =>
      await _client.request('GET', '/v1/user-videos', query: {'limit': limit, 'offset': offset})
          as Map<String, dynamic>;
}
