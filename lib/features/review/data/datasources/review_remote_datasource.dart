import '../../../../core/network/api_client.dart';

class ReviewRemoteDataSource {
  ReviewRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Map<String, dynamic>> start(String mode, String? categoryId) async =>
      await _client.request('POST', '/v1/reviews/sessions', body: {
        'mode': mode,
        if (categoryId != null) 'category_id': categoryId,
        'limit': 12,
      }) as Map<String, dynamic>;

  Future<Map<String, dynamic>> saveResult(String sessionId, Map<String, dynamic> body) async =>
      await _client.request('POST', '/v1/reviews/sessions/$sessionId/results', body: body) as Map<String, dynamic>;

  Future<Map<String, dynamic>> hint(String sessionId, String itemId, int level) async =>
      await _client.request('POST', '/v1/reviews/sessions/$sessionId/hints',
          body: {'item_id': itemId, 'level': level}) as Map<String, dynamic>;

  Future<Map<String, dynamic>> finish(String sessionId) async =>
      await _client.request('POST', '/v1/reviews/sessions/$sessionId/finish') as Map<String, dynamic>;
}
