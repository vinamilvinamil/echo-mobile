import '../../domain/entities/vocabulary.dart';

class VocabularyModel {
  static VocabCategory category(Map<String, dynamic> j) => VocabCategory(
        id: j['id'] as String,
        name: j['name'] as String,
        total: (j['total'] as num? ?? 0).toInt(),
      );

  static VocabItem item(Map<String, dynamic> j) => VocabItem(
        id: j['id'] as String,
        word: j['word'] as String,
        meaningVi: j['meaning_vi'] as String,
        categoryId: j['category_id'] as String,
        ipa: j['ipa'] as String?,
        pos: j['pos'] as String?,
        exampleEn: j['example_en'] as String?,
        acceptedAnswers: ((j['accepted_answers'] as List?) ?? const []).cast<String>(),
      );
}
