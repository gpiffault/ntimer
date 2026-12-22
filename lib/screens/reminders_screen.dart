import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/reminder.dart';
import '../services/persistence_service.dart';
import '../services/notification_service.dart';
import '../widgets/app_drawer.dart';
import 'reminder_edit_screen.dart';
import '../l10n/app_localizations.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final PersistenceService _persistenceService = PersistenceService();
  final NotificationService _notificationService = NotificationService();
  
  List<Reminder> _reminders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    final loaded = await _persistenceService.loadReminders();
    if (!mounted) return;
    setState(() {
      _reminders = loaded;
      _isLoading = false;
    });
  }

  Future<void> _saveReminders() async {
    await _persistenceService.saveReminders(_reminders);
  }

  bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> _syncScheduledReminder(Reminder reminder) async {
    if (_isIOS) {
      if (reminder.isEnabled) {
        await _notificationService.requestPermissions();
      }
      await _notificationService.rescheduleAllReminders(_reminders);
    } else if (reminder.isEnabled) {
      await _notificationService.scheduleReminder(reminder);
    } else {
      await _notificationService.cancelReminder(reminder.id);
    }
  }

  Future<void> _toggleReminder(Reminder reminder, bool isEnabled) async {
    final updated = reminder.copyWith(isEnabled: isEnabled);
    setState(() {
      final index = _reminders.indexWhere((r) => r.id == reminder.id);
      if (index != -1) {
        _reminders[index] = updated;
      }
    });
    await _saveReminders();
    await _syncScheduledReminder(updated);
  }

  Future<void> _deleteReminder(Reminder reminder) async {
    setState(() {
      _reminders.removeWhere((r) => r.id == reminder.id);
    });
    await _saveReminders();
    if (_isIOS) {
      await _notificationService.rescheduleAllReminders(_reminders);
    } else {
      await _notificationService.cancelReminder(reminder.id);
    }
  }

  String _formatTime(int hour, int minute) {
    final hourStr = hour.toString().padLeft(2, '0');
    final minuteStr = minute.toString().padLeft(2, '0');
    return '$hourStr:$minuteStr';
  }

  String _getReminderFrequencyText(Reminder r) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final interval = r.repeatInterval;
    final unit = r.repeatUnit;

    if (unit == RepeatUnit.day) {
      return interval == 1 ? l10n.freqDaily : l10n.freqEveryDays(interval);
    } else if (unit == RepeatUnit.week) {
      if (r.daysOfWeek.length == 7) {
        return interval == 1 ? l10n.freqEveryDay : l10n.freqEveryWeeksDaily(interval);
      }
      final days = r.daysOfWeek.toList()..sort();
      final shortDays = days.map((d) {
        return DateFormat.E(locale).format(DateTime(2024, 1, d)).replaceAll('.', '');
      }).join(', ');
      
      if (interval == 1) {
        return l10n.freqWeeklyOn(shortDays);
      } else {
        return l10n.freqEveryWeeksOn(interval, shortDays);
      }
    } else if (unit == RepeatUnit.month) {
      final String intervalText = interval == 1 ? l10n.freqMonthly : l10n.freqEveryMonths(interval);
      if (r.monthlyMode == MonthlyMode.dayOfMonth) {
        return l10n.freqMonthlyOnDay(intervalText, r.startDate.day);
      } else if (r.monthlyMode == MonthlyMode.nthWeekday) {
        final nthVal = (r.startDate.day - 1) ~/ 7 + 1;
        final ordList = l10n.ordinals.split(',');
        final ord = ordList[(nthVal - 1).clamp(0, 4)];
        final dow = DateFormat.EEEE(locale).format(DateTime(2024, 1, r.startDate.weekday));
        return l10n.freqMonthlyOnNth(intervalText, ord, dow);
      } else {
        final dow = DateFormat.EEEE(locale).format(DateTime(2024, 1, r.startDate.weekday));
        return l10n.freqMonthlyOnLast(intervalText, dow);
      }
    } else {
      final dateStr = DateFormat.MMMd(locale).format(r.startDate);
      return interval == 1 ? l10n.freqAnnuallyOn(dateStr) : l10n.freqEveryYearsOn(interval, dateStr);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(currentRoute: 'reminders'),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF020617)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu, color: Colors.white, size: 28),
                      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.menuReminders,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Reminders list or empty/loading state
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
                    : _reminders.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            itemCount: _reminders.length,
                            itemBuilder: (context, index) {
                              final reminder = _reminders[index];
                              return _buildReminderRow(reminder);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.blueAccent.withValues(alpha: 0.4),
              blurRadius: 16,
              spreadRadius: 2,
            ),
          ],
        ),
        child: FloatingActionButton(
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          onPressed: () async {
            final l10n = AppLocalizations.of(context)!;
            final messenger = ScaffoldMessenger.of(context);
            final result = await Navigator.push<Reminder?>(
              context,
              MaterialPageRoute(
                builder: (context) => const ReminderEditScreen(),
              ),
            );
            if (result != null && mounted) {
              setState(() {
                _reminders.add(result);
              });
              await _saveReminders();
              await _syncScheduledReminder(result);
              if (mounted) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(l10n.reminderCreated(result.label)),
                  ),
                );
              }
            }
          },
          child: const Icon(Icons.add, size: 28),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withValues(alpha: 0.05),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.blueAccent.withValues(alpha: 0.1),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.notifications_active_outlined,
                size: 64,
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.stayOnTrack,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.noRemindersScheduled,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderRow(Reminder reminder) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Dismissible(
        key: Key(reminder.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24.0),
          decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
        ),
        confirmDismiss: (direction) async {
          final l10n = AppLocalizations.of(context)!;
          return await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: const Color(0xFF1E293B),
              title: Text(l10n.deleteReminderTitle),
              content: Text(l10n.deleteReminderConfirm(reminder.label)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.cancelUppercase, style: const TextStyle(color: Colors.white60)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l10n.deleteUppercase, style: const TextStyle(color: Colors.redAccent)),
                ),
              ],
            ),
          );
        },
        onDismissed: (direction) async {
          await _deleteReminder(reminder);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.deletedReminder(reminder.label)),
              ),
            );
          }
        },
        child: Material(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () async {
              final l10n = AppLocalizations.of(context)!;
              final messenger = ScaffoldMessenger.of(context);
              final result = await Navigator.push<Reminder?>(
                context,
                MaterialPageRoute(
                  builder: (context) => ReminderEditScreen(
                    reminder: reminder,
                    onDelete: (r) async {
                      await _deleteReminder(r);
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(l10n.deletedReminder(r.label)),
                        ),
                      );
                    },
                  ),
                ),
              );
              if (result != null && mounted) {
                setState(() {
                  final idx = _reminders.indexWhere((r) => r.id == result.id);
                  if (idx != -1) {
                    _reminders[idx] = result;
                  }
                });
                await _saveReminders();
                await _syncScheduledReminder(result);
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(l10n.reminderUpdated(result.label)),
                    ),
                  );
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reminder.label,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: reminder.isEnabled ? Colors.white : Colors.white38,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _getReminderFrequencyText(reminder),
                          style: TextStyle(
                            fontSize: 14,
                            color: reminder.isEnabled ? Colors.blueAccent : Colors.white30,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatTime(reminder.hour, reminder.minute),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: reminder.isEnabled ? Colors.white : Colors.white38,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          value: reminder.isEnabled,
                          activeThumbColor: Colors.blueAccent,
                          activeTrackColor: Colors.blueAccent.withValues(alpha: 0.2),
                          inactiveThumbColor: Colors.white30,
                          inactiveTrackColor: Colors.white10,
                          onChanged: (val) => _toggleReminder(reminder, val),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
