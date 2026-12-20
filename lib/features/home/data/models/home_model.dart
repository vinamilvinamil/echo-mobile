import '../../domain/entities/home_summary.dart';

class HomeModel {
  static HomeSummary fromJson(Map<String, dynamic> j) {
    final goal = j['goal'] as Map<String, dynamic>;
    final streak = j['streak'] as Map<String, dynamic>;
    final week = (j['week'] as List).cast<Map<String, dynamic>>();
    final cont = (j['continue'] as List).cast<Map<String, dynamic>>();
    return HomeSummary(
      goalDone: (goal['done'] as num).toInt(),
      goalTarget: (goal['target'] as num).toInt(),
      streakCurrent: (streak['current'] as num).toInt(),
      weekDone: week.map((d) => d['done'] as bool).toList(),
      continueItems: cont.map((c) {
        final v = c['video'] as Map<String, dynamic>;
        return ContinueItem(
          userVideoId: c['user_video_id'] as String,
          title: (v['title'] ?? '') as String,
          thumbnailUrl: v['thumbnail_url'] as String?,
          progressPct: (c['progress_pct'] as num).toInt(),
        );
      }).toList(),
    );
  }
}
