import '../entities/vocabulary.dart';

abstract interface class VocabularyRepository {
  Future<List<VocabCategory>> categories();
  Future<VocabCategory> createCategory(String name);
  Future<List<VocabItem>> items({String? categoryId, String? query});
  Future<DictionaryEntry> lookupWord(String word);
  Future<VocabItem> createItem(NewVocabItem item);
  Future<void> deleteItem(String id);
}
