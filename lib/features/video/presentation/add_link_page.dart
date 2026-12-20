import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'video_providers.dart';

class AddLinkPage extends ConsumerStatefulWidget {
  const AddLinkPage({super.key});

  @override
  ConsumerState<AddLinkPage> createState() => _AddLinkPageState();
}

class _AddLinkPageState extends ConsumerState<AddLinkPage> {
  final _url = TextEditingController();

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(addVideoControllerProvider, (_, next) {
      final r = next.valueOrNull;
      if (r != null && r.jobId != null) {
        context.pushReplacement('/processing/${r.userVideoId}/${r.jobId}');
      }
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${next.error}')));
      }
    });
    final state = ref.watch(addVideoControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm bài mới')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Dán link video YouTube bạn muốn luyện nói.'),
            const SizedBox(height: 12),
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(hintText: 'https://youtube.com/watch?v=...'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: state.isLoading ? null : () => ref.read(addVideoControllerProvider.notifier).submit(_url.text.trim()),
              child: state.isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Tạo bài'),
            ),
          ],
        ),
      ),
    );
  }
}
