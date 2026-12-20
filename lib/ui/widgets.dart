import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'tokens.dart';

/// Khung màn hình: nền gradient, vùng an toàn, nội dung có thể thêm thanh tab nổi.
class EchoScaffold extends StatelessWidget {
  const EchoScaffold({super.key, required this.child, this.tabBar, this.padding = EdgeInsets.zero});
  final Widget child;
  final int? tabBar; // chỉ số tab đang chọn, null nếu không có thanh tab
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: EchoTokens.bg),
        child: SafeArea(
          bottom: tabBar == null,
          child: Stack(children: [
            Padding(padding: padding, child: child),
            if (tabBar != null) Positioned(left: 20, right: 20, bottom: 24, child: FloatingTabBar(active: tabBar!)),
          ]),
        ),
      ),
    );
  }
}

/// Thanh tab nổi (Hôm nay, Thư viện, +, Tiến độ, Hồ sơ) đúng như thiết kế.
class FloatingTabBar extends StatelessWidget {
  const FloatingTabBar({super.key, required this.active});
  final int active;

  @override
  Widget build(BuildContext context) {
    Widget item(int i, IconData icon, String label, String route) {
      final on = i == active;
      return InkWell(
        onTap: () => context.go(route),
        child: SizedBox(
          width: 52,
          height: 44,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 24, color: on ? EchoTokens.ink : EchoTokens.tabInactive),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: on ? EchoTokens.ink : EchoTokens.tabInactive)),
          ]),
        ),
      );
    }

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(34),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 28, offset: const Offset(0, 10))],
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        item(0, Icons.home_outlined, 'Hôm nay', '/home'),
        item(1, Icons.library_books_outlined, 'Thư viện', '/library'),
        InkWell(
          onTap: () => context.push('/add-link'),
          customBorder: const CircleBorder(),
          child: Transform.translate(
            offset: const Offset(0, -22),
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: EchoTokens.ink,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 18, offset: const Offset(0, 8))],
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 26),
            ),
          ),
        ),
        item(2, Icons.insights_outlined, 'Tiến độ', '/progress'),
        item(3, Icons.person_outline, 'Hồ sơ', '/profile'),
      ]),
    );
  }
}

/// Thanh đầu trang: nút quay lại/đóng tròn, tiêu đề ở giữa, phụ đề nhỏ, nút phải tùy chọn.
class NavHeader extends StatelessWidget {
  const NavHeader({super.key, this.title, this.sub, this.back, this.close = false, this.right});
  final String? title;
  final String? sub;
  final String? back; // route quay lại
  final bool close;
  final Widget? right;

  @override
  Widget build(BuildContext context) {
    Widget circle(IconData icon, VoidCallback onTap) => InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: EchoTokens.cardShadow),
            child: Icon(icon, size: 20, color: EchoTokens.ink),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(children: [
        back == null && !close
            ? const SizedBox(width: 40)
            : circle(close ? Icons.close : Icons.chevron_left, () => back != null ? context.go(back!) : Navigator.maybePop(context)),
        Expanded(
          child: Column(children: [
            if (sub != null) Text(sub!, style: const TextStyle(fontSize: 12, color: EchoTokens.muted)),
            if (title != null) Text(title!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
          ]),
        ),
        right ?? const SizedBox(width: 40),
      ]),
    );
  }
}

class EchoCard extends StatelessWidget {
  const EchoCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color = Colors.white});
  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24), boxShadow: EchoTokens.cardShadow),
        child: child,
      );
}

/// Nút chính của thiết kế: nền trắng, viền xám, chữ đen.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed, this.dark = false, this.enabled = true});
  final String label;
  final VoidCallback? onPressed;
  final bool dark;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final off = !enabled || onPressed == null;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: off ? EchoTokens.track : (dark ? Colors.black : Colors.white),
          borderRadius: BorderRadius.circular(16),
          border: dark || off ? null : Border.all(color: EchoTokens.line),
          boxShadow: off ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: off ? null : onPressed,
            child: Center(
              child: Text(label,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: off ? EchoTokens.tabInactive : (dark ? Colors.white : Colors.black))),
            ),
          ),
        ),
      ),
    );
  }
}

class TextLink extends StatelessWidget {
  const TextLink({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        child: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: Colors.black)),
      );
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});
  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: Row(children: [
          Expanded(child: Text(text.toUpperCase(), style: const TextStyle(fontSize: 13, color: EchoTokens.muted, letterSpacing: 0.3))),
          if (trailing != null) Text(trailing!, style: const TextStyle(fontSize: 14, color: EchoTokens.muted)),
        ]),
      );
}

/// Điều khiển kiểu iOS: nền xám, mục đang chọn là nền trắng có bóng.
class SegmentedBar extends StatelessWidget {
  const SegmentedBar({super.key, required this.labels, required this.selected, required this.onChanged});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(color: EchoTokens.segment, borderRadius: BorderRadius.circular(9)),
        child: Row(children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: Container(
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                    boxShadow: i == selected ? [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 2, offset: const Offset(0, 1))] : null,
                  ),
                  child: Text(labels[i], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
        ]),
      );
}

class EchoChip extends StatelessWidget {
  const EchoChip({super.key, required this.label, this.selected = false, this.onTap});
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? EchoTokens.ink : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: selected ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: selected ? Colors.white : EchoTokens.ink)),
          ),
        ),
      );
}

class EchoBar extends StatelessWidget {
  const EchoBar({super.key, required this.value, this.color = EchoTokens.bar, this.height = 4});
  final double value; // 0..1
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: LinearProgressIndicator(
          value: value.clamp(0, 1).toDouble(),
          minHeight: height,
          backgroundColor: EchoTokens.track,
          color: color,
        ),
      );
}

/// Vòng tiến độ có chữ ở giữa (Home, Score, Profile).
class EchoRing extends StatelessWidget {
  const EchoRing({super.key, required this.progress, this.size = 150, this.stroke = 16, this.child});
  final double progress;
  final double size;
  final double stroke;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(alignment: Alignment.center, children: [
          CustomPaint(size: Size.square(size), painter: _RingPainter(progress.clamp(0, 1).toDouble(), stroke)),
          if (child != null) child!,
        ]),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress, this.stroke);
  final double progress;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final track = Paint()..style = PaintingStyle.stroke..strokeWidth = stroke..color = EchoTokens.track;
    final fg = Paint()..style = PaintingStyle.stroke..strokeWidth = stroke..strokeCap = StrokeCap.round..color = EchoTokens.bar;
    canvas.drawArc(rect, 0, 6.2831853, false, track);
    canvas.drawArc(rect, -1.5707963, 6.2831853 * progress, false, fg);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress || old.stroke != stroke;
}

/// Ô thumbnail tối có biểu tượng play, dùng trong danh sách video.
class ThumbBox extends StatelessWidget {
  const ThumbBox({super.key, this.size = 56, this.radius = 16, this.url});
  final double size;
  final double radius;
  final String? url;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          width: size,
          height: size,
          color: EchoTokens.thumb,
          alignment: Alignment.center,
          child: url == null ? const Icon(Icons.play_arrow, color: Colors.white, size: 20) : Image.network(url!, fit: BoxFit.cover, width: size, height: size),
        ),
      );
}

/// Danh sách trong một thẻ trắng, có đường kẻ mảnh giữa các dòng.
class EchoGroup extends StatelessWidget {
  const EchoGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) items.add(const Divider(height: 1, thickness: 1, color: EchoTokens.sep));
      items.add(children[i]);
    }
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: EchoTokens.cardShadow),
      child: Column(children: items),
    );
  }
}

class ScoreChip extends StatelessWidget {
  const ScoreChip({super.key, required this.score});
  final int score;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: const Color(0xFFEEF0F3), borderRadius: BorderRadius.circular(12)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$score', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const Text('điểm', style: TextStyle(fontSize: 10, color: EchoTokens.muted)),
        ]),
      );
}
