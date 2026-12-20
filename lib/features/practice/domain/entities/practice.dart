class Sentence {
  const Sentence({required this.id, required this.idx, required this.startMs, required this.endMs, required this.textEn, this.textVi});
  final String id;
  final int idx;
  final int startMs;
  final int endMs;
  final String textEn;
  final String? textVi;
}

class PracticeData {
  const PracticeData({required this.userVideoId, required this.title, required this.youtubeId, required this.lastIdx, required this.sentences});
  final String userVideoId;
  final String title;
  final String youtubeId;
  final int lastIdx;
  final List<Sentence> sentences;
}
