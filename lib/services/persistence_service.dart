import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/segment.dart';

class PersistenceService {
  static const String _keySegments = 'timer_segments';
  static const String _keyRepeats = 'timer_repeats';
  static const String _keySound = 'timer_sound';

  Future<void> saveSettings({
    required List<TimerSegment> segments,
    required int repeats,
    required bool isSoundEnabled,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final segmentsJson = jsonEncode(segments.map((s) => s.toJson()).toList());
      await prefs.setString(_keySegments, segmentsJson);
      await prefs.setInt(_keyRepeats, repeats);
      await prefs.setBool(_keySound, isSoundEnabled);
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }

  Future<Map<String, dynamic>?> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (!prefs.containsKey(_keySegments)) {
        return null; // No saved data yet
      }

      final segmentsJson = prefs.getString(_keySegments);
      final repeats = prefs.getInt(_keyRepeats);
      final isSoundEnabled = prefs.getBool(_keySound);

      if (segmentsJson == null) return null;

      final List<dynamic> decodedList = jsonDecode(segmentsJson);
      final List<TimerSegment> segments = decodedList
          .map((item) => TimerSegment.fromJson(item as Map<String, dynamic>))
          .toList();

      return {
        'segments': segments,
        'repeats': repeats ?? 6,
        'isSoundEnabled': isSoundEnabled ?? true,
      };
    } catch (e) {
      debugPrint('Error loading settings: $e');
      return null;
    }
  }
}
