import 'package:echo_mobile/core/usecase/usecase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../di/providers.dart';
import '../domain/entities/vocabulary.dart';
import 'vocabulary_providers.dart';

class VocabularyPage extends ConsumerWidget {
  const VocabularyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriesProvider);
    final items = ref.watch(vocabItemsProvider);
    final selected = ref.watch(selectedCategoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Từ vựng'),
        actions: [
          TextButton(onPressed: () => context.push('/review-mode', extra: selected), child: const Text('Ôn tập')),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: Column(children: [
        SizedBox(
          height: 52,
          child: cats.when(
            loading: () => const SizedBox.shrink(),
            error: (e, _) => Text('$e'),
            data: (list) => ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _chip(context, ref, 'Tất cả', null, selected == null),
                for (final c in list) _chip(context, ref, '${c.name} ${c.total}', c.id, selected == c.id),
              ],
            ),
          ),
        ),
        Expanded(
          child: items.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (list) => list.isEmpty
                ? const Center(child: Text('Chưa có từ nào. Lưu từ khi luyện, hoặc chạm nút + để thêm.'))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final it = list[i];
                      return Dismissible(
                        key: ValueKey(it.id),
                        direction: DismissDirection.endToStart,
                        background: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Icon(Icons.delete, color: Colors.white)),
                        onDismissed: (_) async {
                          await ref.read(deleteItemUseCaseProvider)(it.id);
                          ref.invalidate(vocabItemsProvider);
                          ref.invalidate(categoriesProvider);
                        },
                        child: ListTile(
                          title: Text(it.word),
                          subtitle: Text('${it.ipa ?? ''} ${it.meaningVi}'.trim()),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ]),
    );
  }

  Widget _chip(BuildContext context, WidgetRef ref, String label, String? id, bool selected) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => ref.read(selectedCategoryProvider.notifier).state = id,
        ),
      );

  Future<void> _addDialog(BuildContext context, WidgetRef ref) async {
    final word = TextEditingController();
    final meaning = TextEditingController();
    final cats = await ref.read(listCategoriesUseCaseProvider)(const NoParams());
    if (cats.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tạo nhóm trước khi thêm từ')));
      }
      return;
    }
    String categoryId = ref.read(selectedCategoryProvider) ?? cats.first.id;
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Thêm từ'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: word, decoration: const InputDecoration(hintText: 'Từ tiếng Anh')),
            TextField(controller: meaning, decoration: const InputDecoration(hintText: 'Nghĩa tiếng Việt')),
            DropdownButton<String>(
              value: categoryId,
              isExpanded: true,
              items: [for (final c in cats) DropdownMenuItem(value: c.id, child: Text(c.name))],
              onChanged: (v) => setS(() => categoryId = v ?? categoryId),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
            FilledButton(
              onPressed: () async {
                if (word.text.trim().isEmpty || meaning.text.trim().isEmpty) return;
                await ref.read(createItemUseCaseProvider)(NewVocabItem(
                  word: word.text.trim(),
                  meaningVi: meaning.text.trim(),
                  categoryId: categoryId,
                ));
                ref.invalidate(vocabItemsProvider);
                ref.invalidate(categoriesProvider);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }
}
