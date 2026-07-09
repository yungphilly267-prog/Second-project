import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatsService {
  static final StatsService _instance = StatsService._internal();
  factory StatsService() => _instance;
  StatsService._internal();

  int _totalSecondsProcessed = 0;
  double _totalCloudCostsSaved = 0.0;
  int _renderedVideosCount = 0;

  int get totalSecondsProcessed => _totalSecondsProcessed;
  double get totalCloudCostsSaved => _totalCloudCostsSaved;
  int get renderedVideosCount => _renderedVideosCount;

  static const String _keySeconds = "stats_seconds_processed";
  static const String _keySavings = "stats_cloud_costs_saved";
  static const String _keyCount = "stats_rendered_count";

  /// Load stats from SharedPreferences
  Future<void> loadStats() async {
    try {
      // Must await SharedPreferences.getInstance as required by invariants
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      
      _totalSecondsProcessed = prefs.getInt(_keySeconds) ?? 0;
      _totalCloudCostsSaved = prefs.getDouble(_keySavings) ?? 0.0;
      _renderedVideosCount = prefs.getInt(_keyCount) ?? 0;
    } catch (e) {
      debugPrint("StatsService error: $e");
    }
  }

  /// Add processed footage stats (e.g. 60 seconds processed locally saves roughly $0.15 in server GPU fees)
  Future<void> addProcessedStats(int seconds) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      _totalSecondsProcessed += seconds;
      // Assume local whisper + local ffmpeg rendering saves approx $0.15 per 30 seconds of high-powered GPU compute
      _totalCloudCostsSaved += (seconds / 30.0) * 0.15;
      _renderedVideosCount += 1;

      await prefs.setInt(_keySeconds, _totalSecondsProcessed);
      await prefs.setDouble(_keySavings, _totalCloudCostsSaved);
      await prefs.setInt(_keyCount, _renderedVideosCount);
    } catch (e) {
      debugPrint("StatsService save error: $e");
    }
  }

  /// Reset statistics
  Future<void> resetStats() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      _totalSecondsProcessed = 0;
      _totalCloudCostsSaved = 0.0;
      _renderedVideosCount = 0;

      await prefs.remove(_keySeconds);
      await prefs.remove(_keySavings);
      await prefs.remove(_keyCount);
    } catch (e) {
      debugPrint("StatsService reset error: $e");
    }
  }
}
