import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';

/// Kết thúc phiên ôn theo thiết kế "ReviewDone": số liệu và các từ cần ôn lại.
class ReviewDonePage extends StatelessWidget {
  const ReviewDonePage({super.key, required this.summary});
  final Map<String, dynamic> summary;

  @override
  Widget build(BuildContext context) {
    final good = summary['good'] as int? ?? 0;
    final hard = summary['hard'] as int? ?? 0;
    final again = summary['again'] as int? ?? 0;
    final retry = (summary['retry'] as List?) ?? const [];
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const NavHeader(close: true, back: '/vocabulary', title: 'Kết quả ôn tập'),
        const SizedBox(height: 16),
        Center(child: Container(
          width: 72, height: 72,
          decoration: const BoxDecoration(color: EchoTokens.ink, shape: BoxShape.circle),
          child: const Icon(Icons.check, color: Colors.white, size: 36),
        )),
        const SizedBox(height: 14),
        const Text('Hoàn thành!', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text('Bạn đã ôn ${good + hard + again} từ.', textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: EchoTokens.muted)),
        const SizedBox(height: 22),
        EchoGroup(children: [
          _row('Nhớ', good, EchoTokens.success),
          _row('Khó', hard, EchoTokens.warn),
          _row('Chưa nhớ', again, EchoTokens.danger),
        ]),
        if (retry.isNotEmpty) ...[
          const SizedBox(height: 18),
          const SectionLabel('Cần ôn lại'),
          EchoCard(child: Text('${retry.length} từ cần ôn lại trong phiên này.', style: const TextStyle(fontSize: 15, color: EchoTokens.tertiary))),
        ],
        const Spacer(),
        if (retry.isNotEmpty) PrimaryButton(label: 'Ôn lại ${retry.length} từ chưa nhớ',
            onPressed: () => context.go('/review-mode', extra: summary['categoryId'] as String?)),
        const SizedBox(height: 10),
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), side: const BorderSide(color: EchoTokens.line),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          onPressed: () => context.go('/vocabulary'),
          child: const Text('Về từ vựng', style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }

  Widget _row(String label, int value, Color color) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 17))),
          Text('$value', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: color)),
        ]),
      );
}
