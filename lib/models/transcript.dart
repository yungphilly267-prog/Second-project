/// Represents a word-level timestamp within a transcript.
class WordTimestamp {
  final String word;
  final Duration start;
  final Duration end;
  final double confidence;
  final bool isSilence; // Indicates if this word is in or represents a silent pause

  const WordTimestamp({
    required this.word,
    required this.start,
    required this.end,
    this.confidence = 1.0,
    this.isSilence = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'start_ms': start.inMilliseconds,
      'end_ms': end.inMilliseconds,
      'confidence': confidence,
      'isSilence': isSilence,
    };
  }

  factory WordTimestamp.fromJson(Map<String, dynamic> json) {
    return WordTimestamp(
      word: json['word'] as String,
      start: Duration(milliseconds: json['start_ms'] as int),
      end: Duration(milliseconds: json['end_ms'] as int),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 1.0,
      isSilence: json['isSilence'] as bool? ?? false,
    );
  }
}

/// Represents the full transcription results of a video.
class Transcript {
  final String rawText;
  final List<WordTimestamp> words;

  const Transcript({
    required this.rawText,
    required this.words,
  });

  Map<String, dynamic> toJson() {
    return {
      'rawText': rawText,
      'words': words.map((w) => w.toJson()).toList(),
    };
  }

  factory Transcript.fromJson(Map<String, dynamic> json) {
    return Transcript(
      rawText: json['rawText'] as String? ?? '',
      words: (json['words'] as List<dynamic>?)
              ?.map((w) => WordTimestamp.fromJson(w as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Factory helper to generate dummy transcript for simulation & development
  factory Transcript.generateDummy(String text) {
    final List<String> rawWords = text.split(RegExp(r'\s+'));
    final List<WordTimestamp> wordTimestamps = [];
    
    Duration current = Duration.zero;
    for (int i = 0; i < rawWords.length; i++) {
      final word = rawWords[i];
      final length = word.length;
      final Duration wordDuration = Duration(milliseconds: 200 + (length * 40));
      final Duration end = current + wordDuration;

      // Randomly inject silence segments before some words to demonstrate silence clipping
      if (i > 0 && i % 4 == 0) {
        final silenceEnd = current + const Duration(milliseconds: 1200);
        wordTimestamps.add(WordTimestamp(
          word: '[Silence]',
          start: current,
          end: silenceEnd,
          confidence: 0.9,
          isSilence: true,
        ));
        current = silenceEnd;
      }

      wordTimestamps.add(WordTimestamp(
        word: word,
        start: current,
        end: end,
        confidence: 0.95,
        isSilence: false,
      ));
      
      current = end + const Duration(milliseconds: 50);
    }

    return Transcript(
      rawText: text,
      words: wordTimestamps,
    );
  }
}
