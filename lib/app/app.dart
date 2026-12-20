import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/presentation/session_notifier.dart';
import 'router.dart';
import 'theme.dart';

/// Khởi tạo phiên một lần khi app mở (đọc token đã lưu).
final _bootProvider = Provider<bool>((ref) {
  ref.read(sessionProvider.notifier).restore();
  return true;
});

class EchoApp extends ConsumerWidget {
  const EchoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(_bootProvider);
    return MaterialApp.router(
      title: 'Echo',
      debugShowCheckedModeBanner: false,
      theme: echoTheme(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
