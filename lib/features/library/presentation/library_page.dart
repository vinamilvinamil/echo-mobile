import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/usecase/usecase.dart';
import '../../../di/providers.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../domain/entities/library_item.dart';
import '../../vocabulary/presentation/vocabulary_providers.dart';

final libraryProvider = FutureProvider.autoDispose<List<LibraryItem>>(
  (ref) => ref.watch(getLibraryUseCaseProvider)(const NoParams()),
);

/// Thư viện: tìm kiếm, bộ lọc, thẻ từ vựng và danh sách bài đã thêm.
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});
  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  int _filter = 0;
  static const _filters = ['Tất cả', 'Hội thoại', 'Công sở', 'Phỏng vấn'];

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(libraryProvider);
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final vocabTotal = cats.fold<int>(0, (a, c) => a + c.total);
    return EchoScaffold(
      tabBar: 1,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: ListView(padding: const EdgeInsets.only(bottom: 120), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Text('Kho luyện của bạn', style: TextStyle(fontSize: 14, color: EchoTokens.muted)),
            Text('Thư viện', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
          ]),
          Container(width: 44, height: 44, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: EchoTokens.cardShadow),
              child: const Icon(Icons.search, color: EchoTokens.ink)),
        ]),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), boxShadow: EchoTokens.cardShadow),
          child: const Row(children: [
            Icon(Icons.search, size: 16, color: EchoTokens.muted),
            SizedBox(width: 10),
            Text('Tìm bài học', style: TextStyle(fontSize: 16, color: EchoTokens.muted)),
          ]),
        ),
        const SizedBox(height: 14),
        SizedBox(height: 40, child: ListView(scrollDirection: Axis.horizontal, children: [
          for (var i = 0; i < _filters.length; i++)
            EchoChip(label: _filters[i], selected: _filter == i, onTap: () => setState(() => _filter = i)),
        ])),
        const SizedBox(height: 14),
        EchoCard(
          padding: const EdgeInsets.all(16),
          child: InkWell(
            onTap: () => context.go('/vocabulary'),
            child: Row(children: [
              Container(width: 46, height: 46, decoration: BoxDecoration(color: const Color(0xFFF1F1F3), borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.menu_book_outlined, color: EchoTokens.ink)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Từ vựng', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                Text('$vocabTotal từ đã lưu', style: const TextStyle(fontSize: 13, color: EchoTokens.muted)),
              ])),
              const Icon(Icons.chevron_right, color: EchoTokens.chevron),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Bài học', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            Text('${items.valueOrNull?.length ?? 0} bài', style: const TextStyle(fontSize: 14, color: EchoTokens.muted)),
          ]),
        ),
        const SizedBox(height: 10),
        items.when(
          loading: () => const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
          error: (e, _) => Text('Không tải được thư viện: $e'),
          data: (list) => list.isEmpty
              ? const EchoCard(child: Text('Thư viện trống. Chạm nút + để thêm video.', style: TextStyle(color: EchoTokens.muted)))
              : EchoGroup(children: [
                  for (final it in list)
                    InkWell(
                      onTap: () => context.push('/practice/${it.userVideoId}'),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          ThumbBox(url: it.thumbnailUrl),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(it.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 3),
                            Text('${it.level} · ${it.channel}', maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, color: EchoTokens.muted)),
                            const SizedBox(height: 8),
                            Row(children: [
                              Expanded(child: EchoBar(value: it.progressPct / 100)),
                              const SizedBox(width: 8),
                              Text('${it.progressPct}%', style: const TextStyle(fontSize: 13, color: EchoTokens.muted)),
                            ]),
                          ])),
                        ]),
                      ),
                    ),
                ]),
        ),
      ]),
    );
  }
}
