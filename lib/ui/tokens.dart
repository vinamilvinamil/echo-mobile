import 'package:flutter/material.dart';

/// Token lấy từ canvas thiết kế (Echo design). Đổi ở đây là đổi toàn app.
class EchoTokens {
  static const ink = Color(0xFF111111);
  static const muted = Color(0xFF7A7F87);
  static const tertiary = Color(0xFF3A3D44); // chữ phụ đậm (mô tả, câu ví dụ)
  static const line = Color(0xFFDADDE2);
  static const sep = Color(0xFFF0F1F3);
  static const track = Color(0xFFE3E6EA);
  static const bar = Color(0xFF2B2D33);
  static const thumb = Color(0xFF2B2D33);
  static const segment = Color(0xFFE3E3E8);
  static const success = Color(0xFF178A4E);
  static const danger = Color(0xFFE5484D);
  static const warn = Color(0xFFB45309);
  static const flame = Color(0xFFFF9F1C);
  static const chevron = Color(0xFFC9CEDB);
  static const tabInactive = Color(0xFF9AA0AA);

  static const bg = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFE9EBEE)],
  );

  static List<BoxShadow> cardShadow = [
    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 14, offset: const Offset(0, 2)),
  ];
}
