import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../di/providers.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../domain/entities/vocabulary.dart';
import 'lookup_sheet.dart';
import 'vocabulary_providers.dart';

/// Từ vựng theo nhóm, theo thiết kế "Vocabulary": bộ lọc nhóm, danh sách, nút ôn.
class VocabularyPage extends ConsumerWidget {
  const VocabularyPage({super.key});

  Future<bool> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    VocabItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa từ vựng?'),
        content:
            Text('Bạn có chắc muốn xóa "${item.word}" khỏi từ vựng không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: EchoTokens.danger),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;

    try {
      await ref.read(deleteItemUseCaseProvider)(item.id);
      ref.invalidate(vocabItemsProvider);
      ref.invalidate(categoriesProvider);
      return true;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không xóa được "${item.word}": $error')),
        );
      }
      return false;
    }
  }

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
        NavHeader(
          back: '/progress',
          title: 'Từ vựng',
          right: SizedBox(
            width: 40,
            height: 40,
            child: IconButton(
              tooltip: 'Thêm từ vựng',
              padding: EdgeInsets.zero,
              onPressed: () => showLookupSheet(context, ref, '', ''),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text('$total từ · ${list.length} nhóm',
              style: const TextStyle(fontSize: 15, color: EchoTokens.muted)),
        ),
        SizedBox(
            height: 40,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              EchoChip(
                  label: 'Tất cả $total',
                  selected: selected == null,
                  onTap: () =>
                      ref.read(selectedCategoryProvider.notifier).state = null),
              for (final c in list)
                EchoChip(
                    label: '${c.name} ${c.total}',
                    selected: selected == c.id,
                    onTap: () => ref
                        .read(selectedCategoryProvider.notifier)
                        .state = c.id),
            ])),
        const SizedBox(height: 14),
        Expanded(
            child: items.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (rows) => rows.isEmpty
              ? const Center(
                  child: Text('Chưa có từ nào. Nhấn + để tra và thêm từ mới.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: EchoTokens.muted)))
              : ListView(
                  padding: const EdgeInsets.only(bottom: 120),
                  children: [
                      SectionLabel(
                          '${selected == null ? 'Tất cả' : nameOf[selected] ?? ''} · ${rows.length} từ',
                          trailing: null),
                      EchoGroup(children: [
                        for (final it in rows)
                          Dismissible(
                            key: ValueKey(it.id),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) =>
                                _confirmDelete(context, ref, it),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              color: EchoTokens.danger,
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.delete_outline,
                                      color: Colors.white),
                                  SizedBox(height: 4),
                                  Text(
                                    'Xóa',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              child: Row(children: [
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(it.word,
                                          style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w600)),
                                      if (it.ipa != null || it.pos != null) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          [
                                            if (it.ipa != null) it.ipa!,
                                            if (it.pos != null) it.pos!
                                          ].join(' · '),
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: EchoTokens.muted),
                                        ),
                                      ],
                                      const SizedBox(height: 2),
                                      Text(it.meaningVi,
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: EchoTokens.tertiary)),
                                      if (it.exampleEn != null) ...[
                                        const SizedBox(height: 4),
                                        Text(it.exampleEn!,
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: EchoTokens.muted)),
                                      ],
                                    ])),
                                Text(nameOf[it.categoryId] ?? '',
                                    style: const TextStyle(
                                        fontSize: 12, color: EchoTokens.muted)),
                              ]),
                            ),
                          ),
                      ]),
                    ]),
        )),
        PrimaryButton(
          label: 'Ôn $selName',
          onPressed: total == 0
              ? null
              : () => context.push('/review-mode', extra: selected),
        ),
      ]),
    );
  }
}
