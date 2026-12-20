import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import '../domain/entities/review.dart';
import 'review_controller.dart';

class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key, required this.mode, this.categoryId});
  final String mode;
  final String? categoryId;

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  final _input = TextEditingController();
  final _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(reviewControllerProvider.notifier).start(mode: widget.mode, categoryId: widget.categoryId));
  }

  @override
  void dispose() {
    _input.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _next() async {
    _input.clear();
    final summary = await ref.read(reviewControllerProvider.notifier).next();
    if (summary != null && mounted) {
      context.pushReplacement('/review-done', extra: {
        'again': summary.again,
        'hard': summary.hard,
        'good': summary.good,
        'retry': summary.retryItemIds,
        'mode': widget.mode,
        'categoryId': widget.categoryId,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(reviewControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(st.total == 0 ? 'Ôn tập' : '${st.index + 1} / ${st.total}'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
      ),
      body: switch (st.phase) {
        ReviewPhase.loading => const Center(child: CircularProgressIndicator()),
        ReviewPhase.error => Center(child: Text(st.error ?? 'Có lỗi')),
        ReviewPhase.finished => const Center(child: Text('Hoàn thành')),
        _ => _body(st),
      },
    );
  }

  Widget _body(ReviewState st) {
    final c = st.card!;
    final ctrl = ref.read(reviewControllerProvider.notifier);
    final revealed = st.phase == ReviewPhase.revealed;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        Expanded(child: Card(
          child: Center(child: Padding(padding: const EdgeInsets.all(24), child: _cardContent(st, c))),
        )),
        const SizedBox(height: 16),
        if (st.mode == 'flip') ..._flipActions(st, ctrl, revealed),
        if (st.mode != 'flip') ..._typeActions(st, ctrl, revealed, c),
        if (revealed)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FilledButton(onPressed: _next, child: const Text('Tiếp theo')),
          ),
      ]),
    );
  }

  Widget _cardContent(ReviewState st, ReviewCard c) {
    final revealed = st.phase == ReviewPhase.revealed;
    if (st.mode == 'flip') {
      if (!revealed) {
        return Column(mainAxisSize: MainAxisSize.min, children: [
          Text(c.word ?? '', style: Theme.of(context).textTheme.displaySmall),
          if (c.ipa != null) Text(c.ipa!),
          const SizedBox(height: 16),
          TextButton(onPressed: () => ref.read(reviewControllerProvider.notifier).reveal(), child: const Text('Lật để xem nghĩa')),
        ]);
      }
      return Column(mainAxisSize: MainAxisSize.min, children: [
        Text(c.word ?? '', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(c.meaningVi, style: Theme.of(context).textTheme.titleLarge),
        if (c.exampleEn != null) ...[const SizedBox(height: 12), Text(c.exampleEn!, textAlign: TextAlign.center)],
      ]);
    }
    if (st.mode == 'listen_type') {
      return Column(mainAxisSize: MainAxisSize.min, children: [
        Text(revealed ? (c.exampleEn ?? '') : (c.exampleBlank ?? ''), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Text('Nghĩa: ${c.meaningVi}'),
        const SizedBox(height: 12),
        if (revealed)
          TextButton.icon(icon: const Icon(Icons.volume_up), label: const Text('Nghe lại'), onPressed: () => _speak(c.exampleEn)),
      ]);
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(c.meaningVi, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
      if (c.pos != null) Text(c.pos!),
      if (revealed) ...[const SizedBox(height: 12), Text(c.word ?? '', style: Theme.of(context).textTheme.headlineMedium)],
    ]);
  }

  Future<void> _speak(String? text) async {
    if (text == null || text.isEmpty) return;
    await _tts.setLanguage('en-US');
    await _tts.speak(text);
  }

  List<Widget> _flipActions(ReviewState st, ReviewController ctrl, bool revealed) {
    if (!revealed) return const [];
    return [
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: () => ctrl.rate('again'), child: const Text('Chưa nhớ'))),
        const SizedBox(width: 8),
        Expanded(child: OutlinedButton(onPressed: () => ctrl.rate('hard'), child: const Text('Khó'))),
        const SizedBox(width: 8),
        Expanded(child: FilledButton(onPressed: () => ctrl.rate('good'), child: const Text('Nhớ'))),
      ]),
    ];
  }

  List<Widget> _typeActions(ReviewState st, ReviewController ctrl, bool revealed, ReviewCard c) {
    final r = st.result;
    return [
      if (!revealed)
        TextField(
          controller: _input,
          autocorrect: false,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(hintText: 'Gõ từ tiếng Anh'),
          onSubmitted: (v) => ctrl.submitTyped(v.trim()),
        ),
      if (!revealed) ...[
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: ctrl.hint, child: const Text('Gợi ý'))),
          const SizedBox(width: 8),
          Expanded(child: FilledButton(onPressed: () => ctrl.submitTyped(_input.text.trim()), child: const Text('Kiểm tra'))),
        ]),
      ],
      if (st.hint != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(st.hint!, textAlign: TextAlign.center)),
      if (revealed && r != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            r.isCorrect == true ? 'Chính xác!' : 'Chưa đúng. Đáp án: ${r.correctAnswer ?? c.word ?? ''}',
            textAlign: TextAlign.center,
            style: TextStyle(color: r.isCorrect == true ? Colors.green : Colors.red, fontWeight: FontWeight.w600),
          ),
        ),
    ];
  }
}
