import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ntimer/models/reminder.dart';
import 'package:ntimer/models/segment.dart';
import 'package:ntimer/models/timer_preset.dart';
import 'package:ntimer/services/persistence_service.dart';

void main() {
  group('Model serialization', () {
    test('TimerSegment toJson/fromJson round-trip and copyWith', () {
      final segment = TimerSegment(
        id: 'seg_1',
        name: 'Sprint',
        duration: const Duration(seconds: 45),
        color: const Color(0xFFFF5252),
      );

      final decoded = TimerSegment.fromJson(segment.toJson());
      expect(decoded.id, segment.id);
      expect(decoded.name, segment.name);
      expect(decoded.duration, segment.duration);
      expect(decoded.color.toARGB32(), segment.color.toARGB32());

      final updated = segment.copyWith(name: 'Walk', duration: const Duration(seconds: 15));
      expect(updated.id, segment.id);
      expect(updated.name, 'Walk');
      expect(updated.duration, const Duration(seconds: 15));
      expect(updated.color.toARGB32(), segment.color.toARGB32());
    });

    test('TimerPreset toJson/fromJson round-trip and copyWith', () {
      final createdAt = DateTime(2026, 7, 15, 8, 30);
      final preset = TimerPreset(
        id: 'preset_1',
        name: 'Morning HIIT',
        segments: [
          TimerSegment(
            id: 's1',
            name: 'Work',
            duration: const Duration(seconds: 30),
            color: const Color(0xFFFF5252),
          ),
          TimerSegment(
            id: 's2',
            name: 'Rest',
            duration: const Duration(seconds: 15),
            color: const Color(0xFF69F0AE),
          ),
        ],
        repeats: 6,
        createdAt: createdAt,
      );

      final decoded = TimerPreset.fromJson(preset.toJson());
      expect(decoded.id, preset.id);
      expect(decoded.name, preset.name);
      expect(decoded.repeats, preset.repeats);
      expect(decoded.createdAt, createdAt);
      expect(decoded.segments.length, 2);
      expect(decoded.segments[1].name, 'Rest');

      final renamed = preset.copyWith(name: 'Tabata', repeats: 8);
      expect(renamed.name, 'Tabata');
      expect(renamed.repeats, 8);
      expect(renamed.segments.length, 2);
    });

    test('Reminder toJson/fromJson round-trip, clearEndDate, and enum fallbacks', () {
      final start = DateTime(2026, 7, 1);
      final end = DateTime(2026, 12, 31);
      final reminder = Reminder(
        id: 'rem_1',
        label: 'Workout',
        hour: 7,
        minute: 15,
        isEnabled: false,
        startDate: start,
        endDate: end,
        repeatInterval: 2,
        repeatUnit: RepeatUnit.month,
        daysOfWeek: {5, 1, 3},
        monthlyMode: MonthlyMode.lastWeekday,
      );

      final json = reminder.toJson();
      expect(json['days_of_week'], [1, 3, 5]); // sorted

      final decoded = Reminder.fromJson(json);
      expect(decoded.id, 'rem_1');
      expect(decoded.label, 'Workout');
      expect(decoded.hour, 7);
      expect(decoded.minute, 15);
      expect(decoded.isEnabled, false);
      expect(decoded.startDate, start);
      expect(decoded.endDate, end);
      expect(decoded.repeatInterval, 2);
      expect(decoded.repeatUnit, RepeatUnit.month);
      expect(decoded.daysOfWeek, {1, 3, 5});
      expect(decoded.monthlyMode, MonthlyMode.lastWeekday);

      final cleared = reminder.copyWith(clearEndDate: true);
      expect(cleared.endDate, isNull);

      final withUnknownEnums = Reminder.fromJson({
        'id': 'rem_2',
        'label': 'Fallback',
        'hour': 9,
        'minute': 0,
        'start_date': start.toIso8601String(),
        'repeat_unit': 'decade',
        'monthly_mode': 'unknownMode',
      });
      expect(withUnknownEnums.isEnabled, true);
      expect(withUnknownEnums.repeatInterval, 1);
      expect(withUnknownEnums.repeatUnit, RepeatUnit.week);
      expect(withUnknownEnums.monthlyMode, MonthlyMode.dayOfMonth);
      expect(withUnknownEnums.daysOfWeek, isEmpty);
    });
  });

  group('PersistenceService', () {
    late PersistenceService service;

    setUp(() {
      service = PersistenceService();
      SharedPreferences.setMockInitialValues({});
    });

    test('settings save and load round-trip with and without active preset metadata', () async {
      final segments = [
        TimerSegment(
          id: 's1',
          name: 'Work',
          duration: const Duration(seconds: 40),
          color: const Color(0xFF40C4FF),
        ),
      ];

      expect(await service.loadSettings(), isNull);

      await service.saveSettings(
        segments: segments,
        repeats: 5,
        isSoundEnabled: false,
        activePresetId: 'p1',
        isDirty: true,
      );

      final loaded = await service.loadSettings();
      expect(loaded, isNotNull);
      expect((loaded!['segments'] as List<TimerSegment>).single.name, 'Work');
      expect(loaded['repeats'], 5);
      expect(loaded['isSoundEnabled'], false);
      expect(loaded['activePresetId'], 'p1');
      expect(loaded['isDirty'], true);

      await service.saveSettings(
        segments: segments,
        repeats: 3,
        isSoundEnabled: true,
      );

      final loadedCleared = await service.loadSettings();
      expect(loadedCleared, isNotNull);
      expect(loadedCleared!['repeats'], 3);
      expect(loadedCleared['isSoundEnabled'], true);
      expect(loadedCleared['activePresetId'], isNull);
      expect(loadedCleared['isDirty'], false);
    });

    test('presets and reminders save and load round-trip', () async {
      final presets = [
        TimerPreset(
          id: 'p1',
          name: 'Quick',
          segments: [
            TimerSegment(
              id: 's1',
              name: 'Go',
              duration: const Duration(seconds: 20),
              color: const Color(0xFFFF5252),
            ),
          ],
          repeats: 4,
          createdAt: DateTime(2026, 7, 1),
        ),
      ];
      final reminders = [
        Reminder(
          id: 'r1',
          label: 'Hydrate',
          hour: 10,
          minute: 30,
          startDate: DateTime(2026, 7, 1),
          daysOfWeek: {1, 4},
        ),
      ];

      await service.savePresets(presets);
      await service.saveReminders(reminders);

      final loadedPresets = await service.loadPresets();
      final loadedReminders = await service.loadReminders();
      expect(loadedPresets.single.name, 'Quick');
      expect(loadedReminders.single.label, 'Hydrate');
      expect(loadedReminders.single.daysOfWeek, {1, 4});
    });

    test('recovers cleanly from malformed JSON in SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({
        'timer_segments': '{not valid json',
        'timer_presets': '[{"bad": true}]',
        'reminders_list': 'corrupt-data',
      });

      expect(await service.loadSettings(), isNull);
      expect(await service.loadPresets(), isEmpty);
      expect(await service.loadReminders(), isEmpty);
    });
  });
}
