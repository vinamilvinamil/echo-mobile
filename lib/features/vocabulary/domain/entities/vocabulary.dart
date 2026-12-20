class VocabCategory {
  const VocabCategory(
      {required this.id, required this.name, required this.total});
  final String id;
  final String name;
  final int total;
}

class VocabItem {
  const VocabItem({
    required this.id,
    required this.word,
    required this.meaningVi,
    required this.categoryId,
    this.ipa,
    this.pos,
    this.exampleEn,
    this.audioUrl,
    this.acceptedAnswers = const [],
  });
  final String id;
  final String word;
  final String meaningVi;
  final String categoryId;
  final String? ipa;
  final String? pos;
  final String? exampleEn;
  final String? audioUrl;
  final List<String> acceptedAnswers;
}

class NewVocabItem {
  const NewVocabItem({
    required this.word,
    required this.meaningVi,
    required this.categoryId,
    this.ipa,
    this.pos,
    this.exampleEn,
    this.audioUrl,
    this.acceptedAnswers = const [],
  });
  final String word;
  final String meaningVi;
  final String categoryId;
  final String? ipa;
  final String? pos;
  final String? exampleEn;
  final String? audioUrl;
  final List<String> acceptedAnswers;
}

class DictionaryEntry {
  const DictionaryEntry({
    required this.word,
    required this.meanings,
    this.phonetic,
    this.audioUrl,
    this.sourceName,
    this.sourceLicense,
    this.sourceUrl,
  });

  final String word;
  final String? phonetic;
  final String? audioUrl;
  final String? sourceName;
  final String? sourceLicense;
  final String? sourceUrl;
  final List<DictionaryMeaning> meanings;
}

class DictionaryMeaning {
  const DictionaryMeaning({
    required this.pos,
    required this.definition,
    this.example,
  });

  final String pos;
  final String definition;
  final String? example;
}
