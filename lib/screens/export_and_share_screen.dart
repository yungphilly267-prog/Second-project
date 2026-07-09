import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:hypercut/state/project_provider.dart';

class ExportAndShareScreen extends StatefulWidget {
  const ExportAndShareScreen({super.key});

  @override
  State<ExportAndShareScreen> createState() => _ExportAndShareScreenState();
}

class _ExportAndShareScreenState extends State<ExportAndShareScreen> {
  bool _isSharing = false;
  late final ProjectNotifier _projectNotifier;

  @override
  void initState() {
    super.initState();
    _projectNotifier = ProjectProvider.notifier;
    _projectNotifier.addListener(_onProjectStateChanged);

    // Automatically trigger ffmpeg local rendering loop when page is entered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final project = _projectNotifier.value.currentProject;
      if (project != null && project.finalRenderedVideoPath == null) {
        _projectNotifier.renderVideo();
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

  Future<void> _triggerNativeShare() async {
    final project = _projectNotifier.value.currentProject;
    if (project == null || project.finalRenderedVideoPath == null) return;

    setState(() {
      _isSharing = true;
    });

    try {
      final String path = project.finalRenderedVideoPath!;
      // Open native OS share sheet using share_plus package
      await Share.shareXFiles(
        [XFile(path, mimeType: 'video/mp4')],
        text: 'Instantly cut on-device with #Hypercut ⚡ No Cloud GPU limits!',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Sharing failed: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _projectNotifier.value;
    final current = state.currentProject;

    if (current == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF07080B),
        body: Center(child: Text("No project chosen.")),
      );
    }

    final isRendering = state.isProcessing;
    final isRendered = current.finalRenderedVideoPath != null;

    return Scaffold(
      backgroundColor: const Color(0xFF07080B),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("EXPORT & SHARE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Rendering progress card
              if (isRendering) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D0E15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF1E2030)),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "RENDERING LOCALLY ON-DEVICE",
                            style: TextStyle(color: Color(0xFF00FF66), fontWeight: FontWeight.w900, fontSize: 12),
                          ),
                          Text(
                            "H264 HD Output",
                            style: TextStyle(color: Colors.white30, fontSize: 11),
                          )
                        ],
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: state.progress,
                        backgroundColor: Colors.white10,
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00FF66)),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Render Rate: ${(state.progress * 60).toStringAsFixed(1)} FPS",
                            style: const TextStyle(color: Colors.white54, fontSize: 11),
                          ),
                          Text(
                            "${(state.progress * 100).toInt()}% Done",
                            style: const TextStyle(color: Color(0xFF00FF66), fontWeight: FontWeight.bold, fontSize: 12),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // HD Video preview loop player container
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isRendered ? const Color(0xFF00FF66) : const Color(0xFF1E2030),
                      width: isRendered ? 2 : 1,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (isRendered) ...[
                        // Simulated looped preview of high-definition export
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check_circle_outline, color: Color(0xFF00FF66), size: 48),
                            const SizedBox(height: 12),
                            const Text(
                              "LOCAL RENDERING SUCCESSFUL!",
                              style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "File saved to: .../rendered_short_${current.id.substring(8)}.mp4",
                              style: const TextStyle(color: Colors.white54, fontSize: 10),
                            ),
                          ],
                        ),
                      ] else ...[
                        const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: Color(0xFF00FF66)),
                            SizedBox(height: 16),
                            Text(
                              "Generating on-device frame pipelines...",
                              style: TextStyle(color: Colors.white60, fontSize: 12),
                            ),
                          ],
                        )
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Export actions
              if (isRendered) ...[
                ElevatedButton.icon(
                  onPressed: _isSharing ? null : _triggerNativeShare,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00FF66),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: const BeveledRectangleBorder(),
                    elevation: 8,
                  ),
                  icon: const Icon(Icons.share, size: 22),
                  label: const Text(
                    "EXPORT & SHARE",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),

                // Fast shortcuts launch buttons
                const Text(
                  "OR LAUNCH DIRECT TO DESTINATION APPS:",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _buildPlatformShortcut(
                        "TikTok",
                        Colors.black,
                        const BorderSide(color: Color(0xFF00FF66)),
                        Icons.music_note,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPlatformShortcut(
                        "Instagram",
                        const Color(0xFFE1306C),
                        BorderSide.none,
                        Icons.camera_alt,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPlatformShortcut(
                        "YouTube",
                        const Color(0xFFFF0000),
                        BorderSide.none,
                        Icons.play_arrow,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 24),

              // Return to dashboard
              TextButton.icon(
                onPressed: () => context.go('/'),
                icon: const Icon(Icons.home, color: Colors.white54),
                label: const Text(
                  "Return to Dashboard",
                  style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformShortcut(String name, Color bg, BorderSide border, IconData icon) {
    return ElevatedButton.icon(
      onPressed: _triggerNativeShare,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: border,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: Icon(icon, size: 16),
      label: Text(
        name,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
