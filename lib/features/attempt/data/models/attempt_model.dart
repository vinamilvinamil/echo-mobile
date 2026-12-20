import '../../domain/entities/attempt.dart';

class AttemptModel {
  static Attempt fromJson(Map<String, dynamic> j) {
    final s = j['score'] as Map<String, dynamic>?;
    final sentence = (j['sentence'] as Map<String, dynamic>?) ?? const {};
    final modelVersion = (j['model_version'] ?? s?['model_version']) as String?;
    return Attempt(
      id: j['attempt_id'] as String,
      status: j['status'] as String,
      sentenceText: (sentence['text_en'] ?? '') as String,
      overall: (s?['overall'] as num?)?.toInt(),
      pronunciation: (s?['pronunciation'] as num?)?.toInt(),
      rhythm: (s?['rhythm'] as num?)?.toInt(),
      intonation: (s?['intonation'] as num?)?.toInt(),
      confidence: s?['confidence'] as String?,
      isLocal: modelVersion?.startsWith('sherpa-onnx-') ?? false,
      words: ((j['words'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map((w) => WordResult(
                idx: (w['idx'] as num).toInt(),
                expected: w['expected'] as String,
                recognized: w['recognized'] as String?,
                status: w['status'] as String,
                score: (w['score'] as num).toInt(),
              ))
          .toList(),
    );
  }
}
