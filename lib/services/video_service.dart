import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class VideoService {
  static final VideoService _instance = VideoService._internal();
  factory VideoService() => _instance;
  VideoService._internal();

  /// Simulates cropping raw landscape (or custom portrait) video to portrait 9:16 aspect ratio,
  /// cutting out quiet sections (silence blocks), and baking dynamic template text style captions.
  /// Uses ffmpeg_kit_flutter_new in real implementations.
  Future<String> renderFinishedVideo({
    required String rawVideoPath,
    required List<Map<String, dynamic>> keptSegments,
    required String templateName,
    required bool autoEmojis,
    required double captionPosition,
    required Function(double) onProgress,
  }) async {
    // Simulate ffmpeg kit workflow
    final tempDir = await getTemporaryDirectory();
    final String outputPath = "${tempDir.path}/rendered_short_${DateTime.now().millisecondsSinceEpoch}.mp4";

    onProgress(0.0);
    debugPrint("FFmpeg: Initializing local high-performance rendering pipeline...");
    await Future.delayed(const Duration(milliseconds: 300));
    onProgress(0.15);

    debugPrint("FFmpeg: Parsing ${keptSegments.length} keep segments to trim silence blocks...");
    await Future.delayed(const Duration(milliseconds: 400));
    onProgress(0.4);

    debugPrint("FFmpeg: Scaling & Center cropping to 9:16 aspect ratio...");
    await Future.delayed(const Duration(milliseconds: 400));
    onProgress(0.6);

    debugPrint("FFmpeg: Applying template style: $templateName (autoEmojis=$autoEmojis, position=$captionPosition)...");
    await Future.delayed(const Duration(milliseconds: 500));
    onProgress(0.85);

    debugPrint("FFmpeg: Encoding final H264 high-definition video stream...");
    await Future.delayed(const Duration(milliseconds: 400));
    
    // Create dummy video file to represent rendering output
    final File dummyFile = File(outputPath);
    await dummyFile.writeAsString("Faked high-definition MP4 content");
    
    onProgress(1.0);
    return outputPath;
  }

  /// Automatically trim silent pause blocks
  /// Returns a list of segments that contain spoken word (and thus are KEPT)
  List<Map<String, dynamic>> detectSpokenSegments(List<dynamic> words, Duration totalDuration) {
    List<Map<String, dynamic>> kept = [];
    int startMs = 0;

    for (int i = 0; i < words.length; i++) {
      final word = words[i];
      final isSilence = word.isSilence == true;
      final wordStart = word.start.inMilliseconds;
      final wordEnd = word.end.inMilliseconds;

      if (isSilence) {
        // If we accumulated speech before this, keep it
        if (wordStart > startMs + 100) {
          kept.add({'start_ms': startMs, 'end_ms': wordStart});
        }
        startMs = wordEnd;
      }
    }

    // Keep the final part
    if (totalDuration.inMilliseconds > startMs + 100) {
      kept.add({'start_ms': startMs, 'end_ms': totalDuration.inMilliseconds});
    }

    // Fallback if empty
    if (kept.isEmpty) {
      kept.add({'start_ms': 0, 'end_ms': totalDuration.inMilliseconds});
    }

    return kept;
  }
}
