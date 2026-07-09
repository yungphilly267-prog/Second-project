import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hypercut/state/project_provider.dart';
import 'package:hypercut/services/ai_service.dart';
import 'package:hypercut/services/subscription_service.dart';

class TrimmerAndTranscriptionScreen extends StatefulWidget {
  const TrimmerAndTranscriptionScreen({super.key});

  @override
  State<TrimmerAndTranscriptionScreen> createState() => _TrimmerAndTranscriptionScreenState();
}

class _TrimmerAndTranscriptionScreenState extends State<TrimmerAndTranscriptionScreen> {
  bool _isExtractingHighlights = false;
  late final ProjectNotifier _projectNotifier;

  @override
  void initState() {
    super.initState();
    _projectNotifier = ProjectProvider.notifier;
    _projectNotifier.addListener(_onProjectStateChanged);
    
    // Auto initiate speech recognition if not done already
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final project = _projectNotifier.value.currentProject;
      if (project != null && project.transcript == null) {
        _projectNotifier.startTranscription();
      }
    });
  }

  @override
  void dispose() {
    _projectNotifier.removeListener(_onProjectStateChanged);
    super.dispose();
  }

  void _onProjectStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _extractAIHighlights() async {
    final state = _projectNotifier.value;
    final current = state.currentProject;
    if (current == null || current.transcript == null) return;

    // Pro checkout lock
    final isPro = SubscriptionService().isProUser;
    if (!isPro) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("🔒 Smart Highlight Extractor is a PRO feature. Subscribe to unlock!"),
          backgroundColor: Color(0xFF8A2BE2),
        ),
      );
      context.push('/paywall');
      return;
    }

    setState(() {
      _isExtractingHighlights = true;
    });

    try {
      final highlights = await AIService().extractHighlights(
        rawTranscript: current.transcript!.rawText,
        apiKey: "GEMINI_API_KEY_PLACEHOLDER",
      );

      if (highlights.isNotEmpty && mounted) {
        final firstHighlight = highlights.first;
        final int startMs = firstHighlight['start_ms'] as int;
        final int endMs = firstHighlight['end_ms'] as int;
        final String hook = firstHighlight['hook'] as String;

        // Apply cut to provider
        _projectNotifier.applyCustomTrim(
          [{'start_ms': startMs, 'end_ms': endMs}],
          Duration(milliseconds: endMs - startMs),
        );

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF0D0E15),
            shape: const BeveledRectangleBorder(
              side: BorderSide(color: Color(0xFF00FF66)),
            ),
            title: const Text(
              "⚡ AI HIGHLIGHT DETECTED",
              style: TextStyle(color: Color(0xFF00FF66), fontWeight: FontWeight.w900, fontSize: 18),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hook: \"$hook\"",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 12),
                Text(
                  "Explanation: ${firstHighlight['explanation']}",
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 12),
                Text(
                  "Timestamp range: ${(startMs / 1000).toStringAsFixed(1)}s - ${(endMs / 1000).toStringAsFixed(1)}s",
                  style: const TextStyle(color: Color(0xFF00FF66), fontWeight: FontWeight.bold),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("APPLY TRIM", style: TextStyle(color: Color(0xFF00FF66))),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to extract highlights: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExtractingHighlights = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _projectNotifier.value;
    final current = state.currentProject;

    if (current == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF07080B),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("No active project loaded.", style: TextStyle(color: Colors.white)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text("Return home"),
              ),
            ],
          ),
        ),
      );
    }

    final hasTranscript = current.transcript != null;
    final words = current.transcript?.words ?? [];
    
    // Calculated trimmed or original state
    final isTrimmed = current.keptSegments.isNotEmpty;
    final displayDuration = current.trimmedDuration ?? current.originalDuration;

    return Scaffold(
      backgroundColor: const Color(0xFF07080B),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          current.name,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () {
              _projectNotifier.deleteProject(current.id);
              context.go('/');
            },
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 9:16 Video preview container
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0E15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF1E2030)),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.movie_creation_outlined, size: 50, color: Colors.white24),
                    Positioned(
                      bottom: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        color: Colors.black.withOpacity(0.7),
                        child: Text(
                          "EST. DURATION: ${displayDuration.inMinutes}:${(displayDuration.inSeconds % 60).toString().padLeft(2, '0')}",
                          style: const TextStyle(color: Color(0xFF00FF66), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    if (isTrimmed)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          color: const Color(0xFF00FF66),
                          child: const Text(
                            "SILENCE CLIPPED",
                            style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // On-Device speech-to-text loader / progress bar
            if (state.isProcessing)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            state.processingStatus,
                            style: const TextStyle(color: Color(0xFF00FF66), fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          "${(state.progress * 100).toInt()}%",
                          style: const TextStyle(color: Color(0xFF00FF66), fontSize: 12, fontWeight: FontWeight.bold),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: state.progress,
                      backgroundColor: Colors.white10,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00FF66)),
                    ),
                  ],
                ),
              ),

            // Interactive kinetic transcription view
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0E15),
                  border: Border.all(color: const Color(0xFF1E2030)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: !hasTranscript
                    ? const Center(
                        child: Text(
                          "Local Whisper Speech Processing has not started.",
                          style: TextStyle(color: Colors.white54),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "ON-DEVICE INTELLIGENT TRANSCRIPT",
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white38),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Wrap(
                                spacing: 6.0,
                                runSpacing: 8.0,
                                children: words.map((w) {
                                  if (w.isSilence) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        "[Pause]",
                                        style: TextStyle(
                                          color: Colors.redAccent.withOpacity(0.6),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          decoration: TextDecoration.lineThrough,
                                        ),
                                      ),
                                    );
                                  }

                                  return Text(
                                    w.word,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            // Bottom action panel containing the magical 'Auto-Cut Silence' and 'Find Highlights' buttons
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isExtractingHighlights ? null : _extractAIHighlights,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF8A2BE2)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: const BeveledRectangleBorder(),
                      ),
                      icon: _isExtractingHighlights 
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF8A2BE2)),
                            )
                          : const Icon(Icons.offline_bolt_outlined, color: Color(0xFF8A2BE2)),
                      label: const Text(
                        "FIND HIGHLIGHTS",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: !hasTranscript || state.isProcessing 
                          ? null 
                          : () => _projectNotifier.autoCutSilence(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00FF66),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: const BeveledRectangleBorder(),
                      ),
                      icon: const Icon(Icons.content_cut),
                      label: const Text(
                        "AUTO-CUT SILENCE",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Proceed Button to template customization
            if (hasTranscript)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: ElevatedButton(
                  onPressed: () => context.push('/styling'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: const BeveledRectangleBorder(),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("PROCEED TO TEMPLATE STYLING", style: TextStyle(fontWeight: FontWeight.w900)),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
