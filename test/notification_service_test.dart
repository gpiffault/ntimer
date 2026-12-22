import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntimer/models/reminder.dart';
import 'package:ntimer/services/notification_service.dart';

void main() {
  group('NotificationService.resolveLocalizations', () {
    test('supports English locale', () {
      final l10n = NotificationService.resolveLocalizations(const Locale('en'));
      expect(l10n.notificationReminderTitle, 'Reminder');
    });

    test('supports French locale', () {
      final l10n = NotificationService.resolveLocalizations(const Locale('fr'));
      expect(l10n.notificationReminderTitle, 'Rappel');
    });

    test('falls back to English for unsupported locales', () {
      final de = NotificationService.resolveLocalizations(const Locale('de', 'DE'));
      final ja = NotificationService.resolveLocalizations(const Locale('ja'));
      expect(de.notificationReminderTitle, 'Reminder');
      expect(ja.notificationReminderTitle, 'Reminder');
    });
  });

  group('NotificationService.notificationIdFor', () {
    test('is deterministic and produces distinct positive 32-bit IDs per index', () {
      final idsFirst = List.generate(
        20,
        (i) => NotificationService.notificationIdFor('reminder_abc_123', i),
      );
      final idsSecond = List.generate(
        20,
        (i) => NotificationService.notificationIdFor('reminder_abc_123', i),
      );

      expect(idsFirst, equals(idsSecond));
      expect(idsFirst.toSet().length, 20);
      for (final id in idsFirst) {
        expect(id, greaterThanOrEqualTo(0));
        expect(id, lessThanOrEqualTo(0x7fffffff));
      }
    });
  });

  group('NotificationService.computeNextOccurrences', () {
    test('returns empty list for non-positive interval or count', () {
      final reminder = Reminder(
        id: 'r0',
        label: 'Invalid',
        hour: 9,
        minute: 0,
        startDate: DateTime(2026, 1, 1),
        repeatInterval: 0,
        repeatUnit: RepeatUnit.day,
      );

      expect(
        NotificationService.computeNextOccurrences(
          reminder,
          5,
          now: DateTime(2026, 1, 1, 8, 0),
        ),
        isEmpty,
      );
      expect(
        NotificationService.computeNextOccurrences(
          reminder.copyWith(repeatInterval: 1),
          0,
          now: DateTime(2026, 1, 1, 8, 0),
        ),
        isEmpty,
      );
    });

    test('daily recurrence respects interval and includes occurrences on endDate', () {
      final reminder = Reminder(
        id: 'r_day',
        label: 'Stretch',
        hour: 18,
        minute: 30,
        startDate: DateTime(2026, 5, 1),
        endDate: DateTime(2026, 5, 7), // midnight date from date picker
        repeatInterval: 3,
        repeatUnit: RepeatUnit.day,
      );

      final occurrences = NotificationService.computeNextOccurrences(
        reminder,
        10,
        now: DateTime(2026, 5, 1, 8, 0),
      );

      expect(occurrences, [
        DateTime(2026, 5, 1, 18, 30),
        DateTime(2026, 5, 4, 18, 30),
        DateTime(2026, 5, 7, 18, 30),
      ]);
    });

    test('weekly recurrence excludes candidate == now and includes endDate', () {
      // 2026-06-01 is a Monday.
      final reminder = Reminder(
        id: 'r_week',
        label: 'Run',
        hour: 7,
        minute: 0,
        startDate: DateTime(2026, 6, 1),
        endDate: DateTime(2026, 6, 17), // Wednesday
        repeatInterval: 2,
        repeatUnit: RepeatUnit.week,
        daysOfWeek: {DateTime.monday, DateTime.wednesday},
      );

      final occurrences = NotificationService.computeNextOccurrences(
        reminder,
        10,
        now: DateTime(2026, 6, 1, 7, 0), // Exact match must be excluded
      );

      expect(occurrences, [
        DateTime(2026, 6, 3, 7, 0),
        DateTime(2026, 6, 15, 7, 0),
        DateTime(2026, 6, 17, 7, 0),
      ]);
    });

    test('monthly dayOfMonth clamps Jan 31 to end of Feb and respects endDate', () {
      final reminder = Reminder(
        id: 'r_month_day',
        label: 'Check-in',
        hour: 10,
        minute: 0,
        startDate: DateTime(2026, 1, 31),
        endDate: DateTime(2026, 4, 30),
        repeatInterval: 1,
        repeatUnit: RepeatUnit.month,
        monthlyMode: MonthlyMode.dayOfMonth,
      );

      final occurrences = NotificationService.computeNextOccurrences(
        reminder,
        10,
        now: DateTime(2026, 1, 1, 9, 0),
      );

      expect(occurrences, [
        DateTime(2026, 1, 31, 10, 0),
        DateTime(2026, 2, 28, 10, 0),
        DateTime(2026, 3, 31, 10, 0),
        DateTime(2026, 4, 30, 10, 0),
      ]);
    });

    test('monthly nthWeekday falls back from 5th weekday to 4th when month lacks 5th', () {
      // 2026-01-29 is the 5th Thursday of January 2026.
      final reminder = Reminder(
        id: 'r_month_nth',
        label: 'Review',
        hour: 12,
        minute: 0,
        startDate: DateTime(2026, 1, 29),
        endDate: DateTime(2026, 3, 31),
        repeatInterval: 1,
        repeatUnit: RepeatUnit.month,
        monthlyMode: MonthlyMode.nthWeekday,
      );

      final occurrences = NotificationService.computeNextOccurrences(
        reminder,
        5,
        now: DateTime(2026, 1, 1, 9, 0),
      );

      expect(occurrences, [
        DateTime(2026, 1, 29, 12, 0), // 5th Thursday
        DateTime(2026, 2, 26, 12, 0), // 4th (fallback) Thursday
        DateTime(2026, 3, 26, 12, 0), // 4th (fallback) Thursday
      ]);
    });

    test('monthly lastWeekday selects the last matching weekday of each month', () {
      // 2026-01-30 is the last Friday of January 2026.
      final reminder = Reminder(
        id: 'r_month_last',
        label: 'Summary',
        hour: 16,
        minute: 0,
        startDate: DateTime(2026, 1, 30),
        endDate: DateTime(2026, 3, 31),
        repeatInterval: 1,
        repeatUnit: RepeatUnit.month,
        monthlyMode: MonthlyMode.lastWeekday,
      );

      final occurrences = NotificationService.computeNextOccurrences(
        reminder,
        5,
        now: DateTime(2026, 1, 1, 9, 0),
      );

      expect(occurrences, [
        DateTime(2026, 1, 30, 16, 0),
        DateTime(2026, 2, 27, 16, 0),
        DateTime(2026, 3, 27, 16, 0),
      ]);
    });

    test('yearly recurrence maps Feb 29 to Feb 28 in non-leap years and includes endDate', () {
      final reminder = Reminder(
        id: 'r_year',
        label: 'Leap day',
        hour: 9,
        minute: 15,
        startDate: DateTime(2024, 2, 29),
        endDate: DateTime(2028, 2, 29),
        repeatInterval: 1,
        repeatUnit: RepeatUnit.year,
      );

      final occurrences = NotificationService.computeNextOccurrences(
        reminder,
        10,
        now: DateTime(2024, 1, 1, 0, 0),
      );

      expect(occurrences, [
        DateTime(2024, 2, 29, 9, 15),
        DateTime(2025, 2, 28, 9, 15),
        DateTime(2026, 2, 28, 9, 15),
        DateTime(2027, 2, 28, 9, 15),
        DateTime(2028, 2, 29, 9, 15),
      ]);
    });
  });

  group('NotificationService.occurrencesPerReminder', () {
    test('keeps 20 per reminder on non-iOS platforms', () {
      expect(NotificationService.occurrencesPerReminder(enabledReminderCount: 0, isIOS: false), 0);
      expect(NotificationService.occurrencesPerReminder(enabledReminderCount: 1, isIOS: false), 20);
      expect(NotificationService.occurrencesPerReminder(enabledReminderCount: 10, isIOS: false), 20);
    });

    test('caps total scheduled notifications to 64 on iOS', () {
      expect(NotificationService.occurrencesPerReminder(enabledReminderCount: 0, isIOS: true), 0);
      expect(NotificationService.occurrencesPerReminder(enabledReminderCount: 1, isIOS: true), 20);
      expect(NotificationService.occurrencesPerReminder(enabledReminderCount: 3, isIOS: true), 20);
      expect(NotificationService.occurrencesPerReminder(enabledReminderCount: 4, isIOS: true), 16);
      expect(NotificationService.occurrencesPerReminder(enabledReminderCount: 10, isIOS: true), 6);
      expect(NotificationService.occurrencesPerReminder(enabledReminderCount: 100, isIOS: true), 1);
    });
  });
}
