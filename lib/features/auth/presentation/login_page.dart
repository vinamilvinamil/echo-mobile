import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_controller.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _registerMode = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final c = ref.read(authControllerProvider.notifier);
    if (_registerMode) {
      await c.register(_email.text.trim(), _password.text, _name.text.trim());
    } else {
      await c.login(_email.text.trim(), _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(authControllerProvider);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            Text(_registerMode ? 'Tạo tài khoản' : 'Chào mừng trở lại',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            if (_registerMode) ...[
              TextField(controller: _name, decoration: const InputDecoration(hintText: 'Tên hiển thị')),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(hintText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Mật khẩu (tối thiểu 8 ký tự)'),
            ),
            if (form.error != null) ...[
              const SizedBox(height: 12),
              Text(form.error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: form.submitting ? null : _submit,
              child: form.submitting
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_registerMode ? 'Đăng ký' : 'Đăng nhập'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => setState(() => _registerMode = !_registerMode),
              child: Text(_registerMode ? 'Đã có tài khoản? Đăng nhập' : 'Chưa có tài khoản? Đăng ký'),
            ),
          ],
        ),
      ),
    );
  }
}
