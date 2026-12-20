import '../../domain/entities/progress_summary.dart';

class ProgressModel {
  static ProgressSummary fromJson(Map<String, dynamic> j) {
    final totals = j['totals'] as Map<String, dynamic>;
    final vocab = j['vocabulary'] as Map<String, dynamic>;
    return ProgressSummary(
      streak: ((j['streak'] as Map)['current'] as num).toInt(),
      sentences: (totals['sentences'] as num).toInt(),
      seconds: (totals['seconds'] as num).toInt(),
      wordsLearned: (totals['words_learned'] as num).toInt(),
      avgScore: (totals['avg_score'] as num?)?.toInt(),
      videosDone: (totals['videos_done'] as num).toInt(),
      trend: ((j['score_trend'] as List?) ?? const []).cast<Map<String, dynamic>>().map((p) =>
          ScorePoint(p['date'] as String, (p['avg_overall'] as num).toInt())).toList(),
      vocabTotal: (vocab['total'] as num).toInt(),
      vocabDue: (vocab['due'] as num).toInt(),
    );
  }
}
