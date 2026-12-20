import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';

/// Lỗi ghi âm theo thiết kế "RecordingIssues": quyền micro, không nghe thấy, mất mạng.
class RecordingIssuesPage extends StatefulWidget {
  const RecordingIssuesPage({super.key, required this.uvId, required this.idx, required this.total});
  final String uvId;
  final int idx;
  final int total;
  @override
  State<RecordingIssuesPage> createState() => _RecordingIssuesPageState();
}

class _RecordingIssuesPageState extends State<RecordingIssuesPage> {
  int _issue = 0;

  Widget _card(IconData icon, Color tint, String title, String body, List<Widget> buttons) => EchoCard(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: tint, shape: BoxShape.circle), child: Icon(icon, color: EchoTokens.ink)),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(fontSize: 15, height: 1.4, color: EchoTokens.tertiary)),
          const SizedBox(height: 16),
          ...buttons,
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final back = '/practice/${widget.uvId}?idx=${widget.idx}';
    return EchoScaffold(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: ListView(children: [
        NavHeader(close: true, back: back, title: 'Lỗi ghi âm'),
        SegmentedBar(labels: const ['Quyền micro', 'Không nghe thấy', 'Mất mạng'], selected: _issue, onChanged: (i) => setState(() => _issue = i)),
        const SizedBox(height: 16),
        if (_issue == 0)
          _card(Icons.mic_off_outlined, const Color(0xFFFBE3DC), 'Ứng dụng chưa có quyền micro',
              'Cho phép Echo dùng micro để nghe giọng bạn. Âm thanh chỉ dùng để chấm điểm.', [
            PrimaryButton(label: 'Mở Cài đặt', onPressed: () {}),
            const SizedBox(height: 8),
            TextLink(label: 'Để sau', onTap: () => context.go(back)),
          ]),
        if (_issue == 1)
          _card(Icons.warning_amber_rounded, const Color(0xFFFFF3D6), 'Mình không nghe thấy gì',
              'Kiểm tra micro có bị che không, rồi thử nói to và rõ hơn một chút.', [
            PrimaryButton(label: 'Ghi lại', onPressed: () => context.go(back)),
            const SizedBox(height: 8),
            TextLink(label: 'Nghe câu gốc', onTap: () => context.go(back)),
          ]),
        if (_issue == 2)
          _card(Icons.wifi_off_outlined, const Color(0xFFE8F1FF), 'Mất kết nối mạng',
              'Bản ghi sẽ được gửi khi có mạng trở lại. Điểm chỉ hiện sau khi chấm xong.', [
            PrimaryButton(label: 'Đã hiểu', onPressed: () => context.go(back)),
          ]),
      ]),
    );
  }
}
