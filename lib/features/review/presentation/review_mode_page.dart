import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ReviewModePage extends StatelessWidget {
  const ReviewModePage({super.key, this.categoryId});
  final String? categoryId;

  @override
  Widget build(BuildContext context) {
    void go(String mode) => context.push('/review', extra: {'mode': mode, 'categoryId': categoryId});
    return Scaffold(
      appBar: AppBar(title: const Text('Cách ôn')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _option(context, 'Lật thẻ', 'Xem từ, lật để kiểm tra nghĩa, rồi tự đánh giá.', () => go('flip')),
          _option(context, 'Gõ từ', 'Đọc nghĩa tiếng Việt, gõ lại từ tiếng Anh.', () => go('type')),
          _option(context, 'Nghe rồi gõ', 'Nghe câu có từ đó, rồi gõ từ còn thiếu.', () => go('listen_type')),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, String title, String desc, VoidCallback onTap) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(desc)),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}
