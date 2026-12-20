import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';

/// Onboarding 2 bước: mục tiêu học, rồi trình độ. Chạy trước đăng nhập.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int _step = 0;
  int _goal = 0;
  int _level = 1;

  static const _goals = ['Giao tiếp hằng ngày', 'Đi làm và họp', 'Thi chứng chỉ', 'Du học và phỏng vấn'];
  static const _levels = ['Mới bắt đầu (A1–A2)', 'Trung cấp (B1–B2)', 'Nâng cao (C1–C2)'];

  Widget _option(String label, bool on, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: on ? EchoTokens.ink : Colors.transparent, width: 2),
          ),
          child: Row(children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
            if (on) const Icon(Icons.check, color: EchoTokens.ink),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final isFirst = _step == 0;
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Bước ${_step + 1} / 2', style: const TextStyle(fontSize: 13, color: EchoTokens.muted)),
          Row(children: [
            Container(width: _step == 0 ? 24 : 8, height: 8, decoration: BoxDecoration(color: EchoTokens.ink, borderRadius: BorderRadius.circular(4))),
            const SizedBox(width: 6),
            Container(width: _step == 1 ? 24 : 8, height: 8, decoration: BoxDecoration(color: _step == 1 ? EchoTokens.ink : EchoTokens.track, borderRadius: BorderRadius.circular(4))),
          ]),
        ]),
        const SizedBox(height: 16),
        Text(isFirst ? 'Bạn học tiếng Anh để làm gì?' : 'Trình độ hiện tại của bạn?',
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, height: 1.2)),
        const SizedBox(height: 8),
        Text(isFirst ? 'Mình sẽ chọn bài luyện phù hợp với mục tiêu này.' : 'Không chắc? Chọn Trung cấp. App sẽ tự điều chỉnh sau vài bài.',
            style: const TextStyle(fontSize: 15, color: EchoTokens.muted)),
        const SizedBox(height: 24),
        if (isFirst)
          for (var i = 0; i < _goals.length; i++) Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _option(_goals[i], _goal == i, () => setState(() => _goal = i)),
              )
        else
          for (var i = 0; i < _levels.length; i++) Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _option(_levels[i], _level == i, () => setState(() => _level = i)),
              ),
        const Spacer(),
        PrimaryButton(
          label: isFirst ? 'Tiếp tục' : 'Bắt đầu học',
          onPressed: () => isFirst ? setState(() => _step = 1) : context.go('/login'),
        ),
        if (!isFirst) TextLink(label: 'Quay lại', onTap: () => setState(() => _step = 0)),
      ]),
    );
  }
}
