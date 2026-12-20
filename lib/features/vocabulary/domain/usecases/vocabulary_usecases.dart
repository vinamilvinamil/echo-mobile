import '../../../../core/usecase/usecase.dart';
import '../entities/vocabulary.dart';
import '../repositories/vocabulary_repository.dart';

class ListCategoriesUseCase extends UseCase<List<VocabCategory>, NoParams> {
  const ListCategoriesUseCase(this._repo);
  final VocabularyRepository _repo;
  @override
  Future<List<VocabCategory>> call(NoParams _) => _repo.categories();
}

class CreateCategoryUseCase extends UseCase<VocabCategory, String> {
  const CreateCategoryUseCase(this._repo);
  final VocabularyRepository _repo;
  @override
  Future<VocabCategory> call(String name) => _repo.createCategory(name);
}

class ListItemsUseCase
    extends UseCase<List<VocabItem>, ({String? categoryId, String? query})> {
  const ListItemsUseCase(this._repo);
  final VocabularyRepository _repo;
  @override
  Future<List<VocabItem>> call(({String? categoryId, String? query}) p) =>
      _repo.items(categoryId: p.categoryId, query: p.query);
}

class LookupDictionaryUseCase extends UseCase<DictionaryEntry, String> {
  const LookupDictionaryUseCase(this._repo);
  final VocabularyRepository _repo;
  @override
  Future<DictionaryEntry> call(String word) => _repo.lookupWord(word);
}

class CreateItemUseCase extends UseCase<VocabItem, NewVocabItem> {
  const CreateItemUseCase(this._repo);
  final VocabularyRepository _repo;
  @override
  Future<VocabItem> call(NewVocabItem item) => _repo.createItem(item);
}

class DeleteItemUseCase extends UseCase<void, String> {
  const DeleteItemUseCase(this._repo);
  final VocabularyRepository _repo;
  @override
  Future<void> call(String id) => _repo.deleteItem(id);
}
