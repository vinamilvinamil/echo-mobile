# Echo Mobile (Flutter)

Ứng dụng luyện shadowing tiếng Anh từ video YouTube.
Kiến trúc: **Riverpod** cho state và DI, **Clean Architecture 3 tầng** (presentation, domain, data), **go_router** cho điều hướng.

## Cấu trúc

```
lib/
  core/              ApiClient (Dio), TokenStorage (secure storage), AppException, UseCase
  di/providers.dart  Nối repository, use case, datasource bằng Riverpod providers
  features/<tên>/
    domain/          entities, repositories (interface), usecases. Không phụ thuộc Flutter
    data/            models (JSON), datasources (gọi API), repositories (triển khai)
    presentation/    providers (Riverpod), pages (UI)
  app/               router, shell (khung tab), theme, app.dart
```

Quy tắc phụ thuộc: presentation chỉ gọi use case; use case chỉ biết interface repository;
data triển khai repository và là nơi duy nhất biết đường dẫn API.

Các feature: auth, home, library, video (thêm link, theo dõi xử lý), practice (luyện câu, YouTube, tự dừng, tra từ),
attempt (ghi âm và chấm điểm), progress (tiến độ), vocabulary (từ vựng theo nhóm), review (ôn tập 3 chế độ).

## Chạy lần đầu

1. Cài Flutter 3.22 trở lên.
2. Tạo thư mục platform (project chưa có sẵn android/ và ios/). Lệnh này không ghi đè lib/ và pubspec.yaml:
   ```
   flutter create --platforms=android,ios --project-name echo_mobile .
   ```
3. Thêm quyền micro:
   - **Android** `android/app/src/main/AndroidManifest.xml`, trước thẻ `<application>`:
     ```xml
     <uses-permission android:name="android.permission.INTERNET"/>
     <uses-permission android:name="android.permission.RECORD_AUDIO"/>
     ```
   - **iOS** `ios/Runner/Info.plist`:
     ```xml
     <key>NSMicrophoneUsageDescription</key>
     <string>Ghi âm giọng bạn để chấm điểm phát âm</string>
     ```
     Và trong `ios/Podfile`, bên trong `post_install`, thêm cấu hình `PERMISSION_MICROPHONE=1` cho target `permission_handler` nếu có.
4. Cài thư viện: `flutter pub get`
5. Chạy backend (echo-api), rồi chạy app:
   ```
   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000     # Android emulator
   flutter run --dart-define=API_BASE_URL=http://localhost:3000     # iOS simulator
   ```
   Máy thật: dùng IP LAN của máy chạy backend, ví dụ `http://192.168.1.10:3000`.

## Giới hạn đã biết

- **Upload âm thanh:** backend hiện trả về URL storage giả lập. App vẫn gửi lần ghi để test luồng chấm điểm,
  nhưng file không thực sự được lưu cho đến khi nối object storage thật (S3/R2/GCS).
- **Tra từ:** chưa có API từ điển. Người dùng nhập nghĩa tiếng Việt, từ được lưu vào nhóm đầu tiên (hoặc tạo nhóm "Chung").
- **Chế độ nghe rồi gõ:** backend chưa trả về audio của câu trước khi người dùng trả lời (để không lộ đáp án).
  Hiện nút nghe chỉ đọc câu đầy đủ sau khi trả lời. Cần bổ sung endpoint phát âm đã che từ để làm đúng.
- **Trình phát YouTube:** dùng youtube_player_flutter, cần kết nối mạng và video cho phép nhúng.
