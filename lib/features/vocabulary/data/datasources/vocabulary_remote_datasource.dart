import '../../../../core/network/api_client.dart';

class VocabularyRemoteDataSource {
  VocabularyRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> categories() async =>
      await _client.request('GET', '/v1/vocabulary/categories')
          as Map<String, dynamic>;

  Future<Map<String, dynamic>> createCategory(String name) async =>
      await _client.request('POST', '/v1/vocabulary/categories',
          body: {'name': name}) as Map<String, dynamic>;

  Future<Map<String, dynamic>> items(
          {String? categoryId, String? query}) async =>
      await _client.request('GET', '/v1/vocabulary/items', query: {
        if (categoryId != null) 'category_id': categoryId,
        if (query != null && query.isNotEmpty) 'q': query,
        'limit': 100,
      }) as Map<String, dynamic>;

  Future<Map<String, dynamic>> lookupWord(String word) async =>
      await _client.request(
        'GET',
        '/v1/dictionary/${Uri.encodeComponent(word)}',
      ) as Map<String, dynamic>;

  Future<Map<String, dynamic>> createItem(Map<String, dynamic> body) async =>
      await _client.request('POST', '/v1/vocabulary/items', body: body)
          as Map<String, dynamic>;

  Future<void> deleteItem(String id) =>
      _client.request('DELETE', '/v1/vocabulary/items/$id');
}
