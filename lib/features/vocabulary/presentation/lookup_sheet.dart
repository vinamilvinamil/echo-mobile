import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../di/providers.dart';
import '../../../ui/tokens.dart';
import '../../../ui/widgets.dart';
import '../domain/entities/vocabulary.dart';
import 'vocabulary_providers.dart';

Future<void> showLookupSheet(
  BuildContext context,
  WidgetRef ref,
  String word,
  String exampleEn,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) =>
        _LookupBody(word: word.trim().toLowerCase(), example: exampleEn),
  );
}

class _CreateCategoryDialog extends StatefulWidget {
  const _CreateCategoryDialog();

  @override
  State<_CreateCategoryDialog> createState() => _CreateCategoryDialogState();
}

class _CreateCategoryDialogState extends State<_CreateCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _nameController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Tạo nhóm từ'),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _nameController,
            autofocus: true,
            maxLength: 100,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Tên nhóm',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return 'Hãy nhập tên nhóm';
              if (text.length > 100) return 'Tên nhóm tối đa 100 ký tự';
              return null;
            },
            onFieldSubmitted: (_) => _submit(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: _submit,
            child: const Text('Tạo nhóm'),
          ),
        ],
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
  final _formKey = GlobalKey<FormState>();
  final _word = TextEditingController();
  final _ipa = TextEditingController();
  final _audioUrl = TextEditingController();
  final _meaningVi = TextEditingController();
  final _example = TextEditingController();
  final _acceptedAnswers = TextEditingController();
  final _audioPlayer = AudioPlayer();
  final List<VocabCategory> _createdCategories = [];
  String? _categoryId;
  String? _pos;
  DictionaryEntry? _entry;
  int _meaningIndex = 0;
  String? _error;
  bool _lookingUp = false;
  bool _saving = false;
  bool _creatingCategory = false;
  bool _playingAudio = false;
  bool _saved = false;

  DictionaryMeaning? get _selectedMeaning {
    final meanings = _entry?.meanings ?? const <DictionaryMeaning>[];
    if (meanings.isEmpty || _meaningIndex >= meanings.length) return null;
    return meanings[_meaningIndex];
  }

  @override
  void initState() {
    super.initState();
    _word.text = widget.word;
    _example.text = widget.example;
    if (widget.word.isNotEmpty) {
      Future.microtask(_lookup);
    }
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingAudio = false);
    });
  }

  @override
  void dispose() {
    _word.dispose();
    _ipa.dispose();
    _audioUrl.dispose();
    _meaningVi.dispose();
    _example.dispose();
    _acceptedAnswers.dispose();
    unawaited(_audioPlayer.dispose());
    super.dispose();
  }

  String? _normalizePos(String pos) {
    switch (pos.toLowerCase()) {
      case 'noun':
        return 'noun';
      case 'verb':
        return 'verb';
      case 'adj':
      case 'adjective':
        return 'adj';
      case 'adv':
      case 'adverb':
        return 'adv';
      case 'phrase':
        return 'phrase';
      default:
        return 'other';
    }
  }

  Future<void> _lookup() async {
    final word = _word.text.trim();
    if (word.isEmpty) {
      setState(() => _error = 'Nhập từ tiếng Anh để tra cứu.');
      return;
    }
    FocusScope.of(context).unfocus();
    final previousWord = _entry?.word;
    setState(() {
      _lookingUp = true;
      _error = null;
      _entry = null;
      if (previousWord != null &&
          previousWord.toLowerCase() != word.toLowerCase()) {
        _ipa.clear();
        _audioUrl.clear();
        _pos = null;
        _example.text = widget.example;
      }
    });
    try {
      final entry = await ref.read(lookupDictionaryUseCaseProvider)(word);
      if (!mounted) return;
      setState(() {
        _entry = entry;
        _meaningIndex = 0;
        _word.text = entry.word;
        _ipa.text = entry.phonetic ?? '';
        _audioUrl.text = entry.audioUrl ?? '';
        final meaning = _selectedMeaning;
        _pos = meaning == null ? null : _normalizePos(meaning.pos);
        final example = meaning?.example;
        if (example != null && example.isNotEmpty) _example.text = example;
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Không tra được từ: $e');
    } finally {
      if (mounted) setState(() => _lookingUp = false);
    }
  }

  void _selectMeaning(int? index) {
    if (index == null) return;
    setState(() {
      _meaningIndex = index;
      final meaning = _selectedMeaning;
      _pos = meaning == null ? null : _normalizePos(meaning.pos);
      _example.text = meaning?.example ?? widget.example;
    });
  }

  Future<void> _playAudio() async {
    final url = _audioUrl.text.trim();
    if (url.isEmpty) return;
    try {
      setState(() => _playingAudio = true);
      await _audioPlayer.play(UrlSource(url));
    } catch (e) {
      // if (mounted) {
      //   setState(() {
      //     _playingAudio = false;
      //     _error = 'Không phát được audio: $e';
      //   });
      // }
    }
  }

  Future<void> _createCategory() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _CreateCategoryDialog(),
    );
    if (name == null || !mounted) return;

    setState(() {
      _creatingCategory = true;
      _error = null;
    });
    try {
      final category = await ref.read(createCategoryUseCaseProvider)(name);
      if (!mounted) return;
      setState(() {
        _categoryId = category.id;
        _createdCategories.removeWhere((item) => item.id == category.id);
        _createdCategories.add(category);
      });
      ref.invalidate(categoriesProvider);
    } catch (e) {
      if (mounted) setState(() => _error = 'Không tạo được nhóm từ: $e');
    } finally {
      if (mounted) setState(() => _creatingCategory = false);
    }
  }

  Future<void> _save(AsyncValue<List<VocabCategory>> categories) async {
    if (!_formKey.currentState!.validate()) return;
    final loadedCategories = categories.valueOrNull ?? const <VocabCategory>[];
    final cats = [
      ...loadedCategories,
      ..._createdCategories.where(
        (created) => !loadedCategories.any((loaded) => loaded.id == created.id),
      ),
    ];
    if (categories.hasError && cats.isEmpty) {
      setState(() => _error = 'Không tải được nhóm từ: ${categories.error}');
      return;
    }
    if (categories.isLoading && cats.isEmpty) {
      setState(() => _error = 'Đang tải danh sách nhóm từ, vui lòng thử lại.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      var categoryId = _categoryId;
      if (categoryId == null ||
          !cats.any((category) => category.id == categoryId)) {
        categoryId = cats.isNotEmpty
            ? cats.first.id
            : (await ref.read(createCategoryUseCaseProvider)('Chung')).id;
      }
      await ref.read(createItemUseCaseProvider)(NewVocabItem(
        word: _word.text.trim(),
        meaningVi: _meaningVi.text.trim(),
        categoryId: categoryId,
        ipa: _ipa.text.trim().isEmpty ? null : _ipa.text.trim(),
        pos: _pos,
        exampleEn: _example.text.trim().isEmpty ? null : _example.text.trim(),
        audioUrl: _audioUrl.text.trim().isEmpty ? null : _audioUrl.text.trim(),
        acceptedAnswers: _acceptedAnswers.text
            .split(',')
            .map((answer) => answer.trim())
            .where((answer) => answer.isNotEmpty)
            .toSet()
            .toList(),
      ));
      ref.invalidate(vocabItemsProvider);
      ref.invalidate(categoriesProvider);
      if (mounted) setState(() => _saved = true);
    } catch (e) {
      if (mounted) setState(() => _error = 'Không lưu được từ vựng: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF7F8FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final loadedCategories = categories.valueOrNull ?? const <VocabCategory>[];
    final cats = [
      ...loadedCategories,
      ..._createdCategories.where(
        (created) => !loadedCategories.any((loaded) => loaded.id == created.id),
      ),
    ];
    final selectedMeaning = _selectedMeaning;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            10,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC7C7CC),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Thêm từ vựng',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _word,
                        textInputAction: TextInputAction.search,
                        onFieldSubmitted: (_) => _lookup(),
                        decoration: _decoration('Từ tiếng Anh'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Hãy nhập từ tiếng Anh'
                                : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Tra từ',
                      onPressed: _lookingUp ? null : _lookup,
                      icon: _lookingUp
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.search),
                    ),
                  ],
                ),
                if (_entry != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if ((_entry!.phonetic ?? '').isNotEmpty)
                        Expanded(
                          child: Text(
                            'Phiên âm ${_entry!.phonetic}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: EchoTokens.muted,
                            ),
                          ),
                        ),
                      if ((_entry!.audioUrl ?? '').isNotEmpty)
                        IconButton(
                          tooltip: _playingAudio ? 'Đang phát' : 'Nghe phát âm',
                          onPressed: _playingAudio ? null : _playAudio,
                          icon: Icon(
                            _playingAudio
                                ? Icons.volume_up
                                : Icons.volume_up_outlined,
                          ),
                        ),
                    ],
                  ),
                  if (_entry!.meanings.isNotEmpty) ...[
                    DropdownButtonFormField<int>(
                      key: ValueKey(_meaningIndex),
                      initialValue: _meaningIndex,
                      isExpanded: true,
                      decoration: _decoration('Chọn nghĩa tra được'),
                      items: [
                        for (var i = 0; i < _entry!.meanings.length; i++)
                          DropdownMenuItem(
                            value: i,
                            child: SizedBox(
                              width: MediaQuery.sizeOf(context).width - 120,
                              child: Text(
                                '${_entry!.meanings[i].pos}: ${_entry!.meanings[i].definition}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                      onChanged: _selectMeaning,
                    ),
                    if ((selectedMeaning?.example ?? '').isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Ví dụ tra được: ${selectedMeaning!.example}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: EchoTokens.tertiary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _meaningVi,
                  maxLength: 255,
                  decoration: _decoration('Nhập nghĩa tiếng Việt'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Hãy nhập nghĩa tiếng Việt'
                      : null,
                ),
                DropdownButtonFormField<String>(
                  key: ValueKey(_pos),
                  initialValue: _pos,
                  decoration: _decoration('Từ loại (không bắt buộc)'),
                  items: const [
                    DropdownMenuItem(value: 'noun', child: Text('Danh từ')),
                    DropdownMenuItem(value: 'verb', child: Text('Động từ')),
                    DropdownMenuItem(value: 'adj', child: Text('Tính từ')),
                    DropdownMenuItem(value: 'adv', child: Text('Trạng từ')),
                    DropdownMenuItem(value: 'phrase', child: Text('Cụm từ')),
                    DropdownMenuItem(value: 'other', child: Text('Khác')),
                  ],
                  onChanged: (value) => setState(() => _pos = value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ipa,
                  maxLength: 100,
                  decoration: _decoration('Phiên âm IPA (không bắt buộc)'),
                ),
                TextFormField(
                  controller: _example,
                  maxLength: 1000,
                  maxLines: 2,
                  decoration: _decoration('Ví dụ tiếng Anh (không bắt buộc)'),
                ),
                TextFormField(
                  controller: _acceptedAnswers,
                  decoration:
                      _decoration('Đáp án chấp nhận, cách nhau bằng dấu phẩy'),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Lưu vào nhóm',
                  style: TextStyle(fontSize: 13, color: EchoTokens.muted),
                ),
                const SizedBox(height: 8),
                if (categories.hasError)
                  Text(
                    'Không tải được nhóm từ: ${categories.error}',
                    style: const TextStyle(color: EchoTokens.danger),
                  )
                else if (categories.isLoading && cats.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (cats.isEmpty)
                  const Text(
                    'Chưa có nhóm. Từ mới sẽ được lưu vào nhóm Chung.',
                    style: TextStyle(color: EchoTokens.muted),
                  ),
                Wrap(
                  children: [
                    for (final category in cats)
                      EchoChip(
                        label: category.name,
                        selected: (_categoryId ?? cats.first.id) == category.id,
                        onTap: () => setState(() => _categoryId = category.id),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: _creatingCategory ? null : _createCategory,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F8FA),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: EchoTokens.line),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_creatingCategory)
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.add_rounded,
                                  size: 18,
                                  color: EchoTokens.ink,
                                ),
                              const SizedBox(width: 6),
                              Text(
                                _creatingCategory ? 'Đang tạo...' : 'Thêm nhóm',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: EchoTokens.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: const TextStyle(color: EchoTokens.danger),
                  ),
                ],
                const SizedBox(height: 16),
                if (_saved)
                  const Center(
                    child: Text(
                      '✓ Đã lưu vào từ vựng',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: EchoTokens.success,
                      ),
                    ),
                  )
                else
                  PrimaryButton(
                    label: _saving ? 'Đang lưu...' : 'Lưu vào từ vựng',
                    enabled: !_saving &&
                        !_creatingCategory &&
                        (!categories.isLoading || cats.isNotEmpty),
                    onPressed: () => _save(categories),
                  ),
                const SizedBox(height: 8),
                Center(
                  child: TextLink(
                    label: 'Đóng',
                    onTap: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
