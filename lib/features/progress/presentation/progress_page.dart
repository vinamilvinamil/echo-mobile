import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/usecase/usecase.dart';
import '../../../di/providers.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../../library/presentation/library_page.dart';
import '../domain/entities/progress_summary.dart';

final progressProvider = FutureProvider.autoDispose<ProgressSummary>(
  (ref) => ref.watch(getProgressUseCaseProvider)(const NoParams()),
);

/// Tiến độ theo thiết kế "Progress2": chuỗi, số liệu, biểu đồ điểm, từ vựng, bài gần đây.
class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(progressProvider);
    final library = ref.watch(libraryProvider).valueOrNull ?? const [];
    return EchoScaffold(
      tabBar: 2,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: RefreshIndicator(
        onRefresh: () async => ref.refresh(progressProvider.future),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [Text('Lỗi: $e')]),
          data: (p) => ListView(padding: const EdgeInsets.only(bottom: 120), children: [
            const Text('Bạn đang tiến bộ', style: TextStyle(fontSize: 14, color: EchoTokens.muted)),
            const Text('Tiến độ', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
            const SizedBox(height: 18),
            EchoCard(padding: const EdgeInsets.all(20), child: Column(children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Chuỗi hiện tại', style: TextStyle(fontSize: 14, color: EchoTokens.muted)),
                  Text('${p.streak} ngày', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
                ])),
                const Text('Tuần này', style: TextStyle(fontSize: 14, color: EchoTokens.muted)),
              ]),
              const SizedBox(height: 14),
              EchoBar(value: (p.streak / 7).clamp(0, 1).toDouble(), height: 8),
            ])),
            const SizedBox(height: 12),
            Row(children: [
              _stat('Câu đã luyện', '${p.sentences}', 'câu'),
              const SizedBox(width: 12),
              _stat('Thời gian', '${p.seconds ~/ 60}', 'phút'),
            ]),
            const SizedBox(height: 12),
            EchoCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Điểm 30 ngày', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                Text(p.avgScore == null ? '' : 'TB ${p.avgScore}', style: const TextStyle(fontSize: 14, color: EchoTokens.muted)),
              ]),
              const SizedBox(height: 10),
              SizedBox(height: 120, child: p.trend.length < 2
                  ? const Center(child: Text('Luyện thêm vài ngày để thấy xu hướng điểm', textAlign: TextAlign.center,
                      style: TextStyle(color: EchoTokens.muted)))
                  : LineChart(LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          isCurved: true,
                          color: EchoTokens.ink,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          spots: [for (var i = 0; i < p.trend.length; i++) FlSpot(i.toDouble(), p.trend[i].avgOverall.toDouble())],
                        ),
                      ],
                    ))),
            ])),
            const SizedBox(height: 12),
            EchoCard(padding: const EdgeInsets.all(16), child: InkWell(
              onTap: () => context.go('/vocabulary'),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Từ vựng', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  Text('${p.vocabTotal} từ · ${p.vocabDue} từ cần ôn', style: const TextStyle(fontSize: 13, color: EchoTokens.muted)),
                ])),
                Text('${p.vocabTotal}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const Icon(Icons.chevron_right, color: EchoTokens.chevron),
              ]),
            )),
            const SizedBox(height: 18),
            const SectionLabel('Bài học gần đây'),
            EchoGroup(children: [
              for (final it in library.take(5))
                InkWell(
                  onTap: () => context.push('/practice/${it.userVideoId}'),
                  child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
                    Expanded(child: Text(it.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16))),
                    Text('${it.progressPct}%', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ])),
                ),
              if (library.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('Chưa có bài nào', style: TextStyle(color: EchoTokens.muted))),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _stat(String label, String value, String unit) => Expanded(
        child: EchoCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 12, color: EchoTokens.muted)),
          const SizedBox(height: 4),
          Text.rich(TextSpan(children: [
            TextSpan(text: value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            TextSpan(text: ' $unit', style: const TextStyle(fontSize: 13, color: EchoTokens.muted)),
          ])),
        ])),
      );
}
