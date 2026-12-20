import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../di/providers.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../vocabulary/presentation/lookup_sheet.dart';
import '../domain/entities/practice.dart';
import 'practice_providers.dart';
import '../domain/usecases/practice_usecases.dart';

SaveProgressParams progressParams(String uvId, int index, int total) => SaveProgressParams(
      uvId,
      index,
      total == 0 ? 0 : ((index + 1) * 100 ~/ total),
    );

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
  bool _autoPause = true; // tự dừng khi hết câu để người học nhại lại

  @override
  void dispose() {
    _ticker?.cancel();
    _yt?.dispose();
    super.dispose();
  }

  void _setup(PracticeData d) {
    if (_yt != null) return;
    _index = (widget.initialIndex ?? d.lastIdx).clamp(0, d.sentences.isEmpty ? 0 : d.sentences.length - 1).toInt();
    _yt = YoutubePlayerController(
      initialVideoId: d.youtubeId,
      flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
    );
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _checkAutoPause(d));
  }

  /// Dừng khi phát vượt quá cuối câu hiện tại.
  void _checkAutoPause(PracticeData d) {
    final yt = _yt;
    if (!_autoPause || yt == null || d.sentences.isEmpty) return;
    if (!yt.value.isPlaying) return;
    final end = d.sentences[_index].endMs;
    if (yt.value.position.inMilliseconds >= end) yt.pause();
  }

  Future<void> _select(PracticeData d, int i) async {
    final s = d.sentences[i];
    setState(() => _index = i);
    _yt?.seekTo(Duration(milliseconds: s.startMs));
    await ref.read(saveProgressUseCaseProvider)(
      progressParams(d.userVideoId, i, d.sentences.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(practiceProvider(widget.uvId));
    ref.listen(practiceProvider(widget.uvId), (_, next) => next.whenData(_setup));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Luyện shadowing'),
        actions: [
          Row(children: [
            const Text('Tự dừng'),
            Switch(value: _autoPause, onChanged: (v) => setState(() => _autoPause = v)),
          ]),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Không tải được bài: $e')),
        data: (d) {
          if (d.sentences.isEmpty) return const Center(child: Text('Bài này chưa có câu nào'));
          final s = d.sentences[_index];
          return Column(children: [
            if (_yt != null) YoutubePlayer(controller: _yt!, showVideoProgressIndicator: true),
            Expanded(
              child: ListView.builder(
                itemCount: d.sentences.length,
                itemBuilder: (context, i) => ListTile(
                  selected: i == _index,
                  title: Text(d.sentences[i].textEn),
                  subtitle: d.sentences[i].textVi == null ? null : Text(d.sentences[i].textVi!),
                  onTap: () => _select(d, i),
                ),
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                // Chạm vào từ để tra nghĩa và lưu vào từ vựng
                Wrap(spacing: 4, children: [
                  for (final w in s.textEn.split(' '))
                    InkWell(
                      onTap: () => showLookupSheet(context, ref, w.replaceAll(RegExp(r'[^A-Za-z\-]'), ''), s.textEn),
                      child: Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Text(w, style: const TextStyle(fontSize: 16))),
                    ),
                ]),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.push('/record', extra: {
                    'uvId': d.userVideoId,
                    'sentenceId': s.id,
                    'text': s.textEn,
                    'idx': _index,
                    'total': d.sentences.length,
                  }),
                  child: const Text('Ghi âm câu này'),
                ),
              ]),
            ),
          ]);
        },
      ),
    );
  }
}
