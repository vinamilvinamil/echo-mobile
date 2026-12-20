import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/error/app_exception.dart';
import '../../../di/providers.dart';
import '../domain/entities/home_summary.dart';
import '../../../core/usecase/usecase.dart';

final homeProvider = FutureProvider.autoDispose<HomeSummary>(
  (ref) => ref.watch(getHomeUseCaseProvider)(const NoParams()),
);

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Hôm nay')),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(homeProvider.future),
        child: home.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            const SizedBox(height: 120),
            Center(child: Text(e is AppException ? e.message : 'Có lỗi xảy ra')),
            Center(child: TextButton(onPressed: () => ref.invalidate(homeProvider), child: const Text('Thử lại'))),
          ]),
          data: (h) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Mục tiêu: ${h.goalDone}/${h.goalTarget} câu', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: h.goalTarget == 0 ? 0 : h.goalDone / h.goalTarget),
              const SizedBox(height: 16),
              Text('Chuỗi ${h.streakCurrent} ngày'),
              const SizedBox(height: 24),
              Text('Tiếp tục học', style: Theme.of(context).textTheme.titleMedium),
              for (final c in h.continueItems)
                ListTile(
                  title: Text(c.title),
                  subtitle: Text('${c.progressPct}% hoàn thành'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/practice/${c.userVideoId}'),
                ),
              if (h.continueItems.isEmpty) const Text('Chưa có bài nào. Chạm nút + để thêm video.'),
            ],
          ),
        ),
      ),
    );
  }
}
