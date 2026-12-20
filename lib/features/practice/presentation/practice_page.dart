import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../../di/providers.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../../vocabulary/presentation/lookup_sheet.dart';
import '../domain/entities/practice.dart';
import 'practice_providers.dart';

/// Luyện shadowing: video YouTube thật, câu hiện tại, tự dừng, tra từ, ghi âm.
class PracticePage extends ConsumerStatefulWidget {
  const PracticePage({super.key, required this.uvId, this.initialIndex});
  final String uvId;
  final int? initialIndex;

  @override
  ConsumerState<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends ConsumerState<PracticePage> {
  YoutubePlayerController? _yt;
  Timer? _ticker;
  int _index = 0;
  bool _autoPause = true;

  @override
  void dispose() {
    _ticker?.cancel();
    _yt?.dispose();
    super.dispose();
  }

  void _setup(PracticeData d) {
    if (_yt != null || d.youtubeId.isEmpty) return;

    _index = (widget.initialIndex ?? d.lastIdx)
        .clamp(0, d.sentences.isEmpty ? 0 : d.sentences.length - 1)
        .toInt();

    _yt = YoutubePlayerController(
      initialVideoId: d.youtubeId,
      flags: const YoutubePlayerFlags(autoPlay: false),
    );

    _ticker = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) {
        final yt = _yt;

        if (yt == null || d.sentences.isEmpty || !yt.value.isPlaying) {
          return;
        }

        final positionMs = yt.value.position.inMilliseconds;

        // CASE 1: Auto Pause ON
        if (_autoPause) {
          final currentSentence = d.sentences[_index];

          if (positionMs >= currentSentence.endMs) {
            yt.pause();
          }

          return;
        }

        // CASE 2: Auto Pause OFF
        // Tìm câu tương ứng với timestamp hiện tại.
        final newIndex = d.sentences.indexWhere(
          (sentence) =>
              positionMs >= sentence.startMs && positionMs < sentence.endMs,
        );

        if (newIndex == -1 || newIndex == _index) return;

        // Cập nhật câu đang hiển thị.
        if (mounted) {
          setState(() {
            _index = newIndex;
          });
        }

        // Lưu tiến độ khi chuyển sang câu mới.
        unawaited(
          ref.read(saveProgressUseCaseProvider)(
            progressParams(
              d.userVideoId,
              newIndex,
              d.sentences.length,
            ),
          ),
        );
      },
    );
  }

  Future<void> _go(PracticeData d, int i) async {
    if (i < 0 || i >= d.sentences.length) return;
    setState(() => _index = i);
    _yt?.seekTo(Duration(milliseconds: d.sentences[i].startMs));
    await ref.read(saveProgressUseCaseProvider)(
        progressParams(d.userVideoId, i, d.sentences.length));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(practiceProvider(widget.uvId));
    ref.listen(
        practiceProvider(widget.uvId), (_, next) => next.whenData(_setup));
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Không tải được bài: $e')),
        data: (d) {
          if (d.sentences.isEmpty) {
            return Column(children: [
              NavHeader(back: '/library', title: 'Luyện shadowing'),
              const Expanded(
                  child: Center(
                      child: Text('Bài này chưa có câu. Hãy dán phụ đề SRT.'))),
              PrimaryButton(
                  label: 'Dán phụ đề',
                  onPressed: () => context.go('/subtitles/${widget.uvId}')),
            ]);
          }
          final s = d.sentences[_index];
          return ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                NavHeader(
                  back: '/library',
                  title: 'Luyện shadowing',
                  sub: 'Câu ${_index + 1} / ${d.sentences.length}',
                  right: TextButton(
                      onPressed: () => _lookupHint(context),
                      child: const Text('Tra từ',
                          style: TextStyle(color: Colors.black))),
                ),
                if (_yt != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: YoutubePlayer(
                        controller: _yt!, showVideoProgressIndicator: true),
                  )
                else
                  Container(
                      height: 200,
                      decoration: BoxDecoration(
                          color: EchoTokens.thumb,
                          borderRadius: BorderRadius.circular(24)),
                      alignment: Alignment.center,
                      child: const Text('Đang tải video...',
                          style: TextStyle(color: Colors.white70))),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final total = d.sentences.length;
                    final width = constraints.maxWidth;

                    int getIndex(double dx) {
                      final position = (dx / width).clamp(0.0, 0.9999);
                      return (position * total).floor().clamp(0, total - 1);
                    }

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,

                      // Chạm để chuyển đến câu
                      onTapDown: (details) {
                        final index = getIndex(details.localPosition.dx);
                        _go(d, index);
                      },

                      // Kéo để tua qua các câu
                      onHorizontalDragUpdate: (details) {
                        final index = getIndex(details.localPosition.dx);

                        if (index != _index) {
                          setState(() => _index = index);

                          _yt?.seekTo(
                            Duration(milliseconds: d.sentences[index].startMs),
                          );
                        }
                      },

                      // Lưu tiến độ sau khi kết thúc kéo
                      onHorizontalDragEnd: (_) {
                        ref.read(saveProgressUseCaseProvider)(
                          progressParams(
                            d.userVideoId,
                            _index,
                            total,
                          ),
                        );
                      },

                      child: SizedBox(
                        height: 30,
                        child: Row(
                          children: List.generate(total, (i) {
                            final selected = i == _index;
                            final completed = i < _index;

                            return Expanded(
                              child: Center(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 120),
                                  width: selected ? 18 : 5,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: selected || completed
                                        ? EchoTokens.ink
                                        : const Color(0xFFD4D4DA),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                EchoCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(children: [
                          for (final w in s.textEn.split(' '))
                            InkWell(
                              onTap: () => showLookupSheet(
                                  context,
                                  ref,
                                  w.replaceAll(RegExp(r"[^A-Za-z'\-]"), ''),
                                  s.textEn),
                              child: Padding(
                                padding:
                                    const EdgeInsets.only(right: 5, bottom: 2),
                                child: Text(w,
                                    style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        height: 1.35)),
                              ),
                            ),
                        ]),
                        if (s.textVi != null) ...[
                          const SizedBox(height: 10),
                          Text(s.textVi!,
                              style: const TextStyle(
                                  fontSize: 15,
                                  color: EchoTokens.muted,
                                  height: 1.4)),
                        ],
                      ]),
                ),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _ctl(Icons.replay, () => _go(d, _index)),
                  const SizedBox(width: 18),
                  _ctl(Icons.skip_previous, () => _go(d, _index - 1)),
                  const SizedBox(width: 18),
                  InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () {
                      final yt = _yt;
                      if (yt == null) return;
                      yt.value.isPlaying ? yt.pause() : yt.play();
                      setState(() {});
                    },
                    child: Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                            color: Colors.black, shape: BoxShape.circle),
                        child: Icon(
                            _yt?.value.isPlaying == false
                                ? Icons.pause
                                : Icons.play_arrow,
                            color: Colors.white,
                            size: 30)),
                  ),
                  const SizedBox(width: 18),
                  _ctl(Icons.skip_next, () => _go(d, _index + 1)),
                ]),
                const SizedBox(height: 14),
                EchoCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    const Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text('Tự dừng sau mỗi câu',
                              style: TextStyle(fontSize: 16)),
                          Text('Dừng để bạn nhại lại',
                              style: TextStyle(
                                  fontSize: 13, color: EchoTokens.muted)),
                        ])),
                    Switch(
                        value: _autoPause,
                        activeColor: EchoTokens.bar,
                        onChanged: (v) => setState(() => _autoPause = v)),
                  ]),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Ghi âm và so sánh',
                  dark: true,
                  onPressed: () => context.push('/record', extra: {
                    'uvId': d.userVideoId,
                    'sentenceId': s.id,
                    'text': s.textEn,
                    'idx': _index,
                    'total': d.sentences.length,
                    'youtubeId': d.youtubeId,
                    'startMs': s.startMs,
                    'endMs': s.endMs,
                  }),
                ),
              ]);
        },
      ),
    );
  }

  void _lookupHint(BuildContext context) =>
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chạm vào từ trong câu để tra')));

  Widget _ctl(IconData icon, VoidCallback onTap) => InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: EchoTokens.cardShadow),
          child: Icon(icon, color: EchoTokens.ink, size: 26),
        ),
      );
}
