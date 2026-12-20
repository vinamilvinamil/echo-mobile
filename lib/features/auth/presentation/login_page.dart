import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';

/// Màn giới thiệu lợi ích đăng nhập, theo thiết kế "Login".
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  Widget _benefit(String text) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(color: Color(0xFFEEF0F3), shape: BoxShape.circle),
          child: const Icon(Icons.check, size: 15, color: EchoTokens.ink),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 16, height: 1.35))),
      ]);

  @override
  Widget build(BuildContext context) {
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextLink(label: 'Để sau', onTap: () => context.go('/home')),
        ),
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(color: EchoTokens.bar, borderRadius: BorderRadius.circular(22)),
            child: const Icon(Icons.mic, color: Colors.white, size: 40),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Lưu tiến độ của bạn', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text('Đăng nhập để không mất chuỗi ngày học, từ vựng và điểm khi đổi máy.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: EchoTokens.muted)),
        const SizedBox(height: 24),
        EchoCard(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _benefit('Giữ chuỗi ngày học trên mọi thiết bị'),
            const SizedBox(height: 14),
            _benefit('Đồng bộ từ vựng và lịch sử điểm'),
            const SizedBox(height: 14),
            _benefit('Khôi phục dữ liệu nếu đổi điện thoại'),
          ]),
        ),
        const Spacer(),
        PrimaryButton(label: 'Tiếp tục với Apple', dark: true, onPressed: () => context.go('/home')),
        const SizedBox(height: 12),
        PrimaryButton(label: 'Tiếp tục với Google', onPressed: () => context.go('/home')),
        const SizedBox(height: 12),
        PrimaryButton(label: 'Dùng email', onPressed: () => context.go('/signin')),
        const SizedBox(height: 12),
        const Text('Bằng cách tiếp tục, bạn đồng ý với điều khoản sử dụng và chính sách quyền riêng tư.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: EchoTokens.muted)),
        TextLink(label: 'Dùng thử trước', onTap: () => context.go('/home')),
      ]),
    );
  }
}
