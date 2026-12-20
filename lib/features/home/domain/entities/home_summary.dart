class ContinueItem {
  const ContinueItem({required this.userVideoId, required this.title, required this.thumbnailUrl, required this.progressPct});
  final String userVideoId;
  final String title;
  final String? thumbnailUrl;
  final int progressPct;
}

class HomeSummary {
  const HomeSummary({
    required this.goalDone,
    required this.goalTarget,
    required this.streakCurrent,
    required this.weekDone,
    required this.continueItems,
  });
  final int goalDone;
  final int goalTarget;
  final int streakCurrent;
  final List<bool> weekDone;
  final List<ContinueItem> continueItems;
}
