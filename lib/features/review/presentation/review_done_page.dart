import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ReviewDonePage extends StatelessWidget {
  const ReviewDonePage({super.key, required this.summary});
  final Map<String, dynamic> summary;

  @override
  Widget build(BuildContext context) {
    final retry = (summary['retry'] as List?) ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('Kết quả ôn tập')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Hoàn thành!', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          ListTile(title: const Text('Nhớ'), trailing: Text('${summary['good']}')),
          ListTile(title: const Text('Khó'), trailing: Text('${summary['hard']}')),
          ListTile(title: const Text('Chưa nhớ'), trailing: Text('${summary['again']}')),
          const Spacer(),
          if (retry.isNotEmpty)
            FilledButton(
              onPressed: () => context.go('/review-mode', extra: summary['categoryId'] as String?),
              child: Text('Ôn lại ${retry.length} từ chưa nhớ'),
            ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: () => context.go('/vocabulary'), child: const Text('Về từ vựng')),
        ]),
      ),
    );
  }
}
