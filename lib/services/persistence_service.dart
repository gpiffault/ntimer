import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/segment.dart';
import '../models/reminder.dart';
import '../models/timer_preset.dart';

class PersistenceService {
  static const String _keySegments = 'timer_segments';
  static const String _keyRepeats = 'timer_repeats';
  static const String _keySound = 'timer_sound';
  static const String _keyReminders = 'reminders_list';
  static const String _keyPresets = 'timer_presets';
  static const String _keyActivePresetId = 'active_preset_id';
  static const String _keyIsDirty = 'timer_is_dirty';

  Future<void> saveSettings({
    required List<TimerSegment> segments,
    required int repeats,
    required bool isSoundEnabled,
    String? activePresetId,
    bool? isDirty,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final segmentsJson = jsonEncode(segments.map((s) => s.toJson()).toList());
      await prefs.setString(_keySegments, segmentsJson);
      await prefs.setInt(_keyRepeats, repeats);
      await prefs.setBool(_keySound, isSoundEnabled);

      if (activePresetId != null) {
        await prefs.setString(_keyActivePresetId, activePresetId);
      } else {
        await prefs.remove(_keyActivePresetId);
      }

      if (isDirty != null) {
        await prefs.setBool(_keyIsDirty, isDirty);
      } else {
        await prefs.remove(_keyIsDirty);
      }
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
      final activePresetId = prefs.getString(_keyActivePresetId);
      final isDirty = prefs.getBool(_keyIsDirty);

      if (segmentsJson == null) return null;

      final List<dynamic> decodedList = jsonDecode(segmentsJson);
      final List<TimerSegment> segments = decodedList
          .map((item) => TimerSegment.fromJson(item as Map<String, dynamic>))
          .toList();

      return {
        'segments': segments,
        'repeats': repeats ?? 6,
        'isSoundEnabled': isSoundEnabled ?? true,
        'activePresetId': activePresetId,
        'isDirty': isDirty ?? false,
      };
    } catch (e) {
      debugPrint('Error loading settings: $e');
      return null;
    }
  }

  Future<void> saveReminders(List<Reminder> reminders) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final remindersJson = jsonEncode(reminders.map((r) => r.toJson()).toList());
      await prefs.setString(_keyReminders, remindersJson);
    } catch (e) {
      debugPrint('Error saving reminders: $e');
    }
  }

  Future<List<Reminder>> loadReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!prefs.containsKey(_keyReminders)) {
        return [];
      }
      final remindersJson = prefs.getString(_keyReminders);
      if (remindersJson == null) return [];

      final List<dynamic> decodedList = jsonDecode(remindersJson);
      return decodedList
          .map((item) => Reminder.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error loading reminders: $e');
      return [];
    }
  }

  Future<void> savePresets(List<TimerPreset> presets) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final presetsJson = jsonEncode(presets.map((p) => p.toJson()).toList());
      await prefs.setString(_keyPresets, presetsJson);
    } catch (e) {
      debugPrint('Error saving presets: $e');
    }
  }

  Future<List<TimerPreset>> loadPresets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!prefs.containsKey(_keyPresets)) {
        return [];
      }
      final presetsJson = prefs.getString(_keyPresets);
      if (presetsJson == null) return [];

      final List<dynamic> decodedList = jsonDecode(presetsJson);
      return decodedList
          .map((item) => TimerPreset.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error loading presets: $e');
      return [];
    }
  }
}

