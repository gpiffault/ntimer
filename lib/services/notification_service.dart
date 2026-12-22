import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import '../models/reminder.dart';
import '../l10n/app_localizations.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static const int maxOccurrencesPerReminder = 20;
  static const int iosMaxTotalNotifications = 64;

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  @visibleForTesting
  static int occurrencesPerReminder({
    required int enabledReminderCount,
    required bool isIOS,
  }) {
    if (enabledReminderCount <= 0) return 0;
    if (!isIOS) return maxOccurrencesPerReminder;
    return (iosMaxTotalNotifications ~/ enabledReminderCount)
        .clamp(1, maxOccurrencesPerReminder);
  }

  Future<void> init() async {
    if (_initialized) return;

    try {
      tz.initializeTimeZones();
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      final String timeZoneName = timezoneInfo.identifier;
      tz.setLocalLocation(tz.getLocation(timeZoneName));

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('ic_notification');

      const DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      await _notificationsPlugin.initialize(
        settings: initializationSettings,
      );

      _initialized = true;
    } catch (e) {
      debugPrint('Error initializing NotificationService: $e');
    }
  }

  Future<void> requestPermissions() async {
    if (!_initialized) await init();
    if (!_initialized) return;

    try {
      // Request permissions for Android 13+
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      // Request permissions for iOS
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    } catch (e) {
      debugPrint('Error requesting notification permissions: $e');
    }
  }

  Future<void> scheduleReminder(
    Reminder reminder, {
    int? maxOccurrences,
    bool skipCancel = false,
    bool requestPermission = true,
  }) async {
    if (!_initialized) await init();
    if (!_initialized) return;

    if (!skipCancel) {
      // Cancel existing notifications for this reminder first
      await cancelReminder(reminder.id);
    }

    if (!reminder.isEnabled) return;

    if (requestPermission) {
      await requestPermissions();
    }

    final int count = maxOccurrences ?? maxOccurrencesPerReminder;
    final List<DateTime> occurrences = _computeNextOccurrences(reminder, count);
    final l10n = resolveLocalizations(PlatformDispatcher.instance.locale);
    final title = l10n.notificationReminderTitle;
    final channelName = l10n.notificationChannelName;
    final channelDescription = l10n.notificationChannelDescription;

    for (int i = 0; i < occurrences.length; i++) {
      final scheduledDate = occurrences[i];
      final tz.TZDateTime tzDateTime = tz.TZDateTime.from(scheduledDate, tz.local);
      final int notificationId = notificationIdFor(reminder.id, i);

      try {
        await _notificationsPlugin.zonedSchedule(
          id: notificationId,
          title: title,
          body: reminder.label,
          scheduledDate: tzDateTime,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'ntimer_reminders_channel',
              channelName,
              channelDescription: channelDescription,
              importance: Importance.high,
              priority: Priority.high,
              icon: 'ic_notification',
            ),
            iOS: const DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (e) {
        debugPrint('Error scheduling notification $notificationId: $e');
      }
    }
  }

  Future<void> cancelReminder(String reminderId) async {
    if (!_initialized) await init();
    if (!_initialized) return;

    for (int i = 0; i < maxOccurrencesPerReminder; i++) {
      final int notificationId = notificationIdFor(reminderId, i);
      try {
        await _notificationsPlugin.cancel(id: notificationId);
      } catch (e) {
        debugPrint('Error cancelling notification $notificationId: $e');
      }
    }
  }

  Future<void> rescheduleAllReminders(List<Reminder> reminders) async {
    if (!_initialized) await init();
    if (!_initialized) return;

    try {
      await _notificationsPlugin.cancelAll();
    } catch (e) {
      debugPrint('Error cancelling all notifications: $e');
    }

    final enabled = reminders.where((r) => r.isEnabled).toList();
    if (enabled.isEmpty) return;

    final isIOS = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final perReminder = occurrencesPerReminder(
      enabledReminderCount: enabled.length,
      isIOS: isIOS,
    );

    for (final reminder in enabled) {
      await scheduleReminder(
        reminder,
        maxOccurrences: perReminder,
        skipCancel: true,
        requestPermission: false,
      );
    }
  }

  @visibleForTesting
  static AppLocalizations resolveLocalizations(Locale locale) {
    final resolved = AppLocalizations.delegate.isSupported(locale)
        ? locale
        : const Locale('en');
    return lookupAppLocalizations(resolved);
  }

  @visibleForTesting
  static int notificationIdFor(String reminderId, int index) {
    int hash = 0;
    for (final codeUnit in reminderId.codeUnits) {
      hash = ((hash * 31) + codeUnit) & 0x7fffffff;
    }
    final bucket = hash % 100000000;
    return bucket * 20 + index;
  }

  List<DateTime> _computeNextOccurrences(Reminder reminder, int count) {
    return computeNextOccurrences(reminder, count);
  }

  @visibleForTesting
  static List<DateTime> computeNextOccurrences(
    Reminder reminder,
    int count, {
    DateTime? now,
  }) {
    if (count <= 0 || reminder.repeatInterval <= 0) return [];

    final DateTime referenceNow = now ?? DateTime.now();
    final List<DateTime> occurrences = [];

    // Ensure we start at target hour and minute
    DateTime current = DateTime(
      reminder.startDate.year,
      reminder.startDate.month,
      reminder.startDate.day,
      reminder.hour,
      reminder.minute,
    );

    final DateTime startThreshold = DateTime(
      reminder.startDate.year,
      reminder.startDate.month,
      reminder.startDate.day,
      reminder.hour,
      reminder.minute,
    );

    final DateTime? endThreshold = reminder.endDate != null
        ? DateTime(
            reminder.endDate!.year,
            reminder.endDate!.month,
            reminder.endDate!.day,
            23,
            59,
            59,
            999,
          )
        : null;

    if (reminder.repeatUnit == RepeatUnit.day) {
      int safetyCount = 0;
      if (current.isBefore(referenceNow)) {
        final int differenceInDays = referenceNow.difference(current).inDays;
        int daysToSkip = (differenceInDays ~/ reminder.repeatInterval) * reminder.repeatInterval;
        current = DateTime(current.year, current.month, current.day + daysToSkip, reminder.hour, reminder.minute);
        while (current.isBefore(referenceNow)) {
          current = DateTime(current.year, current.month, current.day + reminder.repeatInterval, reminder.hour, reminder.minute);
        }
      }
      while (occurrences.length < count && safetyCount < 1000) {
        if (endThreshold != null && current.isAfter(endThreshold)) {
          break;
        }

        if (!current.isBefore(startThreshold) && current.isAfter(referenceNow)) {
          occurrences.add(current);
        }

        current = DateTime(
          current.year,
          current.month,
          current.day + reminder.repeatInterval,
          reminder.hour,
          reminder.minute,
        );
        safetyCount++;
      }
    } else if (reminder.repeatUnit == RepeatUnit.week) {
      if (reminder.daysOfWeek.isNotEmpty) {
        int k = 0;
        int safetyCount = 0;
        DateTime mondayOfWeek = DateTime(
          reminder.startDate.year,
          reminder.startDate.month,
          reminder.startDate.day - (reminder.startDate.weekday - 1),
        );

        if (mondayOfWeek.isBefore(referenceNow)) {
          final int differenceInDays = referenceNow.difference(mondayOfWeek).inDays;
          final int differenceInWeeks = differenceInDays ~/ 7;
          int weeksToSkip = (differenceInWeeks ~/ reminder.repeatInterval) * reminder.repeatInterval;
          k = weeksToSkip ~/ reminder.repeatInterval;
          if (k > 0) {
            k -= 1; // Backtrack one interval to be safe
          }
        }

        while (occurrences.length < count && safetyCount < 500) {
          DateTime mondayOfTargetWeek = DateTime(
            mondayOfWeek.year,
            mondayOfWeek.month,
            mondayOfWeek.day + k * 7 * reminder.repeatInterval,
          );

          if (endThreshold != null && mondayOfTargetWeek.isAfter(endThreshold)) {
            break;
          }

          List<DateTime> weekCandidates = [];
          for (int dow in reminder.daysOfWeek) {
            DateTime candidate = DateTime(
              mondayOfTargetWeek.year,
              mondayOfTargetWeek.month,
              mondayOfTargetWeek.day + (dow - 1),
              reminder.hour,
              reminder.minute,
            );

            if (candidate.isBefore(startThreshold)) continue;
            if (!candidate.isAfter(referenceNow)) continue;
            if (endThreshold != null && candidate.isAfter(endThreshold)) continue;

            weekCandidates.add(candidate);
          }

          weekCandidates.sort();
          for (final candidate in weekCandidates) {
            if (occurrences.length < count) {
              occurrences.add(candidate);
            } else {
              break;
            }
          }

          k++;
          safetyCount++;
        }
      }
    } else if (reminder.repeatUnit == RepeatUnit.month) {
      int k = 0;
      int safetyCount = 0;
      int targetDow = reminder.startDate.weekday;
      int nth = (reminder.startDate.day - 1) ~/ 7 + 1;

      final int monthsDifference = (referenceNow.year - reminder.startDate.year) * 12 + (referenceNow.month - reminder.startDate.month);
      if (monthsDifference > 0) {
        int intervalsToSkip = monthsDifference ~/ reminder.repeatInterval;
        k = intervalsToSkip;
        if (k > 0) {
          k -= 1; // Backtrack one interval to be safe
        }
      }

      while (occurrences.length < count && safetyCount < 500) {
        int targetYear = reminder.startDate.year;
        int targetMonth = reminder.startDate.month + k * reminder.repeatInterval;

        DateTime candidate;
        if (reminder.monthlyMode == MonthlyMode.dayOfMonth) {
          DateTime temp = DateTime(targetYear, targetMonth, 1);
          int lastDay = DateTime(temp.year, temp.month + 1, 0).day;
          int day = reminder.startDate.day > lastDay ? lastDay : reminder.startDate.day;
          candidate = DateTime(temp.year, temp.month, day, reminder.hour, reminder.minute);
        } else if (reminder.monthlyMode == MonthlyMode.nthWeekday) {
          DateTime firstDay = DateTime(targetYear, targetMonth, 1);
          int daysToFirstDow = (targetDow - firstDay.weekday + 7) % 7;
          DateTime firstDow = DateTime(firstDay.year, firstDay.month, 1 + daysToFirstDow);
          candidate = DateTime(
            firstDow.year,
            firstDow.month,
            firstDow.day + (nth - 1) * 7,
            reminder.hour,
            reminder.minute,
          );
          if (candidate.month != firstDay.month) {
            // Fallback to the 4th (last) one in that month
            candidate = DateTime(
              firstDay.year,
              firstDay.month,
              firstDow.day + (nth - 2) * 7,
              reminder.hour,
              reminder.minute,
            );
          }
        } else { // MonthlyMode.lastWeekday
          DateTime lastDay = DateTime(targetYear, targetMonth + 1, 0);
          int daysToSubtract = (lastDay.weekday - targetDow + 7) % 7;
          candidate = DateTime(lastDay.year, lastDay.month, lastDay.day - daysToSubtract, reminder.hour, reminder.minute);
        }

        if (endThreshold != null && candidate.isAfter(endThreshold)) {
          break;
        }

        if (!candidate.isBefore(startThreshold) && candidate.isAfter(referenceNow)) {
          occurrences.add(candidate);
        }

        k++;
        safetyCount++;
      }
    } else if (reminder.repeatUnit == RepeatUnit.year) {
      int k = 0;
      int safetyCount = 0;

      final int yearsDifference = referenceNow.year - reminder.startDate.year;
      if (yearsDifference > 0) {
        int intervalsToSkip = yearsDifference ~/ reminder.repeatInterval;
        k = intervalsToSkip;
        if (k > 0) {
          k -= 1; // Backtrack one interval to be safe
        }
      }

      while (occurrences.length < count && safetyCount < 100) {
        int targetYear = reminder.startDate.year + k * reminder.repeatInterval;

        int targetMonth = reminder.startDate.month;
        int targetDay = reminder.startDate.day;
        if (targetMonth == 2 && targetDay == 29) {
          bool isLeap = (targetYear % 4 == 0 && targetYear % 100 != 0) || (targetYear % 400 == 0);
          if (!isLeap) {
            targetDay = 28;
          }
        }

        DateTime candidate = DateTime(targetYear, targetMonth, targetDay, reminder.hour, reminder.minute);

        if (endThreshold != null && candidate.isAfter(endThreshold)) {
          break;
        }

        if (!candidate.isBefore(startThreshold) && candidate.isAfter(referenceNow)) {
          occurrences.add(candidate);
        }
        k++;
        safetyCount++;
      }
    }

    if (occurrences.length > count) {
      return occurrences.sublist(0, count);
    }
    return occurrences;
  }
}
