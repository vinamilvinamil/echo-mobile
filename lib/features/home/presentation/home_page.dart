import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/usecase/usecase.dart';
import '../../../di/providers.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../domain/entities/home_summary.dart';

final homeProvider = FutureProvider.autoDispose<HomeSummary>(
  (ref) => ref.watch(getHomeUseCaseProvider)(const NoParams()),
);

const _weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

/// Hôm nay: mục tiêu, dải tuần, thẻ tiếp tục học, thông báo giữ chuỗi.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(homeProvider);
    final now = DateTime.now();
    final date = 'Thứ ${_weekdays[now.weekday - 1] == 'CN' ? 'Chủ nhật' : _weekdays[now.weekday - 1]}, ${now.day} tháng ${now.month}';
    return EchoScaffold(
      tabBar: 0,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: RefreshIndicator(
        onRefresh: () async => ref.refresh(homeProvider.future),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            const SizedBox(height: 120),
            Center(child: Text(e is AppException ? e.message : 'Có lỗi xảy ra')),
            Center(child: TextButton(onPressed: () => ref.invalidate(homeProvider), child: const Text('Thử lại'))),
          ]),
          data: (h) {
            final target = h.goalTarget == 0 ? 1 : h.goalTarget;
            final remaining = (h.goalTarget - h.goalDone).clamp(0, 9999);
            // Dải tuần: 7 ngày kết thúc hôm nay, ngày hôm nay là ô đen.
            final labels = List.generate(7, (i) => _weekdays[(now.weekday - 7 + i + 7) % 7]);
            return ListView(padding: const EdgeInsets.only(bottom: 120), children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.end, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(date, style: const TextStyle(fontSize: 14, color: EchoTokens.muted)),
                  const Text('Hôm nay', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
                ]),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), boxShadow: EchoTokens.cardShadow),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.local_fire_department, size: 16, color: EchoTokens.flame),
                    const SizedBox(width: 4),
                    Text('${h.streakCurrent}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ]),
              const SizedBox(height: 18),
              Row(children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Column(children: [
                      Text(labels[i], style: const TextStyle(fontSize: 12, color: EchoTokens.muted)),
                      const SizedBox(height: 6),
                      Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i == 6 ? EchoTokens.ink : Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: EchoTokens.cardShadow,
                        ),
                        child: Text('${now.subtract(Duration(days: 6 - i)).day}',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: i == 6 ? Colors.white : EchoTokens.ink)),
                      ),
                      const SizedBox(height: 4),
                      Container(width: 5, height: 5, decoration: BoxDecoration(
                          color: i < h.weekDone.length && h.weekDone[i] ? EchoTokens.ink : Colors.transparent, shape: BoxShape.circle)),
                    ]),
                  ),
              ]),
              const SizedBox(height: 18),
              EchoCard(
                padding: const EdgeInsets.all(20),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Mục tiêu hôm nay', style: TextStyle(fontSize: 14, color: EchoTokens.muted)),
                    const SizedBox(height: 6),
                    Text(remaining == 0 ? 'Bạn đã đạt mục tiêu hôm nay' : 'Còn $remaining câu nữa để hoàn thành',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.3)),
                  ])),
                  const SizedBox(width: 12),
                  EchoRing(
                    progress: h.goalDone / target,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('${h.goalDone}', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700)),
                      Text('/ ${h.goalTarget} câu', style: const TextStyle(fontSize: 13, color: EchoTokens.muted)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              Row(children: [
                _stat('Mục tiêu', '${h.goalDone}/${h.goalTarget}', h.goalDone / target),
                const SizedBox(width: 12),
                _stat('Chuỗi', '${h.streakCurrent} ngày', (h.streakCurrent / 7).clamp(0, 1).toDouble()),
                const SizedBox(width: 12),
                _stat('Đã tiếp tục', '${h.continueItems.length} bài', (h.continueItems.length / 3).clamp(0, 1).toDouble()),
              ]),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Tiếp tục', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  InkWell(onTap: () => context.go('/library'), child: const Text('Xem tất cả', style: TextStyle(fontSize: 14, color: EchoTokens.muted))),
                ]),
              ),
              const SizedBox(height: 10),
              if (h.continueItems.isEmpty)
                const EchoCard(child: Text('Chưa có bài nào. Chạm nút + để thêm video YouTube.', style: TextStyle(color: EchoTokens.muted)))
              else
                EchoGroup(children: [
                  for (final c in h.continueItems)
                    InkWell(
                      onTap: () => context.push('/practice/${c.userVideoId}'),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          ThumbBox(url: c.thumbnailUrl),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 3),
                            Text('${c.progressPct}% hoàn thành', style: const TextStyle(fontSize: 13, color: EchoTokens.muted)),
                            const SizedBox(height: 8),
                            SizedBox(width: 120, child: EchoBar(value: c.progressPct / 100)),
                          ])),
                        ]),
                      ),
                    ),
                ]),
              const SizedBox(height: 16),
              if (h.streakCurrent > 0)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 30, offset: Offset(0, 12))]),
                  child: Row(children: [
                    Container(width: 40, height: 40, decoration: const BoxDecoration(color: Color(0xFFFFF1E6), shape: BoxShape.circle),
                        child: const Icon(Icons.local_fire_department, color: EchoTokens.flame)),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Luyện thêm 1 câu để giữ chuỗi ${h.streakCurrent} ngày',
                        style: const TextStyle(fontSize: 14, height: 1.3))),
                    if (h.continueItems.isNotEmpty)
                      SizedBox(
                        width: 88,
                        child: PrimaryButton(
                          label: 'Luyện',
                          onPressed: () => context.push('/practice/${h.continueItems.first.userVideoId}'),
                        ),
                      ),
                  ]),
                ),
            ]);
          },
        ),
      ),
    );
  }

  Widget _stat(String label, String value, double bar) => Expanded(
        child: EchoCard(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 12, color: EchoTokens.muted)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            EchoBar(value: bar),
          ]),
        ),
      );
}
