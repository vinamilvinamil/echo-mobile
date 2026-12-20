import 'package:echo_mobile/features/attempt/domain/usecases/local_transcript_scorer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const scorer = LocalTranscriptScorer();

  test('scores an exact transcript at 100 and aligns every word', () {
    final attempt = scorer.score(
      attemptId: 'local-1',
      expected: 'We practice English every day.',
      transcript: 'we practice English every day',
      durationMs: 1200,
    );

    expect(attempt.overall, 100);
    expect(attempt.isLocal, isTrue);
    expect(attempt.words.map((word) => word.status), everyElement('correct'));
  });

  test('marks substituted, omitted, and extra words', () {
    final attempt = scorer.score(
      attemptId: 'local-2',
      expected: 'we practice English every day',
      transcript: 'we practise English day',
      durationMs: 1500,
    );

    expect(attempt.overall, 60);
    expect(attempt.words.map((word) => word.status), contains('wrong'));
    expect(attempt.words.map((word) => word.status), contains('missing'));

    final withExtraWord = scorer.score(
      attemptId: 'local-2-extra',
      expected: 'we practice English every day',
      transcript: 'we practice English every day now',
      durationMs: 1600,
    );
    expect(withExtraWord.words.where((word) => word.expected == 'Từ thừa'),
        hasLength(1));
  });

  test('returns a no_voice attempt for an empty transcript', () {
    final attempt = scorer.score(
      attemptId: 'local-3',
      expected: 'say something',
      transcript: '',
      durationMs: 800,
    );

    expect(attempt.status, 'no_voice');
    expect(attempt.overall, 0);
    expect(attempt.words.map((word) => word.status), everyElement('missing'));
  });
}
