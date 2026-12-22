// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'NTimer';

  @override
  String get appSubtitle => 'Your structured routines helper';

  @override
  String get menuTimer => 'Timer';

  @override
  String get menuReminders => 'Reminders';

  @override
  String get presetsTitle => 'Presets';

  @override
  String get noPresets => 'No saved presets yet.';

  @override
  String get savePresetHint => 'Save a preset from the timer setup screen.';

  @override
  String get deletePreset => 'Delete Preset';

  @override
  String deletePresetConfirm(String name) {
    return 'Delete \'$name\'?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get presetDeleted => 'Preset deleted';

  @override
  String get renamePreset => 'Rename Preset';

  @override
  String get presetName => 'Preset name';

  @override
  String get rename => 'Rename';

  @override
  String segmentsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segments',
      one: '1 segment',
    );
    return '$_temp0';
  }

  @override
  String repeatsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeats',
      one: '1 repeat',
    );
    return '$_temp0';
  }

  @override
  String get timerTitle => 'Timer';

  @override
  String get unsavedChangesTitle => 'Unsaved Changes';

  @override
  String get unsavedChangesContent =>
      'You have unsaved changes. What would you like to do?';

  @override
  String get discard => 'Discard';

  @override
  String get save => 'Save';

  @override
  String presetSaved(String name) {
    return 'Preset \"$name\" saved';
  }

  @override
  String get savePresetTitle => 'Save Preset';

  @override
  String get savePresetAsTitle => 'Save Preset As';

  @override
  String get addSegmentBeforeSaving =>
      'Add at least one segment before saving.';

  @override
  String get noPresetToDelete => 'No preset to delete.';

  @override
  String get deletePresetTitle => 'Delete Preset';

  @override
  String deletePresetWarning(String name) {
    return 'Delete \"$name\"? This cannot be undone.';
  }

  @override
  String presetDeletedWithName(String name) {
    return 'Preset \"$name\" deleted';
  }

  @override
  String loadedPreset(String name) {
    return 'Loaded \"$name\"';
  }

  @override
  String chooseColorTitle(String name) {
    return 'Choose Color - $name';
  }

  @override
  String editDurationTitle(String name) {
    return 'Edit Duration - $name';
  }

  @override
  String get durationGreaterZero => 'Duration must be greater than 0.';

  @override
  String get confirm => 'Confirm';

  @override
  String get savePresetMenu => 'Save Preset';

  @override
  String get savePresetAsMenu => 'Save Preset as...';

  @override
  String get newPresetMenu => 'New Preset';

  @override
  String get deletePresetMenu => 'Delete Preset';

  @override
  String get noSegmentsYet => 'No segments yet.';

  @override
  String get addSegmentBtn => 'ADD SEGMENT';

  @override
  String get workoutRepeats => 'Workout Repeats';

  @override
  String get addSegmentToStart =>
      'Please add at least one segment to start the timer.';

  @override
  String get segmentLabelHint => 'Segment Label';

  @override
  String get editReminder => 'Edit Reminder';

  @override
  String get addReminder => 'Add Reminder';

  @override
  String get label => 'Label';

  @override
  String get labelHint => 'e.g. Morning Workout';

  @override
  String get enterLabelValidator => 'Please enter a label';

  @override
  String get reminderTime => 'Reminder Time';

  @override
  String get whenNotificationTriggers => 'When notification triggers';

  @override
  String get startDate => 'Start Date';

  @override
  String get anchorDateRecurrence => 'Anchor date for recurrence';

  @override
  String get recurrence => 'Recurrence';

  @override
  String get repeatEvery => 'Repeat every';

  @override
  String repeatEveryUnit(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'other': 'Repeat every'});
    return '$_temp0';
  }

  @override
  String get invalidIntervalValidator => 'Invalid';

  @override
  String get day => 'day';

  @override
  String get days => 'days';

  @override
  String get week => 'week';

  @override
  String get weeks => 'weeks';

  @override
  String get month => 'month';

  @override
  String get months => 'months';

  @override
  String get year => 'year';

  @override
  String get years => 'years';

  @override
  String get occursOn => 'Occurs on';

  @override
  String get monthlyRule => 'Monthly rule';

  @override
  String onDayOfStartDate(num day) {
    return 'on day $day';
  }

  @override
  String get setEndDate => 'Set End Date';

  @override
  String get endDate => 'End Date';

  @override
  String get recurrenceCeasesHint => 'Recurrence ceases after this date';

  @override
  String get chooseDate => 'Choose Date';

  @override
  String get saveChangesBtn => 'SAVE CHANGES';

  @override
  String get createReminderBtn => 'CREATE REMINDER';

  @override
  String reminderCreated(String label) {
    return 'Reminder \"$label\" created';
  }

  @override
  String get stayOnTrack => 'Stay on track';

  @override
  String get noRemindersScheduled =>
      'No reminders scheduled yet.\nAdd a reminder and receive local notifications.';

  @override
  String get deleteReminderTitle => 'Delete Reminder?';

  @override
  String deleteReminderConfirm(String label) {
    return 'Are you sure you want to delete \"$label\"?';
  }

  @override
  String get cancelUppercase => 'CANCEL';

  @override
  String get deleteUppercase => 'DELETE';

  @override
  String deletedReminder(String label) {
    return 'Deleted reminder \"$label\"';
  }

  @override
  String reminderUpdated(String label) {
    return 'Reminder \"$label\" updated';
  }

  @override
  String get prepareSegment => 'Prepare';

  @override
  String get workoutInProgress => 'Workout in Progress';

  @override
  String get remainingInSegment => 'REMAINING IN SEGMENT';

  @override
  String get totalTimeRemaining => 'TOTAL TIME REMAINING';

  @override
  String get round => 'ROUND';

  @override
  String get interval => 'INTERVAL';

  @override
  String get workoutComplete => 'WORKOUT COMPLETE!';

  @override
  String get awesomeJob => 'Awesome job! You crushed your routine.';

  @override
  String get totalRepeatsStat => 'Total Repeats';

  @override
  String roundsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String get totalDurationStat => 'Total Duration';

  @override
  String get workoutIntervalsStat => 'Workout Intervals';

  @override
  String intervalsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count intervals',
      one: '1 interval',
    );
    return '$_temp0';
  }

  @override
  String get backToSetupBtn => 'BACK TO SETUP';

  @override
  String get notificationTitle => 'NTimer Reminder';

  @override
  String get notificationReminderTitle => 'Reminder';

  @override
  String get notificationChannelName => 'Reminders';

  @override
  String get notificationChannelDescription => 'NTimer reminders';

  @override
  String get weekdayShortLetters => 'M,T,W,T,F,S,S';

  @override
  String get ordinals => '1st,2nd,3rd,4th,5th';

  @override
  String get freqDaily => 'Daily';

  @override
  String freqEveryDays(num interval) {
    return 'Every $interval days';
  }

  @override
  String get freqEveryDay => 'Every day';

  @override
  String freqEveryWeeksDaily(num interval) {
    return 'Every $interval weeks daily';
  }

  @override
  String freqWeeklyOn(String days) {
    return 'Weekly on $days';
  }

  @override
  String freqEveryWeeksOn(num interval, String days) {
    return 'Every $interval weeks on $days';
  }

  @override
  String get freqMonthly => 'Monthly';

  @override
  String freqEveryMonths(num interval) {
    return 'Every $interval months';
  }

  @override
  String freqMonthlyOnDay(String freqText, num day) {
    return '$freqText on day $day';
  }

  @override
  String freqMonthlyOnNth(String freqText, String nth, String dow) {
    return '$freqText on the $nth $dow';
  }

  @override
  String freqMonthlyOnLast(String freqText, String dow) {
    return '$freqText on the last $dow';
  }

  @override
  String freqAnnuallyOn(String date) {
    return 'Annually on $date';
  }

  @override
  String freqEveryYearsOn(num interval, String date) {
    return 'Every $interval years on $date';
  }

  @override
  String get presetWork => 'Work';

  @override
  String get presetRest => 'Rest';

  @override
  String get presetRun => 'Run';

  @override
  String get presetJump => 'Jump';

  @override
  String get presetDrink => 'Drink';

  @override
  String get presetEat => 'Eat';

  @override
  String get presetSing => 'Sing';

  @override
  String get presetSleep => 'Sleep';
}
