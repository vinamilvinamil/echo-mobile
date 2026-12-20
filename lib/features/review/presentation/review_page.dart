import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../presentation/review_controller.dart';

/// Ôn thẻ lật theo thiết kế "Review": mặt trước là từ, lật để xem nghĩa, rồi tự đánh giá.
class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key, this.categoryId});
  final String? categoryId;
  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(reviewControllerProvider.notifier).start(mode: 'flip', categoryId: widget.categoryId));
  }

  Future<void> _next() async {
    final s = await ref.read(reviewControllerProvider.notifier).next();
    if (s != null && mounted) {
      context.go('/review-done', extra: {'again': s.again, 'hard': s.hard, 'good': s.good, 'retry': s.retryItemIds, 'categoryId': widget.categoryId});
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(reviewControllerProvider);
    final ctrl = ref.read(reviewControllerProvider.notifier);
    final c = st.card;
    final revealed = st.phase == ReviewPhase.revealed;
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(children: [
        NavHeader(close: true, back: '/vocabulary', sub: st.total == 0 ? '' : '${st.index + 1} / ${st.total}', title: 'Ôn tập'),
        EchoBar(value: st.total == 0 ? 0 : (st.index + 1) / st.total),
        const SizedBox(height: 18),
        if (st.phase == ReviewPhase.error) Expanded(child: Center(child: Text(st.error ?? 'Có lỗi'))),
        if (st.phase == ReviewPhase.loading) const Expanded(child: Center(child: CircularProgressIndicator())),
        if (c != null) ...[
          Expanded(child: GestureDetector(
            onTap: revealed ? null : ctrl.reveal,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: EchoTokens.cardShadow),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(c.word ?? '', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700)),
                if (c.ipa != null) Text(c.ipa!, style: const TextStyle(fontSize: 17, color: EchoTokens.muted)),
                if (c.pos != null) ...[
                  const SizedBox(height: 4),
                  Text(c.pos!, style: const TextStyle(fontSize: 14, color: EchoTokens.muted)),
                ],
                if (!revealed) ...[
                  const SizedBox(height: 18),
                  const Text('Lật để xem nghĩa', style: TextStyle(fontSize: 15, color: EchoTokens.muted)),
                ] else ...[
                  const SizedBox(height: 22),
                  Text(c.meaningVi, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                  if (c.exampleEn != null) ...[
                    const SizedBox(height: 14),
                    Text(c.exampleEn!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.4, color: EchoTokens.tertiary)),
                  ],
                ],
              ]),
            ),
          )),
          const SizedBox(height: 16),
          if (revealed && st.result == null) ...[
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => ctrl.rate('again'), child: const Text('Chưa nhớ'))),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton(onPressed: () => ctrl.rate('hard'), child: const Text('Khó'))),
              const SizedBox(width: 8),
              Expanded(child: FilledButton(onPressed: () => ctrl.rate('good'), child: const Text('Nhớ'))),
            ]),
          ],
          if (st.result != null) PrimaryButton(label: 'Tiếp theo', onPressed: _next),
        ],
      ]),
    );
  }
}
