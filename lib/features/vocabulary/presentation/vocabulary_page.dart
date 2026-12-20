import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../domain/entities/vocabulary.dart';
import 'vocabulary_providers.dart';

/// Từ vựng theo nhóm, theo thiết kế "Vocabulary": bộ lọc nhóm, danh sách, nút ôn.
class VocabularyPage extends ConsumerWidget {
  const VocabularyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriesProvider);
    final items = ref.watch(vocabItemsProvider);
    final selected = ref.watch(selectedCategoryProvider);
    final list = cats.valueOrNull ?? const <VocabCategory>[];
    final total = list.fold<int>(0, (a, c) => a + c.total);
    final nameOf = {for (final c in list) c.id: c.name};
    final selName = selected == null ? 'tất cả' : (nameOf[selected] ?? '');
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(children: [
        NavHeader(back: '/progress', title: 'Từ vựng'),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text('$total từ · ${list.length} nhóm', style: const TextStyle(fontSize: 15, color: EchoTokens.muted)),
        ),
        SizedBox(height: 40, child: ListView(scrollDirection: Axis.horizontal, children: [
          EchoChip(label: 'Tất cả $total', selected: selected == null, onTap: () => ref.read(selectedCategoryProvider.notifier).state = null),
          for (final c in list)
            EchoChip(label: '${c.name} ${c.total}', selected: selected == c.id, onTap: () => ref.read(selectedCategoryProvider.notifier).state = c.id),
        ])),
        const SizedBox(height: 14),
        Expanded(child: items.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (rows) => rows.isEmpty
              ? const Center(child: Text('Chưa có từ nào. Lưu từ khi luyện bằng cách chạm vào từ.',
                  textAlign: TextAlign.center, style: TextStyle(color: EchoTokens.muted)))
              : ListView(padding: const EdgeInsets.only(bottom: 120), children: [
                  SectionLabel('${selected == null ? 'Tất cả' : nameOf[selected] ?? ''} · ${rows.length} từ',
                      trailing: null),
                  EchoGroup(children: [
                    for (final it in rows)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(it.word, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(it.meaningVi, style: const TextStyle(fontSize: 14, color: EchoTokens.tertiary)),
                          ])),
                          Text(nameOf[it.categoryId] ?? '', style: const TextStyle(fontSize: 12, color: EchoTokens.muted)),
                        ]),
                      ),
                  ]),
                ]),
        )),
        PrimaryButton(
          label: 'Ôn $selName',
          onPressed: list.isEmpty ? null : () => context.push('/review-mode', extra: selected),
        ),
      ]),
    );
  }
}
