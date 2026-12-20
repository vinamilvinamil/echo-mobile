import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../di/providers.dart';
import '../domain/entities/video_job.dart';
import 'video_providers.dart';

class ProcessingPage extends ConsumerWidget {
  const ProcessingPage({super.key, required this.uvId, required this.jobId});
  final String uvId;
  final String jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(jobStatusProvider(jobId));
    return Scaffold(
      appBar: AppBar(title: const Text('Chuẩn bị bài')),
      body: job.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Lỗi: $e')),
        data: (j) => _body(context, ref, j),
      ),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, JobStatus j) {
    if (j.status == 'done') {
      // Xong thì chuyển sang luyện, không cho quay lại màn xử lý.
      WidgetsBinding.instance.addPostFrameCallback((_) => context.pushReplacement('/practice/$uvId'));
      return const Center(child: CircularProgressIndicator());
    }
    if (j.status == 'failed') {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(j.errorMessage ?? 'Không xử lý được video', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          if (j.retryable)
            FilledButton(
              onPressed: () async {
                await ref.read(retryJobUseCaseProvider)(jobId);
                ref.invalidate(jobStatusProvider(jobId));
              },
              child: const Text('Thử lại'),
            ),
          TextButton(onPressed: () => context.go('/home'), child: const Text('Về trang chủ')),
        ]),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        for (final s in j.steps)
          ListTile(
            leading: Icon(s.status == 'done'
                ? Icons.check_circle
                : s.status == 'running'
                    ? Icons.autorenew
                    : Icons.radio_button_unchecked),
            title: Text(_label(s.key)),
          ),
      ],
    );
  }

  String _label(String key) => switch (key) {
        'video_info' => 'Lấy thông tin video',
        'subtitles' => 'Lấy phụ đề',
        'split' => 'Tách thành câu',
        _ => key,
      };
}
