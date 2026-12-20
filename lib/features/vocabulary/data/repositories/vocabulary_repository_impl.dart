import '../../domain/entities/vocabulary.dart';
import '../../domain/repositories/vocabulary_repository.dart';
import '../datasources/vocabulary_remote_datasource.dart';
import '../models/vocabulary_model.dart';

class VocabularyRepositoryImpl implements VocabularyRepository {
  VocabularyRepositoryImpl(this._remote);
  final VocabularyRemoteDataSource _remote;

  @override
  Future<List<VocabCategory>> categories() async =>
      ((await _remote.categories())['items'] as List)
          .cast<Map<String, dynamic>>()
          .map(VocabularyModel.category)
          .toList();

  @override
  Future<VocabCategory> createCategory(String name) async =>
      VocabularyModel.category(await _remote.createCategory(name));

  @override
  Future<List<VocabItem>> items({String? categoryId, String? query}) async =>
      ((await _remote.items(categoryId: categoryId, query: query))['items']
              as List)
          .cast<Map<String, dynamic>>()
          .map(VocabularyModel.item)
          .toList();

  @override
  Future<DictionaryEntry> lookupWord(String word) async =>
      VocabularyModel.dictionaryEntry(await _remote.lookupWord(word));

  @override
  Future<VocabItem> createItem(NewVocabItem item) async =>
      VocabularyModel.item(await _remote.createItem({
        'word': item.word,
        'meaning_vi': item.meaningVi,
        'category_id': item.categoryId,
        if (item.ipa != null) 'ipa': item.ipa,
        if (item.pos != null) 'pos': item.pos,
        if (item.exampleEn != null) 'example_en': item.exampleEn,
        if (item.audioUrl != null) 'audio_url': item.audioUrl,
        if (item.acceptedAnswers.isNotEmpty)
          'accepted_answers': item.acceptedAnswers,
      }));

  @override
  Future<void> deleteItem(String id) => _remote.deleteItem(id);
}
