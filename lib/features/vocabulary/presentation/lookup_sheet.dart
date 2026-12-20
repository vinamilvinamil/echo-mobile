import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../di/providers.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/vocabulary.dart';
import 'vocabulary_providers.dart';

/// Tra từ: người dùng nhập nghĩa, lưu vào nhóm đang chọn (hoặc nhóm đầu tiên).
/// Chưa có API từ điển nên nghĩa do người dùng nhập. Thay bằng dịch vụ từ điển khi có.
Future<void> showLookupSheet(BuildContext context, WidgetRef ref, String word, String exampleEn) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final meaning = TextEditingController();
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(word, style: Theme.of(ctx).textTheme.headlineSmall),
          const SizedBox(height: 12),
          TextField(controller: meaning, decoration: const InputDecoration(hintText: 'Nghĩa tiếng Việt')),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              final text = meaning.text.trim();
              if (text.isEmpty) return;
              final cats = await ref.read(listCategoriesUseCaseProvider)(const NoParams());
              final cat = cats.isNotEmpty ? cats.first : await ref.read(createCategoryUseCaseProvider)('Chung');
              final VocabItem item = await ref.read(createItemUseCaseProvider)(NewVocabItem(
                word: word.replaceAll(RegExp(r'[^A-Za-z\-\s]'), '').trim().toLowerCase(),
                meaningVi: text,
                categoryId: cat.id,
                exampleEn: exampleEn,
              ));
              ref.invalidate(vocabItemsProvider);
              ref.invalidate(categoriesProvider);
              if (ctx.mounted) Navigator.pop(ctx);
              //return item;
            },
            child: const Text('Lưu vào từ vựng'),
          ),
        ]),
      );
    },
  );
}
