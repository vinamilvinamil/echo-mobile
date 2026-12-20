class VocabCategory {
  const VocabCategory({required this.id, required this.name, required this.total});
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
    this.acceptedAnswers = const [],
  });
  final String id;
  final String word;
  final String meaningVi;
  final String categoryId;
  final String? ipa;
  final String? pos;
  final String? exampleEn;
  final List<String> acceptedAnswers;
}

class NewVocabItem {
  const NewVocabItem({required this.word, required this.meaningVi, required this.categoryId, this.ipa, this.exampleEn, this.acceptedAnswers = const []});
  final String word;
  final String meaningVi;
  final String categoryId;
  final String? ipa;
  final String? exampleEn;
  final List<String> acceptedAnswers;
}
