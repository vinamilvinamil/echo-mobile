import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'session_notifier.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).user;
    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(user?.displayName ?? 'Người học'),
            subtitle: Text(user?.email ?? ''),
          ),
          const Divider(),
          OutlinedButton(
            onPressed: () => ref.read(sessionProvider.notifier).logout(),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }
}
