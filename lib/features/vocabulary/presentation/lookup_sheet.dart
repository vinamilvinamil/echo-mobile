import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/usecase/usecase.dart';
import '../../../di/providers.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../domain/entities/vocabulary.dart';
import 'vocabulary_providers.dart';

/// Tra từ theo thiết kế "Lookup": từ, phiên âm, nghĩa, ví dụ, rồi chọn nhóm để lưu.
/// Chưa có nghĩa tự động: người dùng nhập nghĩa tiếng Việt.
Future<void> showLookupSheet(BuildContext context, WidgetRef ref, String word, String exampleEn) {
  final clean = word.trim().toLowerCase();
  if (clean.isEmpty) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => _LookupBody(word: clean, example: exampleEn),
  );
}

class _LookupBody extends ConsumerStatefulWidget {
  const _LookupBody({required this.word, required this.example});
  final String word;
  final String example;
  @override
  ConsumerState<_LookupBody> createState() => _LookupBodyState();
}

class _LookupBodyState extends ConsumerState<_LookupBody> {
  final _meaning = TextEditingController();
  String? _categoryId;
  bool _saved = false;
  bool _saving = false;

  @override
  void dispose() {
    _meaning.dispose();
    super.dispose();
  }

  Future<void> _save(List<VocabCategory> cats) async {
    final text = _meaning.text.trim();
    if (text.isEmpty) return;
    setState(() => _saving = true);
    var catId = _categoryId;
    if (catId == null) {
      catId = cats.isNotEmpty ? cats.first.id : (await ref.read(createCategoryUseCaseProvider)('Chung')).id;
    }
    await ref.read(createItemUseCaseProvider)(NewVocabItem(word: widget.word, meaningVi: text, categoryId: catId, exampleEn: widget.example));
    ref.invalidate(vocabItemsProvider);
    ref.invalidate(categoriesProvider);
    if (mounted) setState(() { _saved = true; _saving = false; });
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const <VocabCategory>[];
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 10, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 36, height: 5, decoration: BoxDecoration(color: const Color(0xFFC7C7CC), borderRadius: BorderRadius.circular(3)))),
        const SizedBox(height: 16),
        Text(widget.word, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        const Text('Nghĩa tiếng Việt', style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
        const SizedBox(height: 6),
        TextField(
          controller: _meaning,
          decoration: InputDecoration(
            hintText: 'Nhập nghĩa',
            filled: true,
            fillColor: const Color(0xFFF7F8FA),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFF7F8FA), borderRadius: BorderRadius.circular(12)),
          child: Text(widget.example, style: const TextStyle(fontSize: 15, color: EchoTokens.tertiary, height: 1.4)),
        ),
        const SizedBox(height: 14),
        const Text('Lưu vào nhóm', style: TextStyle(fontSize: 13, color: EchoTokens.muted)),
        const SizedBox(height: 8),
        Wrap(children: [
          for (final c in cats)
            EchoChip(label: c.name, selected: (_categoryId ?? cats.first.id) == c.id, onTap: () => setState(() => _categoryId = c.id)),
        ]),
        const SizedBox(height: 16),
        if (_saved)
          const Center(child: Text('✓ Đã lưu vào từ vựng', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: EchoTokens.success)))
        else
          PrimaryButton(label: _saving ? 'Đang lưu...' : 'Lưu vào từ vựng', enabled: !_saving, onPressed: () => _save(cats)),
        const SizedBox(height: 8),
        Center(child: TextLink(label: 'Đóng', onTap: () => Navigator.pop(context))),
      ]),
    );
  }
}
