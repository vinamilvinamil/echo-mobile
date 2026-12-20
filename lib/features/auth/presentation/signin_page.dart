import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import 'auth_controller.dart';

/// Đăng nhập bằng email và mật khẩu, theo thiết kế "SignIn".
class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});
  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Widget _field(String label, TextEditingController c, {bool obscure = false, Widget? suffix}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: EchoTokens.muted)),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            obscureText: obscure,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF7F8FA),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              suffixIcon: suffix,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: EchoTokens.line)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: EchoTokens.line)),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(authControllerProvider);
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: ListView(children: [
        const NavHeader(back: '/login', title: 'Đăng nhập'),
        const SizedBox(height: 12),
        const Text('Chào mừng trở lại', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        const Text('Đăng nhập để tiếp tục chuỗi ngày học của bạn.', style: TextStyle(fontSize: 15, color: EchoTokens.muted)),
        const SizedBox(height: 18),
        EchoCard(
          padding: const EdgeInsets.all(18),
          child: Column(children: [
            _field('Email', _email),
            const SizedBox(height: 14),
            _field('Mật khẩu', _password, obscure: _hide,
                suffix: IconButton(icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: EchoTokens.muted),
                    onPressed: () => setState(() => _hide = !_hide))),
            const SizedBox(height: 10),
            const Align(alignment: Alignment.centerRight,
                child: Text('Quên mật khẩu?', style: TextStyle(fontSize: 14, color: EchoTokens.muted, fontWeight: FontWeight.w500))),
            if (form.error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(form.error!, style: const TextStyle(color: EchoTokens.danger))),
            const SizedBox(height: 14),
            PrimaryButton(
              label: form.submitting ? 'Đang đăng nhập...' : 'Đăng nhập',
              enabled: !form.submitting,
              onPressed: () async {
                final ok = await ref.read(authControllerProvider.notifier).login(_email.text.trim(), _password.text);
                if (ok && context.mounted) context.go('/home');
              },
            ),
          ]),
        ),
        const SizedBox(height: 18),
        Row(children: const [
          Expanded(child: Divider(color: EchoTokens.line)),
          Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('hoặc', style: TextStyle(color: EchoTokens.muted))),
          Expanded(child: Divider(color: EchoTokens.line)),
        ]),
        const SizedBox(height: 18),
        PrimaryButton(label: 'Tiếp tục với Apple', dark: true, enabled: false),
        const SizedBox(height: 12),
        PrimaryButton(label: 'Tiếp tục với Google', enabled: false),
        const SizedBox(height: 18),
        Center(
          child: Text.rich(TextSpan(style: const TextStyle(fontSize: 15, color: EchoTokens.muted), children: [
            const TextSpan(text: 'Chưa có tài khoản? '),
            TextSpan(text: 'Đăng ký', style: const TextStyle(color: EchoTokens.ink, fontWeight: FontWeight.w600),
                recognizer: TapGestureRecognizer()..onTap = () => context.go('/login')),
          ])),
        ),
      ]),
    );
  }
}
