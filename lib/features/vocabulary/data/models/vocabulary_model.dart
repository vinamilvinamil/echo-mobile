import '../../domain/entities/vocabulary.dart';

class VocabularyModel {
  static VocabCategory category(Map<String, dynamic> j) => VocabCategory(
        id: j['id'] as String,
        name: j['name'] as String,
        total: (j['total'] as num? ?? 0).toInt(),
      );

  static DictionaryEntry dictionaryEntry(Map<String, dynamic> j) {
    final source = j['source'] as Map<String, dynamic>?;
    return DictionaryEntry(
      word: j['word'] as String,
      phonetic: j['phonetic'] as String?,
      audioUrl: j['audio_url'] as String?,
      sourceName: source?['name'] as String?,
      sourceLicense: source?['license'] as String?,
      sourceUrl: source?['url'] as String?,
      meanings: ((j['meanings'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((meaning) => DictionaryMeaning(
                pos: meaning['pos'] as String? ?? 'other',
                definition: meaning['definition'] as String? ?? '',
                example: meaning['example'] as String?,
              ))
          .where((meaning) => meaning.definition.isNotEmpty)
          .toList(),
    );
  }

  static VocabItem item(Map<String, dynamic> j) => VocabItem(
        id: j['id'] as String,
        word: j['word'] as String,
        meaningVi: j['meaning_vi'] as String,
        categoryId: j['category_id'] as String,
        ipa: j['ipa'] as String?,
        pos: j['pos'] as String?,
        exampleEn: j['example_en'] as String?,
        audioUrl: j['audio_url'] as String?,
        acceptedAnswers:
            ((j['accepted_answers'] as List?) ?? const []).cast<String>(),
      );
}
