import 'dart:io';
import 'package:dio/dio.dart';
import '../config.dart';
import '../error/app_exception.dart';
import '../storage/token_storage.dart';
import 'curl_log.dart';

/// Gọi HTTP: gắn token, tự làm mới khi 401 (một lần), đổi lỗi thành AppException.
class ApiClient {
  ApiClient(this._tokens, {this.onSessionExpired}) {
    _dio = Dio(BaseOptions(
      baseUrl: kApiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      contentType: Headers.jsonContentType,
    ));
    _dio.interceptors.add(InterceptorsWrapper(onRequest: _onRequest, onError: _onError));
    // Đặt sau _onRequest để curl đã có header Authorization.
    _dio.interceptors.add(CurlLogInterceptor());
  }

  final TokenStorage _tokens;
  final void Function()? onSessionExpired;
  late final Dio _dio;

  Future<void> _onRequest(RequestOptions o, RequestInterceptorHandler h) async {
    if (o.extra['public'] != true) {
      final token = await _tokens.readAccess();
      if (token != null) o.headers['Authorization'] = 'Bearer $token';
    }
    h.next(o);
  }

  Future<void> _onError(DioException err, ErrorInterceptorHandler h) async {
    final req = err.requestOptions;
    if (err.response?.statusCode == 401 && req.extra['public'] != true && req.extra['retried'] != true) {
      if (await _refresh()) {
        req.extra['retried'] = true;
        try {
          return h.resolve(await _dio.fetch<dynamic>(req));
        } on DioException catch (e) {
          return h.next(e);
        }
      }
      onSessionExpired?.call();
    }
    h.next(err);
  }

  Future<bool> _refresh() async {
    final refresh = await _tokens.readRefresh();
    if (refresh == null) return false;
    try {
      final res = await Dio(BaseOptions(baseUrl: kApiBaseUrl))
          .post<Map<String, dynamic>>('/v1/auth/refresh', data: {'refresh_token': refresh});
      final d = res.data!;
      await _tokens.save(access: d['access_token'] as String, refresh: d['refresh_token'] as String);
      return true;
    } catch (_) {
      await _tokens.clear();
      return false;
    }
  }

  Future<dynamic> request(String method, String path,
      {Object? body, Map<String, dynamic>? query, bool isPublic = false}) async {
    try {
      final res = await _dio.request<dynamic>(path,
          data: body,
          queryParameters: query,
          options: Options(method: method, extra: {'public': isPublic}));
      return res.data;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> putFile(String url, File file, String contentType) async {
    logUploadCurl(url, file.path, contentType);
    await Dio().put<void>(url,
        data: file.openRead(),
        options: Options(headers: {'Content-Type': contentType, 'Content-Length': await file.length()}));
  }

  AppException _map(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['error'] is Map) {
      final err = data['error'] as Map;
      return AppException(
        code: (err['code'] ?? 'error').toString(),
        message: (err['message'] ?? 'Có lỗi xảy ra').toString(),
        retryable: err['retryable'] == true,
        status: e.response?.statusCode,
      );
    }
    return AppException(
      code: 'network',
      message: 'Không kết nối được máy chủ. Kiểm tra mạng và thử lại.',
      retryable: true,
      status: e.response?.statusCode,
    );
  }
}
