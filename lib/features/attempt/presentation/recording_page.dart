import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';
import '../../../di/providers.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../data/datasources/local_speech_recognizer.dart';
import '../domain/usecases/attempt_usecases.dart';
import '../domain/usecases/local_transcript_scorer.dart';

/// Ghi âm theo thiết kế "Recording": đồng hồ, sóng âm, nội dung đang nghe, nút dừng.
class RecordingPage extends ConsumerStatefulWidget {
  const RecordingPage(
      {super.key,
      required this.userVideoId,
      required this.sentenceId,
      required this.sentenceText,
      required this.idx,
      required this.total,
      required this.youtubeVideoId,
      required this.sentenceStartMs,
      required this.sentenceEndMs});
  final String userVideoId;
  final String sentenceId;
  final String sentenceText;
  final int idx;
  final int total;
  final String youtubeVideoId;
  final int sentenceStartMs;
  final int sentenceEndMs;

  @override
  ConsumerState<RecordingPage> createState() => _RecordingPageState();
}

class _RecordingPageState extends ConsumerState<RecordingPage> {
  final _recorder = AudioRecorder();
  final _speechRecognizer = LocalSpeechRecognizer();
  final _scorer = const LocalTranscriptScorer();
  final _watch = Stopwatch();
  bool _recording = false;
  bool _sending = false;
  String? _error;
  String _processingMessage = 'Đang nhận dạng trên thiết bị…';
  int _seconds = 0;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (!await _recorder.hasPermission()) {
      if (mounted) {
        context.go(
            '/recording-issues?uv=${widget.userVideoId}&idx=${widget.idx}&total=${widget.total}');
      }
      return;
    }
    final dir = await getTemporaryDirectory();
    await _recorder.start(
      const RecordConfig(
          encoder: AudioEncoder.wav, sampleRate: 16000, numChannels: 1),
      path: '${dir.path}/shadow_${DateTime.now().millisecondsSinceEpoch}.wav',
    );
    _watch
      ..reset()
      ..start();
    setState(() {
      _recording = true;
      _error = null;
    });
    while (_recording && mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      setState(() => _seconds = _watch.elapsed.inSeconds);
    }
  }

  Future<void> _stopAndScore() async {
    _watch.stop();
    final path = await _recorder.stop();
    setState(() {
      _recording = false;
      _sending = true;
      _processingMessage = 'Đang nhận dạng trên thiết bị…';
    });
    if (path == null) {
      setState(() {
        _sending = false;
        _error = 'Không lưu được bản ghi, thử lại';
      });
      return;
    }
    try {
      final transcript = await _speechRecognizer.transcribe(
        path,
        onModelDownloadProgress: (progress) {
          if (mounted) {
            setState(() => _processingMessage =
                'Tải model nhận dạng lần đầu · ${(progress * 100).round()}%');
          }
        },
      );
      if (!mounted) return;

      setState(() => _processingMessage = 'Đang chấm độ khớp câu…');
      final attempt = _scorer.score(
        attemptId: const Uuid().v4(),
        expected: widget.sentenceText,
        transcript: transcript,
        durationMs: _watch.elapsedMilliseconds,
        audioPath: path,
        youtubeVideoId: widget.youtubeVideoId,
        sentenceStartMs: widget.sentenceStartMs,
        sentenceEndMs: widget.sentenceEndMs,
      );
      final savedAttemptId = await ref.read(submitMobileAttemptUseCaseProvider)(
        SubmitMobileAttemptParams(
          userVideoId: widget.userVideoId,
          sentenceId: widget.sentenceId,
          recognizedText: transcript,
          attempt: attempt,
        ),
      );
      if (mounted) {
        context.go(
          '/compare/$savedAttemptId?uv=${widget.userVideoId}&idx=${widget.idx}&total=${widget.total}',
          extra: attempt.copyWith(id: savedAttemptId),
        );
      }
    } catch (e) {
      try {
        await File(path).delete();
      } catch (_) {}
      if (mounted) {
        setState(() {
          _sending = false;
          _error = 'Không chấm được bản ghi trên thiết bị: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mm = _seconds ~/ 60;
    final ss = (_seconds % 60).toString().padLeft(2, '0');
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(children: [
        NavHeader(
            close: true,
            back: '/practice/${widget.userVideoId}?idx=${widget.idx}',
            sub: 'Câu ${widget.idx + 1} / ${widget.total}',
            title: 'Ghi âm'),
        EchoCard(
          padding: const EdgeInsets.all(18),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Hãy nói theo câu này',
                style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
            const SizedBox(height: 6),
            Text(widget.sentenceText,
                style: const TextStyle(
                    fontSize: 20, height: 1.35, fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(height: 18),
        Text('$mm:$ss',
            style: const TextStyle(
                fontSize: 56, fontWeight: FontWeight.w300, letterSpacing: 1)),
        Text(
            _sending
                ? _processingMessage
                : _recording
                    ? 'Đang ghi · nói như trong video'
                    : 'Nghe xong, chạm để nói theo',
            style: const TextStyle(fontSize: 15, color: EchoTokens.muted)),
        const SizedBox(height: 18),
        EchoCard(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
                height: 64,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final h in const [
                      12.0,
                      28.0,
                      16.0,
                      36.0,
                      20.0,
                      8.0,
                      32.0,
                      16.0,
                      24.0,
                      12.0,
                      30.0,
                      18.0,
                      26.0,
                      10.0,
                      22.0
                    ])
                      Container(
                          width: 4,
                          height: _recording ? h : 6.0,
                          decoration: BoxDecoration(
                              color: _recording
                                  ? EchoTokens.danger
                                  : EchoTokens.track,
                              borderRadius: BorderRadius.circular(2))),
                  ],
                ))),
        const SizedBox(height: 14),
        if (_error != null)
          Text(_error!, style: const TextStyle(color: EchoTokens.danger)),
        const Spacer(),
        InkWell(
          customBorder: const CircleBorder(),
          onTap: _sending ? null : (_recording ? _stopAndScore : _start),
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
                color: _recording ? EchoTokens.danger : Colors.white,
                shape: BoxShape.circle,
                boxShadow: EchoTokens.cardShadow),
            child: _sending
                ? const Padding(
                    padding: EdgeInsets.all(22),
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(_recording ? Icons.stop : Icons.mic,
                    color: _recording ? Colors.white : EchoTokens.ink,
                    size: 30),
          ),
        ),
        const SizedBox(height: 8),
        Text(
            _sending
                ? 'Đang xử lý trên điện thoại'
                : _recording
                    ? 'Chạm để dừng'
                    : 'Chạm để ghi',
            style: const TextStyle(fontSize: 13, color: EchoTokens.muted)),
      ]),
    );
  }
}
