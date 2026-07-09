import 'package:hypercut/models/transcript.dart';

enum TemplateStyle {
  neonPop,
  minimalistBold,
  retroWave,
  cyberGlitch;

  String get displayName {
    switch (this) {
      case TemplateStyle.neonPop:
        return 'Neon Pop';
      case TemplateStyle.minimalistBold:
        return 'Minimalist Bold';
      case TemplateStyle.retroWave:
        return 'Retro Wave';
      case TemplateStyle.cyberGlitch:
        return 'Cyber Glitch';
    }
  }

  String get description {
    switch (this) {
      case TemplateStyle.neonPop:
        return 'Electric green & violet glowing typography';
      case TemplateStyle.minimalistBold:
        return 'Clean, high-impact black & white block titles';
      case TemplateStyle.retroWave:
        return 'Sunset pink gradients with scan-line effects';
      case TemplateStyle.cyberGlitch:
        return 'Futuristic glitch effects with heavy italics';
    }
  }
}

class Project {
  final String id;
  final String name;
  final String rawVideoPath;
  final String? trimmedVideoPath;
  final String? finalRenderedVideoPath;
  final Duration originalDuration;
  final Duration? trimmedDuration;
  final DateTime createdAt;
  
  final Transcript? transcript;
  final bool whisperDownloaded;
  
  // Customization Options
  final TemplateStyle selectedStyle;
  final bool autoEmojiCaptions;
  final bool capitalizeActiveWord;
  final bool soundEffectCues;
  final double captionPosition; // 0.0 (bottom) to 1.0 (top)

  // Cut sections (start and end durations that are KEPT)
  final List<Map<String, dynamic>> keptSegments; // [{'start_ms': int, 'end_ms': int}]

  const Project({
    required this.id,
    required this.name,
    required this.rawVideoPath,
    this.trimmedVideoPath,
    this.finalRenderedVideoPath,
    required this.originalDuration,
    this.trimmedDuration,
    required this.createdAt,
    this.transcript,
    this.whisperDownloaded = false,
    this.selectedStyle = TemplateStyle.neonPop,
    this.autoEmojiCaptions = true,
    this.capitalizeActiveWord = true,
    this.soundEffectCues = false,
    this.captionPosition = 0.5,
    this.keptSegments = const [],
  });

  Project copyWith({
    String? id,
    String? name,
    String? rawVideoPath,
    String? trimmedVideoPath,
    String? finalRenderedVideoPath,
    Duration? originalDuration,
    Duration? trimmedDuration,
    DateTime? createdAt,
    Transcript? transcript,
    bool? whisperDownloaded,
    TemplateStyle? selectedStyle,
    bool? autoEmojiCaptions,
    bool? capitalizeActiveWord,
    bool? soundEffectCues,
    double? captionPosition,
    List<Map<String, dynamic>>? keptSegments,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      rawVideoPath: rawVideoPath ?? this.rawVideoPath,
      trimmedVideoPath: trimmedVideoPath ?? this.trimmedVideoPath,
      finalRenderedVideoPath: finalRenderedVideoPath ?? this.finalRenderedVideoPath,
      originalDuration: originalDuration ?? this.originalDuration,
      trimmedDuration: trimmedDuration ?? this.trimmedDuration,
      createdAt: createdAt ?? this.createdAt,
      transcript: transcript ?? this.transcript,
      whisperDownloaded: whisperDownloaded ?? this.whisperDownloaded,
      selectedStyle: selectedStyle ?? this.selectedStyle,
      autoEmojiCaptions: autoEmojiCaptions ?? this.autoEmojiCaptions,
      capitalizeActiveWord: capitalizeActiveWord ?? this.capitalizeActiveWord,
      soundEffectCues: soundEffectCues ?? this.soundEffectCues,
      captionPosition: captionPosition ?? this.captionPosition,
      keptSegments: keptSegments ?? this.keptSegments,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rawVideoPath': rawVideoPath,
      'trimmedVideoPath': trimmedVideoPath,
      'finalRenderedVideoPath': finalRenderedVideoPath,
      'originalDurationMs': originalDuration.inMilliseconds,
      'trimmedDurationMs': trimmedDuration?.inMilliseconds,
      'createdAt': createdAt.toIso8601String(),
      'transcript': transcript?.toJson(),
      'whisperDownloaded': whisperDownloaded,
      'selectedStyle': selectedStyle.name,
      'autoEmojiCaptions': autoEmojiCaptions,
      'capitalizeActiveWord': capitalizeActiveWord,
      'soundEffectCues': soundEffectCues,
      'captionPosition': captionPosition,
      'keptSegments': keptSegments,
    };
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String,
      name: json['name'] as String,
      rawVideoPath: json['rawVideoPath'] as String,
      trimmedVideoPath: json['trimmedVideoPath'] as String?,
      finalRenderedVideoPath: json['finalRenderedVideoPath'] as String?,
      originalDuration: Duration(milliseconds: json['originalDurationMs'] as int),
      trimmedDuration: json['trimmedDurationMs'] != null 
          ? Duration(milliseconds: json['trimmedDurationMs'] as int) 
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      transcript: json['transcript'] != null 
          ? Transcript.fromJson(json['transcript'] as Map<String, dynamic>) 
          : null,
      whisperDownloaded: json['whisperDownloaded'] as bool? ?? false,
      selectedStyle: TemplateStyle.values.firstWhere(
        (v) => v.name == json['selectedStyle'],
        orElse: () => TemplateStyle.neonPop,
      ),
      autoEmojiCaptions: json['autoEmojiCaptions'] as bool? ?? true,
      capitalizeActiveWord: json['capitalizeActiveWord'] as bool? ?? true,
      soundEffectCues: json['soundEffectCues'] as bool? ?? false,
      captionPosition: (json['captionPosition'] as num?)?.toDouble() ?? 0.5,
      keptSegments: (json['keptSegments'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          const [],
    );
  }
}
