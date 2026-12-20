import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import 'video_providers.dart';

/// Thêm link YouTube: nhập link, chọn video mẫu, rồi tạo bài.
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
      if (r != null) {
      if (r.jobId != null) {
        context.go('/processing/${r.userVideoId}/${r.jobId}');
      } else if (r.status == 'needs_subtitles') {
        context.go('/subtitles/${r.userVideoId}');
      } else {
        context.go('/practice/${r.userVideoId}');
      }
    }
      if (next.hasError) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${next.error}')));
    });
    final state = ref.watch(addVideoControllerProvider);
    final valid = _url.text.contains('youtu');
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        NavHeader(close: true, back: '/home', title: 'Thêm bài mới'),
        const SizedBox(height: 12),
        const Text('Dán link video', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        const Text('Chọn một video YouTube bạn muốn luyện nói. Mình sẽ tách thành từng câu.',
            style: TextStyle(fontSize: 15, color: EchoTokens.muted, height: 1.35)),
        const SizedBox(height: 18),
        EchoCard(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Link YouTube', style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
            const SizedBox(height: 8),
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'https://youtube.com/watch?v=...',
                filled: true,
                fillColor: const Color(0xFFF7F8FA),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            if (valid) const Padding(padding: EdgeInsets.only(top: 10),
                child: Text('✓ Đã nhận link video', style: TextStyle(fontSize: 14, color: EchoTokens.success, fontWeight: FontWeight.w600))),
          ]),
        ),
        const SizedBox(height: 18),
        const SectionLabel('Hoặc thử với video mẫu'),
        EchoGroup(children: [
          for (final s in const [
            ('Small talk at work', 'https://youtube.com/watch?v=small-talk'),
            ('Ordering coffee in English', 'https://youtube.com/watch?v=coffee'),
          ])
            InkWell(
              onTap: () => setState(() => _url.text = s.$2),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(children: [
                  Expanded(child: Text(s.$1, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
                  const Icon(Icons.chevron_right, color: EchoTokens.chevron),
                ]),
              ),
            ),
        ]),
        const Spacer(),
        PrimaryButton(
          label: state.isLoading ? 'Đang tạo...' : 'Tạo bài',
          enabled: valid && !state.isLoading,
          onPressed: () => ref.read(addVideoControllerProvider.notifier).submit(_url.text.trim()),
        ),
      ]),
    );
  }
}
