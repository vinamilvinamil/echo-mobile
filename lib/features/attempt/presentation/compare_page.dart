import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart' hide PlayerState;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../domain/entities/attempt.dart';
import 'attempt_providers.dart';

/// So sánh câu gốc với câu người học nói, từng từ được tô theo kết quả chấm.
class ComparePage extends ConsumerStatefulWidget {
  const ComparePage(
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
  ConsumerState<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends ConsumerState<ComparePage> {
  final _audioPlayer = AudioPlayer();
  YoutubePlayerController? _youtubeController;
  StreamSubscription<void>? _completionSubscription;
  bool _isPlaying = false;
  bool _youtubeIsPlaying = false;
  bool _youtubeReady = false;
  bool _youtubeHasStarted = false;
  String? _playbackError;

  @override
  void initState() {
    super.initState();
    final attempt = widget.localAttempt;
    final videoId = attempt?.youtubeVideoId;
    final startMs = attempt?.sentenceStartMs;
    final endMs = attempt?.sentenceEndMs;
    if (videoId != null && startMs != null && endMs != null) {
      final startSeconds = startMs < 0 ? 0 : startMs ~/ 1000;
      final endSeconds =
          endMs <= startMs ? startSeconds + 1 : (endMs + 999) ~/ 1000;
      _youtubeController = YoutubePlayerController(
        initialVideoId: videoId,
        flags: YoutubePlayerFlags(
          autoPlay: false,
          controlsVisibleAtStart: true,
          startAt: startSeconds,
          endAt: endSeconds,
        ),
      );
      _youtubeController!.addListener(_onYoutubeValueChanged);
    }
    _completionSubscription = _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  @override
  void dispose() {
    _completionSubscription?.cancel();
    _youtubeController?.removeListener(_onYoutubeValueChanged);
    _youtubeController?.dispose();
    unawaited(_disposeAudio());
    super.dispose();
  }

  Future<void> _disposeAudio() async {
    await _audioPlayer.dispose();
    final path = widget.localAttempt?.audioPath;
    if (path == null) return;
    try {
      await File(path).delete();
    } catch (_) {}
  }

  Future<void> _togglePlayback(String path) async {
    try {
      if (_isPlaying) {
        await _audioPlayer.stop();
        if (mounted) setState(() => _isPlaying = false);
        return;
      }

      setState(() => _playbackError = null);
      await _audioPlayer.play(DeviceFileSource(path));
      if (mounted) setState(() => _isPlaying = true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _playbackError = 'Không phát được bản ghi: $error';
        });
      }
    }
  }

  void _onYoutubeValueChanged() {
    final controller = _youtubeController;
    if (controller == null || !mounted) return;

    final isPlaying = controller.value.playerState == PlayerState.playing;
    final isReady = controller.value.isReady;
    if (isPlaying != _youtubeIsPlaying || isReady != _youtubeReady) {
      setState(() {
        _youtubeIsPlaying = isPlaying;
        _youtubeReady = isReady;
      });
    }
  }

  void _toggleYoutubeSegment() {
    final controller = _youtubeController;
    final attempt = widget.localAttempt;
    final startMs = attempt?.sentenceStartMs;
    final endMs = attempt?.sentenceEndMs;
    if (controller == null ||
        !_youtubeReady ||
        startMs == null ||
        endMs == null) {
      return;
    }

    if (_youtubeIsPlaying) {
      controller.pause();
      return;
    }

    final positionMs = controller.value.position.inMilliseconds;
    if (!_youtubeHasStarted ||
        controller.value.playerState == PlayerState.ended ||
        positionMs < startMs ||
        positionMs >= endMs) {
      _youtubeHasStarted = true;
      controller.seekTo(Duration(milliseconds: startMs));
    } else {
      controller.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.localAttempt != null
        ? _body(context, widget.localAttempt!)
        : ref.watch(attemptStreamProvider(widget.attemptId)).when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (a) => _body(context, a),
            );
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(children: [
        NavHeader(
            back: '/practice/${widget.uvId}?idx=${widget.idx}',
            title: 'So sánh',
            sub: 'Câu ${widget.idx + 1} / ${widget.total}'),
        Expanded(child: content),
      ]),
    );
  }

  Widget _body(BuildContext context, Attempt a) => ListView(children: [
        EchoCard(
            padding: const EdgeInsets.all(18),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Câu gốc',
                  style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
              const SizedBox(height: 6),
              Text(a.sentenceText,
                  style: const TextStyle(
                      fontSize: 20, height: 1.35, fontWeight: FontWeight.w600)),
            ])),
        if (_youtubeController != null) ...[
          const SizedBox(height: 12),
          EchoCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text('Câu gốc trong video',
                      style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 220,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: YoutubePlayer(
                          controller: _youtubeController!,
                          showVideoProgressIndicator: true,
                          aspectRatio: 16 / 9,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: _youtubeIsPlaying
                          ? 'Tạm dừng câu gốc'
                          : 'Phát hoặc nghe lại câu gốc',
                      onPressed: _youtubeReady ? _toggleYoutubeSegment : null,
                      icon: Icon(
                        _youtubeIsPlaying
                            ? Icons.pause_circle
                            : Icons.play_circle,
                        size: 38,
                        color: EchoTokens.ink,
                      ),
                    ),
                  ],
                ),
                if (!_youtubeReady)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text('Đang tải video gốc…',
                        style:
                            TextStyle(fontSize: 12, color: EchoTokens.muted)),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        EchoCard(
            padding: const EdgeInsets.all(18),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Bạn nói',
                  style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
              const SizedBox(height: 6),
              if (a.words.isEmpty)
                const Text('Chưa có kết quả từng từ',
                    style: TextStyle(color: EchoTokens.muted))
              else
                Wrap(spacing: 6, runSpacing: 4, children: [
                  for (final w in a.words)
                    Text(
                      w.status == 'missing'
                          ? w.expected
                          : (w.recognized ?? w.expected),
                      style: TextStyle(
                        fontSize: 20,
                        height: 1.5,
                        color: w.status == 'correct'
                            ? EchoTokens.ink
                            : (w.status == 'missing'
                                ? EchoTokens.muted
                                : EchoTokens.danger),
                        decoration: w.status == 'missing'
                            ? TextDecoration.underline
                            : (w.status == 'wrong'
                                ? TextDecoration.lineThrough
                                : null),
                        decorationStyle: TextDecorationStyle.dotted,
                        fontWeight: w.status == 'correct'
                            ? FontWeight.w400
                            : FontWeight.w600,
                      ),
                    ),
                ]),
              const SizedBox(height: 10),
              const Row(children: [
                Text('■ ', style: TextStyle(color: EchoTokens.ink)),
                Text('Đúng  ',
                    style: TextStyle(fontSize: 13, color: EchoTokens.tertiary)),
                Text('■ ', style: TextStyle(color: EchoTokens.danger)),
                Text('Sai  ',
                    style: TextStyle(fontSize: 13, color: EchoTokens.tertiary)),
                Text('■ ', style: TextStyle(color: EchoTokens.muted)),
                Text('Bỏ sót',
                    style: TextStyle(fontSize: 13, color: EchoTokens.tertiary)),
              ]),
            ])),
        const SizedBox(height: 12),
        EchoCard(
            padding: const EdgeInsets.all(18),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  'Âm thanh của bạn · ${((a.durationMs ?? 0) / 1000).toStringAsFixed(1)} giây',
                  style:
                      const TextStyle(fontSize: 13, color: EchoTokens.muted)),
              const SizedBox(height: 12),
              if (a.audioPath == null)
                const Text('Không có file ghi âm để phát lại',
                    style: TextStyle(fontSize: 13, color: EchoTokens.muted))
              else
                Row(children: [
                  IconButton(
                    tooltip: _isPlaying ? 'Dừng phát' : 'Phát bản ghi',
                    onPressed: () => _togglePlayback(a.audioPath!),
                    icon: Icon(
                      _isPlaying
                          ? Icons.stop_circle_outlined
                          : Icons.play_circle_outline,
                      size: 32,
                      color: EchoTokens.ink,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _playbackError ??
                          (_isPlaying
                              ? 'Đang phát bản ghi'
                              : 'Nghe lại bản ghi'),
                      style: TextStyle(
                        fontSize: 13,
                        color: _playbackError == null
                            ? EchoTokens.muted
                            : EchoTokens.danger,
                      ),
                    ),
                  ),
                ]),
            ])),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Xem điểm',
          dark: true,
          onPressed: () => context.go(
            '/score/${a.id}?uv=${widget.uvId}&idx=${widget.idx}&total=${widget.total}',
            extra: a.isLocal ? a : null,
          ),
        ),
      ]);
}
