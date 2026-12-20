import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../domain/entities/attempt.dart';
import 'attempt_providers.dart';

/// So sánh câu gốc với câu người học nói, từng từ được tô theo kết quả chấm.
class ComparePage extends ConsumerWidget {
  const ComparePage({super.key, required this.attemptId, required this.uvId, required this.idx, required this.total});
  final String attemptId;
  final String uvId;
  final int idx;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(attemptStreamProvider(attemptId));
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(children: [
        NavHeader(back: '/practice/$uvId?idx=$idx', title: 'So sánh', sub: 'Câu ${idx + 1} / $total'),
        Expanded(child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (a) => _body(context, a),
        )),
      ]),
    );
  }

  Widget _body(BuildContext context, Attempt a) => ListView(children: [
        EchoCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Câu gốc', style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
          const SizedBox(height: 6),
          Text(a.sentenceText, style: const TextStyle(fontSize: 20, height: 1.35, fontWeight: FontWeight.w600)),
        ])),
        const SizedBox(height: 12),
        EchoCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Bạn nói', style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
          const SizedBox(height: 6),
          if (a.words.isEmpty)
            const Text('Chưa có kết quả từng từ', style: TextStyle(color: EchoTokens.muted))
          else
            Wrap(spacing: 6, runSpacing: 4, children: [
              for (final w in a.words)
                Text(
                  w.status == 'missing' ? w.expected : (w.recognized ?? w.expected),
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.5,
                    color: w.status == 'correct' ? EchoTokens.ink : (w.status == 'missing' ? EchoTokens.muted : EchoTokens.danger),
                    decoration: w.status == 'missing' ? TextDecoration.underline : (w.status == 'wrong' ? TextDecoration.lineThrough : null),
                    decorationStyle: TextDecorationStyle.dotted,
                    fontWeight: w.status == 'correct' ? FontWeight.w400 : FontWeight.w600,
                  ),
                ),
            ]),
          const SizedBox(height: 10),
          const Row(children: [
            Text('■ ', style: TextStyle(color: EchoTokens.ink)), Text('Đúng  ', style: TextStyle(fontSize: 13, color: EchoTokens.tertiary)),
            Text('■ ', style: TextStyle(color: EchoTokens.danger)), Text('Sai  ', style: TextStyle(fontSize: 13, color: EchoTokens.tertiary)),
            Text('■ ', style: TextStyle(color: EchoTokens.muted)), Text('Bỏ sót', style: TextStyle(fontSize: 13, color: EchoTokens.tertiary)),
          ]),
        ])),
        const SizedBox(height: 12),
        EchoCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Âm thanh của bạn · ${((a.durationMs ?? 0) / 1000).toStringAsFixed(1)} giây',
              style: const TextStyle(fontSize: 13, color: EchoTokens.muted)),
          const SizedBox(height: 12),
          // Phát lại file ghi âm cần lớp audio; hiện chỉ hiển thị khi có file.
          const Text('Phát lại bản ghi sẽ có ở bản tiếp theo', style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
        ])),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Xem điểm', dark: true, onPressed: () => context.go('/score/${a.id}?uv=$uvId&idx=$idx&total=$total')),
      ]);
}
