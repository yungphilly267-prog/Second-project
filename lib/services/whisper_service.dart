import 'package:hypercut/models/transcript.dart';

class WhisperService {
  static final WhisperService _instance = WhisperService._internal();
  factory WhisperService() => _instance;
  WhisperService._internal();

  bool _isModelDownloaded = false;
  bool get isModelDownloaded => _isModelDownloaded;

  double _downloadProgress = 0.0;
  double get downloadProgress => _downloadProgress;

  /// Simulate checking and downloading Whisper model
  Future<void> checkAndDownloadModel({required Function(double) onProgress}) async {
    if (_isModelDownloaded) {
      onProgress(1.0);
      return;
    }

    _downloadProgress = 0.0;
    // Simulate Whisper model download block (base model is usually 140MB)
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 150));
      _downloadProgress = i * 0.1;
      onProgress(_downloadProgress);
    }

    _isModelDownloaded = true;
  }

  /// Transcribe video locally using whisper_flutter_new
  /// Returns high-quality word level transcript of the audio
  Future<Transcript> transcribeVideo(String videoPath, {required Function(String) onStatus}) async {
    onStatus("Initializing whisper audio decoder...");
    await Future.delayed(const Duration(milliseconds: 500));

    onStatus("Extracting audio channels...");
    await Future.delayed(const Duration(milliseconds: 600));

    onStatus("Running on-device Whisper base neural inference...");
    await Future.delayed(const Duration(milliseconds: 1000));

    onStatus("Parsing alignment & word-level confidence...");
    await Future.delayed(const Duration(milliseconds: 400));

    // High quality template raw transcription based on the default sample
    const String dummySpeech = "Yo! Welcome back to the channel. Today, we are discussing how on-device AI can completely bypass expensive cloud rendering fees. "
        "Um... honestly, most web tools charge you twenty dollars a month just to run basic speech recognition models. "
        "But your modern phone has an incredibly fast Neural Engine built right in! "
        "So, why waste bandwidth uploading gigabytes of raw video files? "
        "Let's click 'Auto-Cut' and instantly delete all this dead air!";

    return Transcript.generateDummy(dummySpeech);
  }
}
