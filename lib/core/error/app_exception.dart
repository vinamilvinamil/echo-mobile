/// Lỗi từ API theo định dạng { error: { code, message, retryable } }.
class AppException implements Exception {
  const AppException({required this.code, required this.message, this.retryable = false, this.status});
  final String code;
  final String message;
  final bool retryable;
  final int? status;

  @override
  String toString() => 'AppException($code: $message)';
}
