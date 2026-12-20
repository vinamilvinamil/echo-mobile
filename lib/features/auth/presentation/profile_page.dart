import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../../progress/presentation/progress_page.dart';
import 'session_notifier.dart';

/// Hồ sơ: thông tin tài khoản, số liệu và các nhóm cài đặt, theo thiết kế "Profile".
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Widget _row(String label, {String? value, bool first = false, bool? toggle, bool danger = false}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 16, color: danger ? EchoTokens.danger : EchoTokens.ink))),
          if (value != null) Text(value, style: const TextStyle(fontSize: 15, color: EchoTokens.muted)),
          if (toggle != null) Container(
            width: 51,
            height: 31,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(color: toggle ? EchoTokens.bar : const Color(0xFFD9DDE3), borderRadius: BorderRadius.circular(16)),
            child: Align(alignment: toggle ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(width: 27, height: 27, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))),
          ),
          if (value == null && toggle == null) const Icon(Icons.chevron_right, color: EchoTokens.chevron),
        ]),
      );

  Widget _group(String title, List<Widget> rows) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionLabel(title),
        EchoGroup(children: rows),
      ]);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final name = user?.displayName ?? 'Người học';
    final initials = name.split(' ').where((e) => e.isNotEmpty).take(2).map((e) => e[0].toUpperCase()).join();
    final progress = ref.watch(progressProvider);
    final p = progress.valueOrNull;
    return EchoScaffold(
      tabBar: 3,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: ListView(padding: const EdgeInsets.only(bottom: 120), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Text('Tài khoản', style: TextStyle(fontSize: 14, color: EchoTokens.muted)),
            Text('Hồ sơ', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
          ]),
          Container(width: 44, height: 44, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: EchoTokens.cardShadow),
              child: const Icon(Icons.settings_outlined, color: EchoTokens.ink)),
        ]),
        const SizedBox(height: 18),
        EchoCard(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Container(width: 72, height: 72, decoration: const BoxDecoration(color: Color(0xFFE3E6EA), shape: BoxShape.circle),
                alignment: Alignment.center, child: Text(initials, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: EchoTokens.bar))),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              Text(user?.email ?? '', style: const TextStyle(fontSize: 14, color: EchoTokens.muted)),
              const SizedBox(height: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF1F1F3), borderRadius: BorderRadius.circular(999)),
                  child: Text('Trình độ ${user?.level ?? ''}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
            ])),
          ]),
        ),
        const SizedBox(height: 16),
        Row(children: [
          _stat('Chuỗi học', p == null ? '—' : '${p.streak} ngày'),
          const SizedBox(width: 12),
          _stat('Câu đã luyện', p == null ? '—' : '${p.sentences}'),
          const SizedBox(width: 12),
          _stat('Từ đã lưu', p == null ? '—' : '${p.vocabTotal}'),
        ]),
        const SizedBox(height: 22),
        _group('Học tập', [
          _row('Mục tiêu học', value: user?.goal ?? ''),
          _row('Trình độ', value: user?.level ?? ''),
          _row('Tự dừng sau mỗi câu', toggle: user?.autoPause ?? true),
          _row('Nhắc học mỗi ngày', value: '19:30'),
        ]),
        const SizedBox(height: 18),
        _group('Tài khoản', [
          _row('Đồng bộ dữ liệu', value: 'Vừa xong'),
          _row('Đổi mật khẩu'),
          _row('Gói sử dụng', value: 'Miễn phí'),
        ]),
        const SizedBox(height: 18),
        _group('Khác', [
          _row('Ngôn ngữ giao diện', value: 'Tiếng Việt'),
          _row('Trợ giúp và phản hồi'),
          _row('Điều khoản và quyền riêng tư'),
        ]),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Đăng xuất', onPressed: () async {
          await ref.read(sessionProvider.notifier).logout();
          if (context.mounted) context.go('/login');
        }),
        const SizedBox(height: 8),
        const Center(child: Text('Xóa tài khoản', style: TextStyle(fontSize: 15, color: EchoTokens.danger, fontWeight: FontWeight.w500))),
      ]),
    );
  }

  Widget _stat(String label, String value) => Expanded(
        child: EchoCard(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: EchoTokens.muted)),
          ]),
        ),
      );
}
