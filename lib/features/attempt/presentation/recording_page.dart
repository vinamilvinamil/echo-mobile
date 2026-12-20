import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../../di/providers.dart';
import '../domain/usecases/attempt_usecases.dart';

/// Ghi âm câu đang luyện, gửi lên server và chuyển sang màn điểm.
class RecordingPage extends ConsumerStatefulWidget {
  const RecordingPage({
    super.key,
    required this.userVideoId,
    required this.sentenceId,
    required this.sentenceText,
    required this.idx,
    required this.total,
  });
  final String userVideoId;
  final String sentenceId;
  final String sentenceText;
  final int idx;
  final int total;

  @override
  ConsumerState<RecordingPage> createState() => _RecordingPageState();
}

class _RecordingPageState extends ConsumerState<RecordingPage> {
  final _recorder = AudioRecorder();
  final _watch = Stopwatch();
  bool _recording = false;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_recording) {
      await _stopAndSubmit();
      return;
    }
    if (!await _recorder.hasPermission()) {
      setState(() => _error = 'Cần cấp quyền micro trong Cài đặt để ghi âm');
      return;
    }
    final dir = await getTemporaryDirectory();
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: '${dir.path}/shadow_${DateTime.now().millisecondsSinceEpoch}.m4a');
    _watch..reset()..start();
    setState(() {
      _recording = true;
      _error = null;
    });
  }

  Future<void> _stopAndSubmit() async {
    _watch.stop();
    final path = await _recorder.stop();
    setState(() {
      _recording = false;
      _sending = true;
    });
    if (path == null) {
      setState(() {
        _sending = false;
        _error = 'Không lưu được bản ghi, thử lại';
      });
      return;
    }
    try {
      final attemptId = await ref.read(submitAttemptUseCaseProvider)(SubmitAttemptParams(
        userVideoId: widget.userVideoId,
        sentenceId: widget.sentenceId,
        audio: File(path),
        durationMs: _watch.elapsedMilliseconds,
      ));
      if (mounted) {
        context.go('/score/$attemptId?uv=${widget.userVideoId}&idx=${widget.idx}&total=${widget.total}');
      }
    } catch (e) {
      setState(() {
        _sending = false;
        _error = 'Gửi bản ghi thất bại: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ghi âm')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const Spacer(),
          Text(widget.sentenceText, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Text(_recording ? 'Đang ghi... chạm để dừng' : 'Nghe xong, chạm để nói theo'),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const Spacer(),
          GestureDetector(
            onTap: _sending ? null : _toggle,
            child: CircleAvatar(
              radius: 40,
              backgroundColor: _recording ? Colors.red : Colors.black87,
              child: _sending
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Icon(_recording ? Icons.stop : Icons.mic, color: Colors.white, size: 36),
            ),
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}
