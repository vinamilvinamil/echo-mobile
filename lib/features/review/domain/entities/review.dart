class ReviewCard {
  const ReviewCard({
    required this.itemId,
    required this.meaningVi,
    this.word,
    this.ipa,
    this.pos,
    this.exampleEn,
    this.exampleBlank,
  });
  final String itemId;
  final String meaningVi;
  final String? word; // chỉ có ở chế độ lật thẻ
  final String? ipa;
  final String? pos;
  final String? exampleEn; // chỉ có ở chế độ lật thẻ
  final String? exampleBlank; // chế độ nghe rồi gõ: câu có chỗ trống
}

class ReviewSession {
  const ReviewSession({required this.sessionId, required this.cards});
  final String sessionId;
  final List<ReviewCard> cards;
}

class ReviewResult {
  const ReviewResult({this.isCorrect, this.correctAnswer});
  final bool? isCorrect;
  final String? correctAnswer;
}

class ReviewSummary {
  const ReviewSummary({required this.again, required this.hard, required this.good, required this.retryItemIds});
  final int again;
  final int hard;
  final int good;
  final List<String> retryItemIds;
}
