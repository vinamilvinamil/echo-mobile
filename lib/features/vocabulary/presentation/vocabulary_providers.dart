import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/usecase/usecase.dart';
import '../../../di/providers.dart';
import '../domain/entities/vocabulary.dart';

final categoriesProvider = FutureProvider.autoDispose<List<VocabCategory>>(
  (ref) => ref.watch(listCategoriesUseCaseProvider)(const NoParams()),
);

/// Nhóm đang lọc. null nghĩa là tất cả.
final selectedCategoryProvider = StateProvider.autoDispose<String?>((ref) => null);

final vocabItemsProvider = FutureProvider.autoDispose<List<VocabItem>>((ref) {
  final cat = ref.watch(selectedCategoryProvider);
  return ref.watch(listItemsUseCaseProvider)((categoryId: cat, query: null));
});
