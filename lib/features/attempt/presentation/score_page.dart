import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../di/providers.dart';
import '../../practice/domain/usecases/practice_usecases.dart';
import '../domain/entities/attempt.dart';
import 'attempt_providers.dart';

class ScorePage extends ConsumerWidget {
  const ScorePage({super.key, required this.attemptId, required this.uvId, required this.idx, required this.total});
  final String attemptId;
  final String uvId;
  final int idx;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(attemptStreamProvider(attemptId));
    return Scaffold(
      appBar: AppBar(title: const Text('Kết quả')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Không lấy được điểm: $e')),
        data: (a) => a.isTerminal ? _result(context, ref, a) : const Center(child: Text('Đang chấm điểm...')),
      ),
    );
  }

  Future<void> _goNext(BuildContext context, WidgetRef ref) async {
    final next = idx + 1 < total ? idx + 1 : idx;
    await ref.read(saveProgressUseCaseProvider)(SaveProgressParams(
      uvId,
      next,
      total == 0 ? 0 : ((next + 1) * 100 ~/ total),
    ));
    if (context.mounted) context.go('/practice/$uvId?idx=$next');
  }

  Widget _result(BuildContext context, WidgetRef ref, Attempt a) {
    if (a.status != 'scored') {
      return Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(a.status == 'no_voice' ? 'Không nghe thấy giọng nói. Thử nói to hơn.' : 'Không chấm được bài này.'),
      ));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: CircularPercentIndicator(
            radius: 70,
            lineWidth: 10,
            percent: (a.overall ?? 0) / 100,
            center: Text('${a.overall}', style: Theme.of(context).textTheme.headlineMedium),
            progressColor: const Color(0xFF0EA5A4),
          ),
        ),
        const SizedBox(height: 16),
        Text('Phát âm ${a.pronunciation} · Nhịp điệu ${a.rhythm} · Ngữ điệu ${a.intonation}', textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Text('Từng từ', style: Theme.of(context).textTheme.titleMedium),
        for (final w in a.words)
          ListTile(
            dense: true,
            title: Text(w.expected),
            subtitle: w.status == 'correct' ? null : Text('Nghe được: ${w.recognized ?? '—'}'),
            trailing: Text('${w.score}'),
          ),
        const SizedBox(height: 24),
        OutlinedButton(onPressed: () => context.go('/practice/$uvId?idx=$idx'), child: const Text('Luyện lại câu này')),
        const SizedBox(height: 8),
        FilledButton(onPressed: () => _goNext(context, ref), child: const Text('Câu tiếp theo')),
      ],
    );
  }
}
