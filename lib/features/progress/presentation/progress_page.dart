import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/usecase/usecase.dart';
import '../../../di/providers.dart';
import '../domain/entities/progress_summary.dart';

final progressProvider = FutureProvider.autoDispose<ProgressSummary>(
  (ref) => ref.watch(getProgressUseCaseProvider)(const NoParams()),
);

class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(progressProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Tiến độ')),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(progressProvider.future),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [Center(child: Text('Lỗi: $e'))]),
          data: (p) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(children: [
                _stat('Chuỗi', '${p.streak} ngày'),
                _stat('Câu đã luyện', '${p.sentences}'),
                _stat('Điểm TB', p.avgScore?.toString() ?? '—'),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                _stat('Thời gian', '${p.seconds ~/ 60} phút'),
                _stat('Video xong', '${p.videosDone}'),
                _stat('Từ đã lưu', '${p.vocabTotal}'),
              ]),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: 180,
                    child: p.trend.length < 2
                        ? const Center(child: Text('Luyện thêm vài ngày để thấy xu hướng điểm'))
                        : LineChart(LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: const FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                isCurved: true,
                                color: const Color(0xFF0EA5A4),
                                barWidth: 3,
                                dotData: const FlDotData(show: false),
                                spots: [
                                  for (var i = 0; i < p.trend.length; i++)
                                    FlSpot(i.toDouble(), p.trend[i].avgOverall.toDouble()),
                                ],
                              ),
                            ],
                          )),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                tileColor: Colors.white,
                title: const Text('Từ vựng'),
                subtitle: Text('${p.vocabTotal} từ · ${p.vocabDue} từ cần ôn'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/vocabulary'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value) => Expanded(
        child: Card(
          margin: const EdgeInsets.all(4),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      );
}
