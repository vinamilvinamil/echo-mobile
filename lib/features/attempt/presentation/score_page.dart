import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../di/providers.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../../practice/domain/usecases/practice_usecases.dart';
import '../domain/entities/attempt.dart';
import 'attempt_providers.dart';

/// Kết quả chấm điểm theo thiết kế "Score": vòng điểm, tiêu chí, điểm từng từ, gợi ý.
class ScorePage extends ConsumerWidget {
  const ScorePage(
      {super.key,
      required this.attemptId,
      required this.uvId,
      required this.idx,
      required this.total,
      this.localAttempt});
  final String attemptId;
  final String uvId;
  final int idx;
  final int total;
  final Attempt? localAttempt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = localAttempt != null
        ? (localAttempt!.isTerminal
            ? _result(context, ref, localAttempt!)
            : const Center(child: Text('Đang chấm điểm…')))
        : ref.watch(attemptStreamProvider(attemptId)).when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Không lấy được điểm: $e')),
              data: (a) => a.isTerminal
                  ? _result(context, ref, a)
                  : const Center(child: Text('Đang chấm điểm...')),
            );
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(children: [
        NavHeader(
            back: '/practice/$uvId?idx=$idx',
            title: 'Chi tiết điểm',
            sub: 'Câu ${idx + 1} / $total'),
        Expanded(child: content),
      ]),
    );
  }

  Future<void> _next(BuildContext context, WidgetRef ref) async {
    final next = idx + 1 < total ? idx + 1 : idx;
    await ref.read(saveProgressUseCaseProvider)(SaveProgressParams(
        uvId, next, total == 0 ? 0 : ((next + 1) * 100 ~/ total)));
    if (context.mounted) context.go('/practice/$uvId?idx=$next');
  }

  Widget _result(BuildContext context, WidgetRef ref, Attempt a) {
    if (a.status != 'scored') {
      return Center(
          child: Text(
              a.status == 'no_voice'
                  ? 'Không nghe thấy giọng nói. Thử nói to hơn.'
                  : 'Không chấm được bài này.',
              textAlign: TextAlign.center));
    }
    final worst = a.words.where((w) => w.status != 'correct').toList();
    return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
      EchoCard(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Row(children: [
              EchoRing(
                  progress: (a.overall ?? 0) / 100,
                  size: 96,
                  stroke: 10,
                  child: Text('${a.overall}',
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w700))),
              const SizedBox(width: 18),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('Điểm tổng',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                        a.isLocal
                            ? 'Nhận dạng trên điện thoại'
                            : 'Độ tin cậy: ${a.confidence == 'high' ? 'Cao' : a.confidence == 'low' ? 'Thấp' : 'Trung bình'}',
                        style: const TextStyle(
                            fontSize: 14, color: EchoTokens.muted)),
                  ])),
            ]),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: const Color(0xFFF2F2F7),
                  borderRadius: BorderRadius.circular(10)),
              child: Text(
                a.isLocal
                    ? 'Điểm đo độ khớp từ với câu mẫu, không chấm âm vị hoặc ngữ điệu.'
                    : 'Điểm dựa trên lần ghi âm này. Ghi thêm để kết quả chính xác hơn.',
                style: const TextStyle(
                    fontSize: 14, height: 1.4, color: EchoTokens.tertiary),
              ),
            ),
          ])),
      const SizedBox(height: 18),
      SectionLabel(a.isLocal ? 'Độ khớp câu' : 'Điểm đo gì?'),
      if (a.isLocal)
        EchoGroup(children: [
          _criterion('Từ nhận dạng đúng', 'Tỷ lệ từ khớp với câu mẫu.',
              a.overall ?? 0),
        ])
      else
        EchoGroup(children: [
          _criterion('Phát âm', 'Mỗi từ có đúng âm và trọng âm không.',
              a.pronunciation ?? 0),
          _criterion('Nhịp điệu',
              'Tốc độ và chỗ ngắt nghỉ có giống bản gốc không.', a.rhythm ?? 0),
          _criterion('Ngữ điệu', 'Giọng lên xuống có đúng chỗ không.',
              a.intonation ?? 0),
        ]),
      const SizedBox(height: 18),
      const SectionLabel('Từng từ'),
      EchoGroup(children: [
        for (final w in a.words)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              Expanded(
                  child:
                      Text(w.expected, style: const TextStyle(fontSize: 17))),
              SizedBox(
                  width: 110,
                  child: EchoBar(
                      value: w.score / 100,
                      color: w.status == 'correct'
                          ? EchoTokens.success
                          : EchoTokens.danger)),
              const SizedBox(width: 10),
              SizedBox(
                  width: 30,
                  child: Text('${w.score}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600))),
            ]),
          ),
      ]),
      if (worst.isNotEmpty) ...[
        const SizedBox(height: 14),
        EchoCard(
            padding: const EdgeInsets.all(16),
            child: Text(
                'Từ cần luyện: ${worst.map((w) => '"${w.expected}"').join(', ')}. Nghe mẫu và nói chậm hơn ở những từ này.',
                style: const TextStyle(
                    fontSize: 15, height: 1.4, color: EchoTokens.tertiary))),
      ],
      const SizedBox(height: 22),
      OutlinedButton(
        style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            side: const BorderSide(color: EchoTokens.line),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16))),
        onPressed: () => context.go('/practice/$uvId?idx=$idx'),
        child: const Text('Luyện lại câu này',
            style: TextStyle(
                color: Colors.black,
                fontSize: 17,
                fontWeight: FontWeight.w600)),
      ),
      const SizedBox(height: 10),
      PrimaryButton(
          label: 'Câu tiếp theo', onPressed: () => _next(context, ref)),
    ]);
  }

  Widget _criterion(String title, String desc, int value) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w600))),
            Text('$value',
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 4),
          Text(desc,
              style: const TextStyle(
                  fontSize: 14, color: EchoTokens.muted, height: 1.3)),
        ]),
      );
}
