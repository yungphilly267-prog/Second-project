import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hypercut/state/project_provider.dart';
import 'package:hypercut/services/subscription_service.dart';
import 'package:hypercut/services/stats_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isStatsLoading = true;
  late final ProjectNotifier _projectNotifier;

  @override
  void initState() {
    super.initState();
    _projectNotifier = ProjectProvider.notifier;
    _projectNotifier.addListener(_onProjectStateChanged);
    _refreshStats();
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

  Future<void> _refreshStats() async {
    await StatsService().loadStats();
    if (mounted) {
      setState(() {
        _isStatsLoading = false;
      });
    }
  }

  Future<void> _importVideoFile() async {
    try {
      final XFile? file = await _picker.pickVideo(source: ImageSource.gallery);
      if (file == null) return;

      // Simulate getting correct video durations (e.g. 5 minutes 12 seconds)
      final int fakeSeconds = 120 + Random().nextInt(300);
      final Duration duration = Duration(seconds: fakeSeconds);

      await _projectNotifier.importVideo(
        file.path,
        file.name,
        duration,
      );

      // Navigate instantly to trimmer details
      if (mounted) {
        context.push('/trimmer');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error importing video file: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _projectNotifier.value;
    final isPro = SubscriptionService().isProUser;

    return Scaffold(
      backgroundColor: const Color(0xFF07080B),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Glitchy Double-arrow Headings & Badge Actions
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Logo Concept
                  Row(
                    children: [
                      const Text(
                        "»»",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF00FF66),
                          letterSpacing: -2,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "HYPERCUT",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 1.5,
                          shadows: [
                            Shadow(
                              color: const Color(0xFF8A2BE2).withOpacity(0.8),
                              offset: const Offset(2, 2),
                              blurRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  // Subscription status badge linking to paywall
                  GestureDetector(
                    onTap: () => context.push('/paywall').then((_) => setState(() {})),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isPro ? const Color(0xFF00FF66) : const Color(0xFF8A2BE2),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: (isPro ? const Color(0xFF00FF66) : const Color(0xFF8A2BE2)).withOpacity(0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isPro ? Icons.workspace_premium : Icons.bolt,
                            color: isPro ? Colors.black : Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isPro ? "PRO CREATOR" : "GO PRO FREE",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isPro ? Colors.black : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Tagline
                    const Text(
                      "Go Viral. No cloud waiting. No limits.",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Stats panel emphasizing $0 cloud-fee savings
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D0E15),
                        border: Border.all(color: const Color(0xFF1E2030)),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "YOUR LOCAL SAVINGS STATS",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white54,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _isStatsLoading
                              ? const LinearProgressIndicator(color: Color(0xFF00FF66))
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildStatItem(
                                      "${(StatsService().totalSecondsProcessed / 60).toStringAsFixed(1)}m",
                                      "Processed Offline",
                                    ),
                                    _buildStatItem(
                                      "\$${StatsService().totalCloudCostsSaved.toStringAsFixed(2)}",
                                      "Cloud GPU Fees Saved",
                                      highlightColor: const Color(0xFF00FF66),
                                    ),
                                    _buildStatItem(
                                      "${StatsService().renderedVideosCount}",
                                      "Reels Rendered",
                                    ),
                                  ],
                                ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Large high-contrast 'Import Video' target button
                    GestureDetector(
                      onTap: _importVideoFile,
                      child: Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D0E15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF00FF66),
                            width: 2.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00FF66).withOpacity(0.15),
                              blurRadius: 15,
                              spreadRadius: 1,
                            )
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Pulsing core effect
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF00FF66).withOpacity(0.1),
                              ),
                              child: const Icon(
                                Icons.video_call_rounded,
                                size: 50,
                                color: Color(0xFF00FF66),
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              "IMPORT TALKING-HEAD VIDEO",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Slices silence & auto-captions instantly offline",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 36),

                    // Recent project list Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "RECENT PROJECTS",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                        if (state.projects.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              StatsService().resetStats();
                              _refreshStats();
                            },
                            child: const Text(
                              "Reset Stats",
                              style: TextStyle(color: Colors.white38, fontSize: 11),
                            ),
                          )
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Empty State or List of Recent projects
                    if (state.projects.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D0E15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF1E2030)),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.video_collection_outlined, color: Colors.white24, size: 40),
                            SizedBox(height: 12),
                            Text(
                              "No drafts yet. Import a talking-head video to start cutting offline!",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.projects.length,
                        itemBuilder: (context, index) {
                          final project = state.projects[index];
                          final minutes = project.originalDuration.inMinutes;
                          final seconds = project.originalDuration.inSeconds % 60;
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0D0E15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF1E2030)),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF8A2BE2).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.movie_filter, color: Color(0xFF8A2BE2)),
                              ),
                              title: Text(
                                project.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                "Duration: $minutes:${seconds.toString().padLeft(2, '0')} • ${project.createdAt.day}/${project.createdAt.month}",
                                style: const TextStyle(color: Colors.white54, fontSize: 12),
                              ),
                              trailing: const Icon(Icons.chevron_right, color: Colors.white54),
                              onTap: () {
                                _projectNotifier.selectProject(project);
                                context.push('/trimmer');
                              },
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String val, String desc, {Color highlightColor = Colors.white}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          val,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: highlightColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          desc,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.white38,
          ),
        ),
      ],
    );
  }
}
