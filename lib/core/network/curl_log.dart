import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Bật/tắt in curl. Mặc định bật ở chế độ debug. Tắt bằng: --dart-define=CURL_LOG=false
/// CẢNH BÁO: log có cả access token. Chỉ dùng trên máy phát triển, không bật ở bản phát hành.
const kCurlLog = bool.fromEnvironment('CURL_LOG', defaultValue: true);

String _q(String s) => "'${s.replaceAll("'", "'\\''")}'";

bool get curlLogEnabled => kDebugMode && kCurlLog;

/// In curl của mỗi request (kèm Authorization) ngay khi app gửi đi.
class CurlLogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions o, RequestInterceptorHandler h) {
    if (curlLogEnabled) {
      final b = StringBuffer('curl -X ${o.method} ${_q(o.uri.toString())}');
      o.headers.forEach((k, v) => b.write(' \\\n  -H ${_q('$k: $v')}'));
      final data = o.data;
      if (data is Map || data is List) {
        b.write(' \\\n  -d ${_q(jsonEncode(data))}');
      } else if (data is String) {
        b.write(' \\\n  -d ${_q(data)}');
      }
      debugPrint('\n# ${o.method} ${o.path}\n$b\n');
    }
    h.next(o);
  }
}

/// Ghi curl cho request tải file (không đi qua Dio interceptor).
void logUploadCurl(String url, String filePath, String contentType) {
  if (!curlLogEnabled) return;
  debugPrint('\n# PUT upload\ncurl -X PUT ${_q(url)} \\\n  -H ${_q('Content-Type: $contentType')} \\\n  --data-binary @${_q(filePath)}\n');
}
