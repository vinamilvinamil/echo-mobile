# Echo Mobile (Flutter)

Ứng dụng luyện shadowing tiếng Anh. Riverpod + Clean Architecture 3 tầng (presentation, domain, data), go_router.
Giao diện bám theo canvas thiết kế "Echo design" (22 màn).

## Cấu trúc

```
lib/
  ui/                 tokens.dart (màu, bóng, bo góc lấy từ thiết kế), widgets.dart (khung màn, thanh tab nổi,
                      tiêu đề, thẻ, nút, điều khiển, vòng tiến độ, danh sách)
  core/               ApiClient (Dio), TokenStorage (secure storage), AppException, UseCase
  di/providers.dart   nối repository, use case, datasource
  app/                router (đúng luồng 22 màn), theme, app.dart
  features/<tên>/
    domain/ data/ presentation/
```

## 22 màn và nguồn dữ liệu

| Màn | Route | Dữ liệu |
|---|---|---|
| Onboarding | /onboarding | chỉ giao diện |
| Đăng nhập (giới thiệu) | /login | chỉ giao diện |
| Đăng nhập email | /signin | API auth |
| Hôm nay | /home | API /v1/home |
| Thư viện | /library | API /v1/user-videos, số từ từ vocabulary |
| Thêm bài mới | /add-link | API /v1/user-videos |
| Phụ đề (không có phụ đề) | /subtitles/:uv | API job retry, dán SRT |
| Chuẩn bị bài | /processing/:uv/:job | API /v1/jobs |
| Luyện shadowing | /practice/:uv | API bài học, YouTube player thật |
| Tra từ | bảng dưới trong Luyện | lưu từ qua API vocabulary |
| Ghi âm | /record | API attempts (upload + tạo lần ghi) |
| Lỗi ghi âm | /recording-issues | giao diện (3 trạng thái) |
| So sánh | /compare/:id | API attempts |
| Chi tiết điểm | /score/:id | API attempts (polling) |
| Tiến độ | /progress | API /v1/progress/summary |
| Hồ sơ | /profile | API /v1/me (qua session) |
| Từ vựng | /vocabulary | API vocabulary |
| Cách ôn | /review-mode | giao diện |
| Ôn thẻ lật | /review/flip | API reviews |
| Gõ từ | /review/type | API reviews |
| Nghe rồi gõ | /review/listen | API reviews (chưa có audio) |
| Kết quả ôn tập | /review-done | API reviews finish |

## Chạy lần đầu

1. Cài Flutter 3.22 trở lên.
2. Tạo thư mục platform (project chưa có android/ và ios/):
   `flutter create --platforms=android,ios --project-name echo_mobile .`
3. Quyền micro:
   - Android `AndroidManifest.xml`: `INTERNET`, `RECORD_AUDIO`.
   - iOS `Info.plist`: `NSMicrophoneUsageDescription`.
4. `flutter pub get`
5. Chạy backend (echo-api), rồi:
   `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000` (Android emulator)
   `flutter run --dart-define=API_BASE_URL=http://localhost:3000` (iOS simulator)

## Chỗ khác so với thiết kế (có chủ đích, không bịa dữ liệu)

- **Hôm nay:** thẻ "Thời gian" và "Điểm TB" của thiết kế được thay bằng "Mục tiêu", "Chuỗi", "Đã tiếp tục" vì API /v1/home chưa trả các số đó.
- **Tiến độ:** biểu đồ điểm chỉ hiện khi có ít nhất 2 ngày dữ liệu. Thiết kế có 3 cột mẫu, app không hiển thị số mẫu.
- **Bài học gần đây:** lấy từ thư viện, không phải lịch sử luyện theo câu.
- **Nghe rồi gõ:** nút nghe đang tắt. Cần endpoint phát âm câu đã che từ.
- **So sánh:** nút phát lại bản ghi chưa có, vì chưa có API stream file ghi âm.
- **Tra từ:** người dùng nhập nghĩa tiếng Việt. Backend đã có /v1/dictionary/:word (dictionaryapi.dev) nhưng app chưa gọi.
- **Lỗi ghi âm:** nút "Mở Cài đặt" chưa mở cài đặt hệ thống (cần thêm package permission_handler).
- **Hồ sơ:** các công tắc và dòng cài đặt chưa lưu lên server (chưa có use case cập nhật).
- **Gửi lại ghi âm:** nếu backend chưa có storage thật, bản ghi vẫn được chấm (upload có thể lỗi và bị bỏ qua).

## Trạng thái

Chưa được compile trong môi trường phát triển (không có Flutter SDK). Cần `flutter analyze` và chạy thử trên thiết bị.
