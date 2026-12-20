/// Đổi bằng: flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
/// 10.0.2.2 trỏ tới máy tính khi chạy trên Android emulator. iOS simulator dùng http://localhost:3000.
const String kApiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:3000');
