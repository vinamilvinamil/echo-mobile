import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../presentation/review_controller.dart';

/// Ôn gõ từ theo thiết kế "TypeReview": đọc nghĩa, gõ lại từ tiếng Anh.
class TypeReviewPage extends ConsumerStatefulWidget {
  const TypeReviewPage({super.key, this.categoryId});
  final String? categoryId;
  @override
  ConsumerState<TypeReviewPage> createState() => _TypeReviewPageState();
}

class _TypeReviewPageState extends ConsumerState<TypeReviewPage> {
  final _input = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(reviewControllerProvider.notifier).start(mode: 'type', categoryId: widget.categoryId));
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    _input.clear();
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
    final r = st.result;
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(children: [
        NavHeader(close: true, back: '/vocabulary', sub: st.total == 0 ? '' : '${st.index + 1} / ${st.total}', title: 'Gõ từ'),
        EchoBar(value: st.total == 0 ? 0 : (st.index + 1) / st.total),
        const SizedBox(height: 18),
        if (st.phase == ReviewPhase.loading) const Expanded(child: Center(child: CircularProgressIndicator())),
        if (st.phase == ReviewPhase.error) Expanded(child: Center(child: Text(st.error ?? 'Có lỗi'))),
        if (c != null) ...[
          EchoCard(padding: const EdgeInsets.all(24), child: Column(children: [
            const Text('NGHĨA TIẾNG VIỆT', style: TextStyle(fontSize: 13, color: EchoTokens.muted, letterSpacing: 0.3)),
            const SizedBox(height: 8),
            Text(c.meaningVi, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
            if (c.pos != null) Text(c.pos!, style: const TextStyle(fontSize: 15, color: EchoTokens.muted)),
            if (r != null && c.word != null) Padding(padding: const EdgeInsets.only(top: 10),
                child: Text(c.word!, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700))),
          ])),
          const SizedBox(height: 18),
          if (r == null) TextField(
            controller: _input,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onSubmitted: (v) => ctrl.submitTyped(v.trim()),
            decoration: InputDecoration(
              hintText: 'Gõ từ tiếng Anh',
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: EchoTokens.line)),
            ),
          ),
          if (st.hint != null) Padding(padding: const EdgeInsets.only(top: 10),
              child: Text(st.hint!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: EchoTokens.tertiary))),
          if (r != null) Padding(padding: const EdgeInsets.only(top: 12),
              child: Text(r.isCorrect == true ? '✓ Chính xác!' : 'Chưa đúng. Đáp án: ${r.correctAnswer ?? c.word ?? ''}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: r.isCorrect == true ? EchoTokens.success : EchoTokens.danger))),
          const Spacer(),
          if (r == null) Row(children: [
            Expanded(child: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), side: const BorderSide(color: EchoTokens.line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              onPressed: ctrl.hint, child: const Text('Gợi ý', style: TextStyle(color: Colors.black, fontSize: 17)))),
            const SizedBox(width: 10),
            Expanded(child: PrimaryButton(label: 'Kiểm tra', onPressed: () => ctrl.submitTyped(_input.text.trim()))),
          ])
          else PrimaryButton(label: 'Tiếp theo', onPressed: _next),
        ],
      ]),
    );
  }
}
