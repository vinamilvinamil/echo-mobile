class WordResult {
  const WordResult(
      {required this.idx,
      required this.expected,
      required this.recognized,
      required this.status,
      required this.score});
  final int idx;
  final String expected;
  final String? recognized;
  final String status; // correct | wrong | missing
  final int score;
}

class Attempt {
  const Attempt({
    required this.id,
    required this.status,
    required this.sentenceText,
    this.overall,
    this.pronunciation,
    this.rhythm,
    this.intonation,
    this.confidence,
    this.durationMs,
    this.words = const [],
    this.isLocal = false,
    this.audioPath,
    this.youtubeVideoId,
    this.sentenceStartMs,
    this.sentenceEndMs,
  });
  final String id;
  final String status; // queued | recorded | scored | no_voice | failed
  final String sentenceText;
  final int? overall;
  final int? pronunciation;
  final int? rhythm;
  final int? intonation;
  final String? confidence;
  final List<WordResult> words;
  final bool isLocal;
  final String? audioPath;
  final String? youtubeVideoId;
  final int? sentenceStartMs;
  final int? sentenceEndMs;

  final int? durationMs;

  bool get isTerminal =>
      status == 'scored' || status == 'no_voice' || status == 'failed';

  Attempt copyWith({String? id}) => Attempt(
        id: id ?? this.id,
        status: status,
        sentenceText: sentenceText,
        overall: overall,
        pronunciation: pronunciation,
        rhythm: rhythm,
        intonation: intonation,
        confidence: confidence,
        durationMs: durationMs,
        words: words,
        isLocal: isLocal,
        audioPath: audioPath,
        youtubeVideoId: youtubeVideoId,
        sentenceStartMs: sentenceStartMs,
        sentenceEndMs: sentenceEndMs,
      );
}
