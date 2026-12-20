import '../../domain/entities/review.dart';

class ReviewModel {
  static ReviewSession session(Map<String, dynamic> j) => ReviewSession(
        sessionId: j['session_id'] as String,
        cards: (j['cards'] as List).cast<Map<String, dynamic>>().map((c) => ReviewCard(
              itemId: c['item_id'] as String,
              meaningVi: (c['meaning_vi'] ?? '') as String,
              word: c['word'] as String?,
              ipa: c['ipa'] as String?,
              pos: c['pos'] as String?,
              exampleEn: c['example_en'] as String?,
              exampleBlank: c['example_blank'] as String?,
            )).toList(),
      );

  static ReviewResult result(Map<String, dynamic> j) => ReviewResult(
        isCorrect: j['is_correct'] as bool?,
        correctAnswer: j['correct_answer'] as String?,
      );

  static ReviewSummary summary(Map<String, dynamic> j) => ReviewSummary(
        again: (j['again'] as num).toInt(),
        hard: (j['hard'] as num).toInt(),
        good: (j['good'] as num).toInt(),
        retryItemIds: (j['retry_item_ids'] as List).cast<String>(),
      );
}
