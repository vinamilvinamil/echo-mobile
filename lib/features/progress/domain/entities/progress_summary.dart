class ScorePoint {
  const ScorePoint(this.date, this.avgOverall);
  final String date;
  final int avgOverall;
}

class ProgressSummary {
  const ProgressSummary({
    required this.streak,
    required this.sentences,
    required this.seconds,
    required this.wordsLearned,
    required this.avgScore,
    required this.videosDone,
    required this.trend,
    required this.vocabTotal,
    required this.vocabDue,
  });
  final int streak;
  final int sentences;
  final int seconds;
  final int wordsLearned;
  final int? avgScore;
  final int videosDone;
  final List<ScorePoint> trend;
  final int vocabTotal;
  final int vocabDue;
}
