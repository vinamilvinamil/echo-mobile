import 'package:flutter_test/flutter_test.dart';
import 'package:echo_mobile/features/vocabulary/data/models/vocabulary_model.dart';

void main() {
  group('VocabularyModel.dictionaryEntry', () {
    test('parses dictionary fields and meanings', () {
      final entry = VocabularyModel.dictionaryEntry({
        'word': 'hello',
        'phonetic': '/həˈləʊ/',
        'audio_url':
            'https://api.dictionaryapi.dev/media/pronunciations/en/hello-au.mp3',
        'meanings': [
          {
            'pos': 'noun',
            'definition': 'A greeting.',
            'example': null,
          },
          {
            'pos': 'interjection',
            'definition': 'A salutation.',
            'example': 'Hello, everyone.',
          },
        ],
        'source': {
          'name': 'dictionaryapi.dev',
          'license': 'CC BY-SA 3.0',
          'url': 'https://dictionaryapi.dev',
        },
      });

      expect(entry.word, 'hello');
      expect(entry.phonetic, '/həˈləʊ/');
      expect(
        entry.audioUrl,
        'https://api.dictionaryapi.dev/media/pronunciations/en/hello-au.mp3',
      );
      expect(entry.sourceName, 'dictionaryapi.dev');
      expect(entry.sourceLicense, 'CC BY-SA 3.0');
      expect(entry.sourceUrl, 'https://dictionaryapi.dev');
      expect(entry.meanings, hasLength(2));
      expect(entry.meanings.first.pos, 'noun');
      expect(entry.meanings.first.example, isNull);
      expect(entry.meanings.last.definition, 'A salutation.');
      expect(entry.meanings.last.example, 'Hello, everyone.');
    });

    test('handles optional dictionary fields and empty meanings', () {
      final entry = VocabularyModel.dictionaryEntry({
        'word': 'hello',
        'meanings': [
          {'pos': 'noun', 'definition': ''},
          {'pos': 'verb', 'definition': 'To greet.'},
        ],
      });

      expect(entry.phonetic, isNull);
      expect(entry.audioUrl, isNull);
      expect(entry.sourceName, isNull);
      expect(entry.meanings, hasLength(1));
      expect(entry.meanings.single.definition, 'To greet.');
    });
  });

  test('VocabularyModel.item parses optional audio URL', () {
    final item = VocabularyModel.item({
      'id': 'item-id',
      'word': 'hello',
      'meaning_vi': 'xin chào',
      'category_id': 'category-id',
      'audio_url': 'https://example.com/hello.mp3',
    });

    expect(item.audioUrl, 'https://example.com/hello.mp3');
  });
}
