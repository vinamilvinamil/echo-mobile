import '../entities/attempt.dart';

class LocalTranscriptScorer {
  const LocalTranscriptScorer();

  Attempt score({
    required String attemptId,
    required String expected,
    required String transcript,
    required int durationMs,
    String? audioPath,
    String? youtubeVideoId,
    int? sentenceStartMs,
    int? sentenceEndMs,
  }) {
    final expectedWords = _words(expected);
    final recognizedWords = _words(transcript);
    final costs = List.generate(
      expectedWords.length + 1,
      (_) => List<int>.filled(recognizedWords.length + 1, 0),
    );

    for (var i = 0; i <= expectedWords.length; i++) {
      costs[i][0] = i;
    }
    for (var j = 0; j <= recognizedWords.length; j++) {
      costs[0][j] = j;
    }

    for (var i = 1; i <= expectedWords.length; i++) {
      for (var j = 1; j <= recognizedWords.length; j++) {
        final substitutionCost =
            expectedWords[i - 1] == recognizedWords[j - 1] ? 0 : 1;
        costs[i][j] = [
          costs[i - 1][j - 1] + substitutionCost,
          costs[i - 1][j] + 1,
          costs[i][j - 1] + 1,
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    final aligned = <WordResult>[];
    var i = expectedWords.length;
    var j = recognizedWords.length;
    while (i > 0 || j > 0) {
      if (i > 0 && j > 0) {
        final substitutionCost =
            expectedWords[i - 1] == recognizedWords[j - 1] ? 0 : 1;
        if (costs[i][j] == costs[i - 1][j - 1] + substitutionCost) {
          final correct = substitutionCost == 0;
          aligned.add(WordResult(
            idx: i - 1,
            expected: expectedWords[i - 1],
            recognized: recognizedWords[j - 1],
            status: correct ? 'correct' : 'wrong',
            score: correct ? 100 : 0,
          ));
          i--;
          j--;
          continue;
        }
      }

      if (i > 0 && costs[i][j] == costs[i - 1][j] + 1) {
        aligned.add(WordResult(
          idx: i - 1,
          expected: expectedWords[i - 1],
          recognized: null,
          status: 'missing',
          score: 0,
        ));
        i--;
      } else {
        aligned.add(WordResult(
          idx: i,
          expected: 'Từ thừa',
          recognized: recognizedWords[j - 1],
          status: 'wrong',
          score: 0,
        ));
        j--;
      }
    }

    final longest = expectedWords.length > recognizedWords.length
        ? expectedWords.length
        : recognizedWords.length;
    final score = longest == 0
        ? 0
        : (((longest - costs[expectedWords.length][recognizedWords.length]) *
                    100) /
                longest)
            .round()
            .clamp(0, 100);

    return Attempt(
      id: attemptId,
      status: recognizedWords.isEmpty ? 'no_voice' : 'scored',
      sentenceText: expected,
      overall: score,
      confidence: 'medium',
      durationMs: durationMs,
      words: aligned.reversed.toList(growable: false),
      isLocal: true,
      audioPath: audioPath,
      youtubeVideoId: youtubeVideoId,
      sentenceStartMs: sentenceStartMs,
      sentenceEndMs: sentenceEndMs,
    );
  }

  List<String> _words(String text) => RegExp(r"[a-z0-9]+(?:['’][a-z0-9]+)?")
      .allMatches(text.toLowerCase().replaceAll('’', "'"))
      .map((match) => match.group(0)!)
      .toList(growable: false);
}
