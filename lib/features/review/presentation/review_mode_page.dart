import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';

/// Chọn cách ôn: lật thẻ, gõ từ, hoặc nghe rồi gõ.
class ReviewModePage extends StatelessWidget {
  const ReviewModePage({super.key, this.categoryId});
  final String? categoryId;

  Widget _option(BuildContext context, String title, String desc, String mode, {bool first = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => context.push('/review/$mode', extra: categoryId),
          child: EchoCard(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  if (first) Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: EchoTokens.track, borderRadius: BorderRadius.circular(8)),
                    child: const Text('Mặc định', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ]),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(fontSize: 15, height: 1.35, color: EchoTokens.tertiary)),
              ])),
              const Icon(Icons.chevron_right, color: EchoTokens.chevron),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => EchoScaffold(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: ListView(children: [
          const NavHeader(back: '/vocabulary', title: 'Cách ôn'),
          const SizedBox(height: 8),
          _option(context, 'Lật thẻ', 'Xem từ, lật để kiểm tra nghĩa, rồi tự đánh giá. Nhanh nhất.', 'flip', first: true),
          _option(context, 'Gõ từ', 'Đọc nghĩa tiếng Việt, gõ lại từ tiếng Anh. Có gợi ý khi bí.', 'type'),
          _option(context, 'Nghe rồi gõ', 'Nghe câu có từ đó, rồi gõ từ còn thiếu.', 'listen'),
        ]),
      );
}
