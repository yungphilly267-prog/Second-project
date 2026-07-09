import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hypercut/models/project.dart';
import 'package:hypercut/models/transcript.dart';
import 'package:hypercut/services/whisper_service.dart';
import 'package:hypercut/services/video_service.dart';
import 'package:hypercut/services/stats_service.dart';

class ProjectState {
  final List<Project> projects;
  final Project? currentProject;
  final bool isProcessing;
  final String processingStatus;
  final double progress;

  const ProjectState({
    this.projects = const [],
    this.currentProject,
    this.isProcessing = false,
    this.processingStatus = '',
    this.progress = 0.0,
  });

  ProjectState copyWith({
    List<Project>? projects,
    Project? currentProject,
    bool? isProcessing,
    String? processingStatus,
    double? progress,
  }) {
    return ProjectState(
      projects: projects ?? this.projects,
      currentProject: currentProject ?? this.currentProject,
      isProcessing: isProcessing ?? this.isProcessing,
      processingStatus: processingStatus ?? this.processingStatus,
      progress: progress ?? this.progress,
    );
  }
}

class ProjectNotifier extends ValueNotifier<ProjectState> {
  ProjectNotifier() : super(const ProjectState());

  static const String _storageKey = "hypercut_projects_list";

  Future<void> loadProjectsFromStorage() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? rawList = prefs.getString(_storageKey);
      if (rawList != null) {
        final List<dynamic> decoded = jsonDecode(rawList);
        final List<Project> loaded = decoded.map((e) => Project.fromJson(e)).toList();
        value = value.copyWith(projects: loaded);
      }
    } catch (e) {
      debugPrint("Failed to load projects: $e");
    }
  }

  Future<void> _saveProjectsToStorage() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String encoded = jsonEncode(value.projects.map((p) => p.toJson()).toList());
      await prefs.setString(_storageKey, encoded);
    } catch (e) {
      debugPrint("Failed to save projects: $e");
    }
  }

  /// Import a new video file as a project
  Future<void> importVideo(String filePath, String fileName, Duration duration) async {
    final String uniqueId = "project_${DateTime.now().millisecondsSinceEpoch}";
    final Project newProject = Project(
      id: uniqueId,
      name: fileName,
      rawVideoPath: filePath,
      originalDuration: duration,
      createdAt: DateTime.now(),
    );

    value = value.copyWith(
      projects: [newProject, ...value.projects],
      currentProject: newProject,
    );
    await _saveProjectsToStorage();
  }

  /// Select an existing project
  void selectProject(Project project) {
    value = value.copyWith(currentProject: project);
  }

  /// Run on-device speech transcription
  Future<void> startTranscription() async {
    final current = value.currentProject;
    if (current == null) return;

    value = value.copyWith(
      isProcessing: true,
      processingStatus: "Downloading local Whisper speech-to-text models...",
      progress: 0.0,
    );

    try {
      // Simulate/trigger model download
      await WhisperService().checkAndDownloadModel(onProgress: (p) {
        value = value.copyWith(progress: p);
      });

      value = value.copyWith(
        processingStatus: "Running on-device audio transcription...",
        progress: 0.5,
      );

      final Transcript transcript = await WhisperService().transcribeVideo(
        current.rawVideoPath,
        onStatus: (status) {
          value = value.copyWith(processingStatus: status);
        },
      );

      final updatedProject = current.copyWith(
        transcript: transcript,
        whisperDownloaded: true,
      );

      _updateProjectInList(updatedProject);
    } catch (e) {
      value = value.copyWith(
        isProcessing: false,
        processingStatus: "Transcription failed: $e",
      );
    }
  }

  /// Auto-cut quiet pause sections out of raw video file locally
  Future<void> autoCutSilence() async {
    final current = value.currentProject;
    if (current == null || current.transcript == null) return;

    value = value.copyWith(
      isProcessing: true,
      processingStatus: "Detecting silent breaks...",
      progress: 0.1,
    );

    try {
      final kept = VideoService().detectSpokenSegments(
        current.transcript!.words,
        current.originalDuration,
      );

      // Calculate new length estimates
      int keptMs = 0;
      for (var seg in kept) {
        keptMs += ((seg['end_ms'] as int) - (seg['start_ms'] as int));
      }

      final updatedProject = current.copyWith(
        keptSegments: kept,
        trimmedDuration: Duration(milliseconds: keptMs),
      );

      _updateProjectInList(updatedProject);
      
      value = value.copyWith(
        isProcessing: false,
        processingStatus: "Silence trimmed successfully!",
        progress: 1.0,
      );
    } catch (e) {
      value = value.copyWith(
        isProcessing: false,
        processingStatus: "Silence trimming failed: $e",
      );
    }
  }

  /// Apply style templates and options
  void updateStyleOptions({
    required TemplateStyle style,
    required bool autoEmoji,
    required bool capitalize,
    required bool soundEffects,
    required double position,
  }) {
    final current = value.currentProject;
    if (current == null) return;

    final updated = current.copyWith(
      selectedStyle: style,
      autoEmojiCaptions: autoEmoji,
      capitalizeActiveWord: capitalize,
      soundEffectCues: soundEffects,
      captionPosition: position,
    );

    _updateProjectInList(updated);
  }

  /// Set customized trimmed segment list manually or from LLM highlights
  void applyCustomTrim(List<Map<String, dynamic>> segments, Duration newDuration) {
    final current = value.currentProject;
    if (current == null) return;

    final updated = current.copyWith(
      keptSegments: segments,
      trimmedDuration: newDuration,
    );
    _updateProjectInList(updated);
  }

  /// Render & burn subtitles locally
  Future<void> renderVideo() async {
    final current = value.currentProject;
    if (current == null) return;

    value = value.copyWith(
      isProcessing: true,
      processingStatus: "Spawning local FFmpeg rendering pipeline...",
      progress: 0.0,
    );

    try {
      final String outputPath = await VideoService().renderFinishedVideo(
        rawVideoPath: current.rawVideoPath,
        keptSegments: current.keptSegments.isNotEmpty 
            ? current.keptSegments 
            : [{'start_ms': 0, 'end_ms': current.originalDuration.inMilliseconds}],
        templateName: current.selectedStyle.displayName,
        autoEmojis: current.autoEmojiCaptions,
        captionPosition: current.captionPosition,
        onProgress: (p) {
          value = value.copyWith(progress: p);
        },
      );

      // Track processing stats to persistence
      final durationSec = (current.trimmedDuration ?? current.originalDuration).inSeconds;
      await StatsService().addProcessedStats(durationSec);

      final updatedProject = current.copyWith(
        finalRenderedVideoPath: outputPath,
      );

      _updateProjectInList(updatedProject);

      value = value.copyWith(
        isProcessing: false,
        processingStatus: "Render complete!",
        progress: 1.0,
      );
    } catch (e) {
      value = value.copyWith(
        isProcessing: false,
        processingStatus: "Render failed: $e",
      );
    }
  }

  void _updateProjectInList(Project updated) {
    final updatedList = value.projects.map((p) {
      return p.id == updated.id ? updated : p;
    }).toList();

    value = value.copyWith(
      projects: updatedList,
      currentProject: updated,
      isProcessing: false,
    );

    _saveProjectsToStorage();
  }

  /// Delete project from workspace
  Future<void> deleteProject(String projectId) async {
    final filtered = value.projects.where((p) => p.id != projectId).toList();
    Project? current = value.currentProject;
    if (current?.id == projectId) {
      current = null;
    }
    value = value.copyWith(projects: filtered, currentProject: current);
    _saveProjectsToStorage();
  }
}

// Emulate simple ChangeNotifierProvider since riverpod class import is empty/stub
class ProjectProvider {
  static final ProjectNotifier notifier = ProjectNotifier()..loadProjectsFromStorage();
}
