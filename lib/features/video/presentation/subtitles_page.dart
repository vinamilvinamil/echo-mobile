import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/error/app_exception.dart';
import '../../../di/providers.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../../practice/presentation/practice_providers.dart';
import '../domain/usecases/manual_transcript_usecase.dart';
import 'video_providers.dart';

/// Video không có phụ đề tự động: thử lại, dán SRT, hoặc chọn video khác.
class SubtitlesPage extends ConsumerStatefulWidget {
  const SubtitlesPage({super.key, required this.uvId, this.jobId});
  final String uvId;
  final String? jobId;

  @override
  ConsumerState<SubtitlesPage> createState() => _SubtitlesPageState();
}

class _SubtitlesPageState extends ConsumerState<SubtitlesPage> {
  String? _error;
  bool _busy = false;

  Future<void> _paste() async {
    final c = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dán phụ đề SRT'),
        content: TextField(controller: c, maxLines: 10, decoration: const InputDecoration(hintText: '1\n00:00:01,000 --> 00:00:03,000\nCould I get a latte?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('Dùng')),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    setState(() { _busy = true; _error = null; });
    try {
      await ref.read(manualTranscriptUseCaseProvider)(ManualTranscriptParams(widget.uvId, text));
      ref.invalidate(practiceProvider(widget.uvId));
      if (mounted) context.go('/practice/${widget.uvId}');
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final practice = ref.watch(practiceProvider(widget.uvId)).valueOrNull;
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: ListView(children: [
        const NavHeader(back: '/library', title: 'Phụ đề'),
        const SizedBox(height: 8),
        EchoCard(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            const ThumbBox(size: 64, radius: 8),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(practice?.title ?? 'Bài học', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              const Text('Chưa có phụ đề', style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
            ])),
          ]),
        ),
        const SizedBox(height: 16),
        EchoCard(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Icon(Icons.warning_amber_rounded, color: EchoTokens.warn, size: 28),
            SizedBox(height: 8),
            Text('Video này chưa có phụ đề', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            SizedBox(height: 6),
            Text('Mình không đọc được phụ đề của video. Chọn một cách để tiếp tục.',
                style: TextStyle(fontSize: 15, height: 1.4, color: EchoTokens.tertiary)),
          ]),
        ),
        const SizedBox(height: 16),
        const SectionLabel('Cách xử lý'),
        EchoGroup(children: [
          _option('Dùng phụ đề tự động', 'Nhận diện từ dịch vụ phụ đề. Có thể sai, nên kiểm tra lại.', () async {
            if (widget.jobId == null) return;
            await ref.read(retryJobUseCaseProvider)(widget.jobId!);
            if (context.mounted) context.go('/processing/${widget.uvId}/${widget.jobId}');
          }),
          _option('Dán phụ đề của bạn', 'Dán nội dung SRT để tạo câu luyện.', _paste),
          _option('Chọn video khác', 'Tìm video có phụ đề sẵn.', () => context.go('/library')),
        ]),
        const SizedBox(height: 12),
        const Text('Bạn có thể sửa từng câu sau khi tạo.', style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(color: EchoTokens.danger))),
        const SizedBox(height: 20),
        PrimaryButton(label: _busy ? 'Đang xử lý...' : 'Tiếp tục', enabled: false),
      ]),
    );
  }

  Widget _option(String title, String sub, VoidCallback onTap) => InkWell(
        onTap: _busy ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 17)),
              const SizedBox(height: 2),
              Text(sub, style: const TextStyle(fontSize: 13, color: EchoTokens.muted, height: 1.3)),
            ])),
            const Icon(Icons.chevron_right, color: EchoTokens.chevron),
          ]),
        ),
      );
}
