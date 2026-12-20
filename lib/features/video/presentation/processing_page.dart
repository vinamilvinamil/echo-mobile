import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../di/providers.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../domain/entities/video_job.dart';
import 'video_providers.dart';

/// Chuẩn bị bài: tiến trình các bước, lỗi thì thử lại hoặc chuyển sang màn phụ đề.
class ProcessingPage extends ConsumerWidget {
  const ProcessingPage({super.key, required this.uvId, required this.jobId});
  final String uvId;
  final String jobId;

  static const _labels = {'video_info': 'Lấy thông tin video', 'subtitles': 'Lấy phụ đề', 'split': 'Tách thành câu'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(jobStatusProvider(jobId));
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(children: [
        NavHeader(close: true, back: '/home', title: 'Chuẩn bị bài'),
        Expanded(child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Lỗi: $e')),
          data: (j) => _body(context, ref, j),
        )),
      ]),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, JobStatus j) {
    if (j.status == 'done') {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/practice/$uvId'));
      return const Center(child: CircularProgressIndicator());
    }
    if (j.status == 'failed') {
      final needsSubs = j.errorCode == 'subtitles_missing';
      return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        EchoCard(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(needsSubs ? Icons.subtitles_off_outlined : Icons.error_outline, color: EchoTokens.warn, size: 28),
            const SizedBox(height: 8),
            Text(needsSubs ? 'Video này chưa có phụ đề' : 'Không xử lý được video',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(j.errorMessage ?? 'Thử lại sau.', style: const TextStyle(fontSize: 15, color: EchoTokens.tertiary, height: 1.4)),
          ]),
        ),
        const SizedBox(height: 20),
        if (needsSubs)
          PrimaryButton(label: 'Xử lý phụ đề', onPressed: () => context.go('/subtitles/$uvId?job=$jobId'))
        else
          PrimaryButton(label: 'Thử lại', onPressed: () async {
            await ref.read(retryJobUseCaseProvider)(jobId);
            ref.invalidate(jobStatusProvider(jobId));
          }),
      ]);
    }
    return ListView(children: [
      const SizedBox(height: 12),
      EchoGroup(children: [
        for (final s in j.steps)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Icon(s.status == 'done' ? Icons.check_circle : s.status == 'running' ? Icons.autorenew : Icons.radio_button_unchecked,
                  color: s.status == 'done' ? EchoTokens.success : EchoTokens.ink),
              const SizedBox(width: 12),
              Expanded(child: Text(_labels[s.key] ?? s.key, style: const TextStyle(fontSize: 17))),
            ]),
          ),
      ]),
      const SizedBox(height: 12),
      const Text('Bạn có thể rời màn hình. Mình sẽ báo khi bài sẵn sàng.', textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
    ]);
  }
}
