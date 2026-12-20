import '../../domain/entities/practice.dart';

class PracticeModel {
  static PracticeData fromJson(Map<String, dynamic> uv, Map<String, dynamic> sents) {
    final v = (uv['video'] as Map<String, dynamic>?) ?? const {};
    return PracticeData(
      userVideoId: uv['user_video_id'] as String,
      title: (v['title'] ?? 'Bài học') as String,
      youtubeId: (v['youtube_id'] ?? '') as String,
      lastIdx: (uv['last_idx'] as num).toInt(),
      sentences: (sents['items'] as List).cast<Map<String, dynamic>>().map((s) => Sentence(
            id: s['id'] as String,
            idx: (s['idx'] as num).toInt(),
            startMs: (s['start_ms'] as num).toInt(),
            endMs: (s['end_ms'] as num).toInt(),
            textEn: s['text_en'] as String,
            textVi: s['text_vi'] as String?,
          )).toList(),
    );
  }
}
