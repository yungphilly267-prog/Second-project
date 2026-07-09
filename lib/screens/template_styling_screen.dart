import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hypercut/models/project.dart';
import 'package:hypercut/state/project_provider.dart';

class TemplateStylingScreen extends StatefulWidget {
  const TemplateStylingScreen({super.key});

  @override
  State<TemplateStylingScreen> createState() => _TemplateStylingScreenState();
}

class _TemplateStylingScreenState extends State<TemplateStylingScreen> {
  late TemplateStyle _selectedStyle;
  late bool _autoEmojis;
  late bool _capitalize;
  late bool _soundCues;
  late double _captionPosition;
  late final ProjectNotifier _projectNotifier;

  @override
  void initState() {
    super.initState();
    _projectNotifier = ProjectProvider.notifier;
    _projectNotifier.addListener(_onProjectStateChanged);

    final project = _projectNotifier.value.currentProject;
    if (project != null) {
      _selectedStyle = project.selectedStyle;
      _autoEmojis = project.autoEmojiCaptions;
      _capitalize = project.capitalizeActiveWord;
      _soundCues = project.soundEffectCues;
      _captionPosition = project.captionPosition;
    } else {
      _selectedStyle = TemplateStyle.neonPop;
      _autoEmojis = true;
      _capitalize = true;
      _soundCues = false;
      _captionPosition = 0.5;
    }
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

  void _saveLocalOptions() {
    _projectNotifier.updateStyleOptions(
      style: _selectedStyle,
      autoEmoji: _autoEmojis,
      capitalize: _capitalize,
      soundEffects: _soundCues,
      position: _captionPosition,
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _projectNotifier.value.currentProject;

    if (current == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF07080B),
        body: Center(child: Text("No project selected.")),
      );
    }

    // Dynamic caption simulation layout variables
    final List<String> activeWords = _capitalize
        ? ["BYPASS", "EXPENSIVE", "CLOUD", "FEES!"]
        : ["bypass", "expensive", "cloud", "fees!"];
    
    final String emoji = _autoEmojis ? " 💸🚀" : "";

    return Scaffold(
      backgroundColor: const Color(0xFF07080B),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("CHOOSE KINETIC TEMPLATE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top half: Video Player looped on a 15-second cut segment with dynamic captions simulation
            Expanded(
              flex: 4,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF1E2030), width: 2),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Dynamic color template visual fallback background
                    AnimatedContainer(
                      duration: const Duration(seconds: 1),
                      color: _getStyleColor(_selectedStyle).withOpacity(0.08),
                    ),
                    
                    const Positioned(
                      top: 16,
                      child: Row(
                        children: [
                          Icon(Icons.loop, size: 14, color: Colors.white54),
                          SizedBox(width: 4),
                          Text("PLAYBACK LOOP SIMULATION", style: TextStyle(color: Colors.white54, fontSize: 10)),
                        ],
                      ),
                    ),

                    // Centered dynamic captioned preview according to vertical slider
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      alignment: Alignment(0.0, 1.0 - (_captionPosition * 2)), // map 0.0 -> 1.0 to 1.0 -> -1.0
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        color: _selectedStyle == TemplateStyle.minimalistBold ? Colors.black : Colors.transparent,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              activeWords.join(" ") + emoji,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: _getStyleColor(_selectedStyle),
                                letterSpacing: 1.0,
                                shadows: _selectedStyle == TemplateStyle.cyberGlitch
                                    ? [
                                        const Shadow(color: Colors.cyan, offset: Offset(-2, 1)),
                                        const Shadow(color: Colors.redAccent, offset: Offset(2, -1)),
                                      ]
                                    : _selectedStyle == TemplateStyle.neonPop
                                        ? [
                                            Shadow(color: const Color(0xFF00FF66).withOpacity(0.8), blurRadius: 12),
                                          ]
                                        : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Bottom half: Templates & Styling options
            Expanded(
              flex: 5,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF0D0E15),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        "KINETIC TEMPLATE PRESETS",
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white54),
                      ),
                      const SizedBox(height: 12),

                      // Carousel selector of style presets
                      SizedBox(
                        height: 90,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: TemplateStyle.values.length,
                          itemBuilder: (context, index) {
                            final style = TemplateStyle.values[index];
                            final isSelected = style == _selectedStyle;
                            
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedStyle = style;
                                });
                                _saveLocalOptions();
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: 140,
                                margin: const EdgeInsets.only(right: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFF07080B) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? _getStyleColor(style) : const Color(0xFF1E2030),
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      style.displayName,
                                      style: TextStyle(
                                        color: isSelected ? _getStyleColor(style) : Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      style.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 10, color: Colors.white54),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "CAPTION VERTICAL POSITION",
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white54),
                      ),
                      Slider(
                        value: _captionPosition,
                        min: 0.1,
                        max: 0.9,
                        activeColor: _getStyleColor(_selectedStyle),
                        inactiveColor: Colors.white10,
                        onChanged: (val) {
                          setState(() {
                            _captionPosition = val;
                          });
                          _saveLocalOptions();
                        },
                      ),

                      const SizedBox(height: 12),

                      // Grid of Styling Quick-toggles
                      const Text(
                        "KINETIC ENHANCEMENT CONTROLS",
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white54),
                      ),
                      const SizedBox(height: 12),

                      SwitchListTile(
                        value: _autoEmojis,
                        activeThumbColor: const Color(0xFF00FF66),
                        title: const Text("High-Contrast Emojis", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                        subtitle: const Text("Auto-insert emotional emojis based on active keywords", style: TextStyle(color: Colors.white54, fontSize: 11)),
                        onChanged: (val) {
                          setState(() {
                            _autoEmojis = val;
                          });
                          _saveLocalOptions();
                        },
                      ),

                      SwitchListTile(
                        value: _capitalize,
                        activeThumbColor: const Color(0xFF00FF66),
                        title: const Text("Capitalize Active Word", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                        subtitle: const Text("Makes active spoken words pop instantly to catch eyeballs", style: TextStyle(color: Colors.white54, fontSize: 11)),
                        onChanged: (val) {
                          setState(() {
                            _capitalize = val;
                          });
                          _saveLocalOptions();
                        },
                      ),

                      SwitchListTile(
                        value: _soundCues,
                        activeThumbColor: const Color(0xFF00FF66),
                        title: const Text("Sound Effect Cues", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                        subtitle: const Text("Injects light swoosh & click sound assets at card transits", style: TextStyle(color: Colors.white54, fontSize: 11)),
                        onChanged: (val) {
                          setState(() {
                            _soundCues = val;
                          });
                          _saveLocalOptions();
                        },
                      ),

                      const SizedBox(height: 24),

                      ElevatedButton(
                        onPressed: () {
                          _saveLocalOptions();
                          context.push('/export');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00FF66),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: const BeveledRectangleBorder(),
                        ),
                        child: const Text(
                          "PROCEED TO LOCAL RENDER",
                          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStyleColor(TemplateStyle style) {
    switch (style) {
      case TemplateStyle.neonPop:
        return const Color(0xFF00FF66);
      case TemplateStyle.minimalistBold:
        return Colors.white;
      case TemplateStyle.retroWave:
        return const Color(0xFFFF007F);
      case TemplateStyle.cyberGlitch:
        return const Color(0xFF8A2BE2);
    }
  }
}
