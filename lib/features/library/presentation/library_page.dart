import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/usecase/usecase.dart';
import '../../../di/providers.dart';
import '../domain/entities/library_item.dart';

final libraryProvider = FutureProvider.autoDispose<List<LibraryItem>>(
  (ref) => ref.watch(getLibraryUseCaseProvider)(const NoParams()),
);

class LibraryPage extends ConsumerWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(libraryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Thư viện')),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Không tải được thư viện: $e')),
        data: (list) => list.isEmpty
            ? const Center(child: Text('Thư viện trống'))
            : ListView.separated(
                itemCount: list.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final it = list[i];
                  return ListTile(
                    title: Text(it.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${it.level} · ${it.progressPct}%'),
                    onTap: () => context.push('/practice/${it.userVideoId}'),
                  );
                },
              ),
      ),
    );
  }
}
